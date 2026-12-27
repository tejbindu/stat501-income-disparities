#!/usr/bin/env Rscript
# Build the LaTeX report from analysis CSVs. Run from the project root.

root <- getwd()
desc_path <- file.path(root, "results", "descriptive.csv")
contrast_path <- file.path(root, "results", "contrasts.csv")
chart_path <- file.path(root, "results", "income_distribution.pdf")
tex_path <- file.path(root, "report", "report.tex")
out_path <- file.path(root, "output", "pdf", "stat501-income-disparities.pdf")

if (!file.exists(desc_path) || !file.exists(contrast_path)) stop("Missing analysis CSVs. Run Rscript scripts/analyze.R first.")
if (!file.exists(chart_path)) stop("Missing vector chart results/income_distribution.pdf. Run Rscript scripts/analyze.R first.")
if (!file.exists(tex_path)) stop("Missing LaTeX source report/report.tex.")
if (Sys.which("pdflatex") == "") stop("pdflatex is required to build the report.")

desc <- read.csv(desc_path, stringsAsFactors=FALSE)
con <- read.csv(contrast_path, stringsAsFactors=FALSE)
need_desc <- c("group","row","label","estimate","moe90")
need_con <- c("id","estimate_married","estimate_nonfamily","difference","se","ci_low","ci_high","z","p","log_p","se_bound","bound_ci_low","bound_ci_high","bound_p")
if (!all(need_desc %in% names(desc))) stop("descriptive.csv does not match the report contract.")
if (!all(need_con %in% names(con))) stop("contrasts.csv does not match the report contract.")
if (nrow(desc) != 26L || !all(c("mean","high","low") %in% con$id)) stop("Analysis CSVs are missing required table rows.")
if (anyDuplicated(desc[c("group","row")])) stop("Duplicate group/row values in descriptive.csv.")

fmt_int <- function(x) format(round(x), big.mark=",", scientific=FALSE, trim=TRUE)
fmt_pct <- function(x) paste0(formatC(x, format="f", digits=1), "\\%")
fmt_pp <- function(x) formatC(x, format="f", digits=1)
fmt_dollar <- function(x) paste0("\\$", fmt_int(x))
fmt_p <- function(p, lp) if (is.finite(p) && p >= .001) formatC(p, format="f", digits=3) else "\\textless{}0.001"
cell <- function(g, r) {
  x <- desc[desc$group==g & desc$row==r, , drop=FALSE]
  if (nrow(x)!=1L) stop(sprintf("Expected one %s row %s in descriptive.csv.",g,r))
  x
}
get_con <- function(id) {
  x <- con[con$id==id, , drop=FALSE]
  if (nrow(x)!=1L) stop(sprintf("Expected one %s row in contrasts.csv.",id))
  x
}

meanr <- get_con("mean"); highr <- get_con("high"); lowr <- get_con("low")
bound_text <- function(x, dollars=FALSE) {
  f <- if (dollars) fmt_dollar else fmt_pp
  paste0(f(x$bound_ci_low), " to ", f(x$bound_ci_high))
}
row_desc <- function(g, label) {
  n <- cell(g,1); m <- cell(g,13); med <- cell(g,12)
  sprintf("%s & %s & %s (%s) & %s (%s) \\\\",label,fmt_int(n$estimate),fmt_dollar(m$estimate),fmt_dollar(m$moe90),fmt_dollar(med$estimate),fmt_dollar(med$moe90))
}
contrast_row <- function(x, label, dollars=FALSE) {
  f <- if (dollars) fmt_dollar else fmt_pp
  est <- if (dollars) paste(fmt_dollar(x$estimate_married),fmt_dollar(x$estimate_nonfamily),sep=" / ") else paste(fmt_pct(x$estimate_married),fmt_pct(x$estimate_nonfamily),sep=" / ")
  diff <- f(x$difference)
  ci <- paste(f(x$ci_low),f(x$ci_high),sep=" to ")
  sprintf("%s & %s & %s & %s & %s & %s \\\\",label,est,diff,ci,formatC(x$z,format="f",digits=2),fmt_p(x$p,x$log_p))
}

stats <- c(
  "% Generated from results/descriptive.csv and results/contrasts.csv; do not edit.",
  sprintf("\\newcommand{\\MeanMarried}{%s}",fmt_dollar(meanr$estimate_married)),
  sprintf("\\newcommand{\\MeanNonfamily}{%s}",fmt_dollar(meanr$estimate_nonfamily)),
  sprintf("\\newcommand{\\MeanGap}{%s}",fmt_dollar(meanr$difference)),
  sprintf("\\newcommand{\\MeanCI}{%s to %s}",fmt_dollar(meanr$ci_low),fmt_dollar(meanr$ci_high)),
  sprintf("\\newcommand{\\HighGap}{%s}",fmt_pp(highr$difference)),
  sprintf("\\newcommand{\\HighCI}{%s to %s}",fmt_pp(highr$ci_low),fmt_pp(highr$ci_high)),
  sprintf("\\newcommand{\\LowGap}{%s}",fmt_pp(lowr$difference)),
  sprintf("\\newcommand{\\LowCI}{%s to %s}",fmt_pp(lowr$ci_low),fmt_pp(lowr$ci_high)),
  sprintf("\\newcommand{\\MeanBoundCI}{%s}",bound_text(meanr,TRUE)),
  sprintf("\\newcommand{\\HighBoundCI}{%s}",bound_text(highr)),
  sprintf("\\newcommand{\\LowBoundCI}{%s}",bound_text(lowr)),
  sprintf("\\newcommand{\\MeanDescriptiveRow}{%s}",row_desc("married","Married-couple families")),
  sprintf("\\newcommand{\\NonfamilyDescriptiveRow}{%s}",row_desc("nonfamily","Nonfamily households")),
  sprintf("\\newcommand{\\MeanContrastRow}{%s}",contrast_row(meanr,"Mean income (dollars)",TRUE)),
  sprintf("\\newcommand{\\HighContrastRow}{%s}",contrast_row(highr,"At least \\$100,000 (percentage points)")),
  sprintf("\\newcommand{\\LowContrastRow}{%s}",contrast_row(lowr,"Below \\$25,000 (percentage points)"))
)

# Keep the source tree independently compilable in the desktop editor.
dir.create(file.path(root, "report"), recursive=TRUE, showWarnings=FALSE)
writeLines(stats, file.path(root, "report", "stats.tex"), useBytes=TRUE)

build_dir <- tempfile("stat501-latex-")
dir.create(build_dir)
writeLines(readLines(tex_path,warn=FALSE),file.path(build_dir,"report.tex"),useBytes=TRUE)
writeLines(stats,file.path(build_dir,"stats.tex"),useBytes=TRUE)
if (!file.copy(chart_path,file.path(build_dir,"income_distribution.pdf"),overwrite=TRUE)) stop("Could not stage the chart for LaTeX.")
compile <- function() {
  old_dir <- setwd(build_dir)
  on.exit(setwd(old_dir),add=TRUE)
  log_file <- file.path(build_dir,"pdflatex.log")
  status <- system2(Sys.which("pdflatex"), c("-halt-on-error","-interaction=nonstopmode","report.tex"),stdout=log_file,stderr=log_file)
  if (is.null(status)) status <- 0L
  if (status != 0L) {
    log_lines <- readLines(log_file,warn=FALSE)
    stop("pdflatex failed:\n",paste(tail(log_lines,50),collapse="\n"))
  }
}
tryCatch({
  compile()
  compile()
  tex_log <- readLines(file.path(build_dir,"report.log"),warn=FALSE)
  overfull <- grep("Overfull [hv]box",tex_log,value=TRUE)
  if (length(overfull)) stop("LaTeX reported overfull boxes:\n",paste(overfull,collapse="\n"))
  pdf <- file.path(build_dir,"report.pdf")
  if (!file.exists(pdf) || file.info(pdf)$size < 10000) stop("pdflatex did not produce a valid report PDF.")
  dir.create(dirname(out_path),recursive=TRUE,showWarnings=FALSE)
  if (!file.copy(pdf,out_path,overwrite=TRUE)) stop("Could not copy final PDF to output/pdf.")
}, finally=unlink(build_dir,recursive=TRUE))
cat("Wrote ",out_path,"\n",sep="")
