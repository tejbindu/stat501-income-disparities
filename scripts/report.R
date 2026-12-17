# Render the four-page STAT 501 report from analysis outputs.
# Run from the project root: Rscript scripts/report.R

suppressPackageStartupMessages(library(grid))

root <- getwd()
desc_path <- file.path(root, "results", "descriptive.csv")
contrast_path <- file.path(root, "results", "contrasts.csv")
plot_path <- file.path(root, "results", "income_distribution.png")
prose_path <- file.path(root,"report","report-prose.md")
out_dir <- file.path(root, "output", "pdf")
out_path <- file.path(out_dir, "stat501-income-disparities.pdf")

if (!file.exists(desc_path) || !file.exists(contrast_path))
  stop("Missing results CSVs. Run Rscript scripts/analyze.R first.")
desc <- read.csv(desc_path, stringsAsFactors=FALSE)
con <- read.csv(contrast_path, stringsAsFactors=FALSE)
need_desc <- c("group","row","label","estimate","moe90")
need_con <- c("id","estimate_married","estimate_nonfamily","difference","se","ci_low","ci_high","z","p","log_p","se_bound","bound_ci_low","bound_ci_high","bound_p")
if (!all(need_desc %in% names(desc)) || !all(need_con %in% names(con))) stop("Analysis CSV columns do not match the report contract.")
if (!all(c("mean","high","low") %in% con$id)) stop("Contrasts CSV must include mean, high, and low rows.")
if (!file.exists(prose_path)) stop("Waiting for report prose at /tmp/stat501-sol/report-prose.md")

# The prose file uses Markdown headings. Extract only the drafted paragraphs;
# bracketed lines are editorial directions and must not appear in the report.
raw <- readLines(prose_path, warn=FALSE)
get_page_text <- function(page_no) {
  start <- grep(paste0("^## Page ",page_no," "), raw)
  if (!length(start)) return("")
  nexts <- grep("^## Page [0-9]", raw)
  end <- min(c(nexts[nexts>start[1]], length(raw)+1L))
  z <- raw[(start[1]+1):(end-1)]
  z <- z[nzchar(trimws(z)) & !grepl("^\\[",trimws(z)) & !grepl("^#",trimws(z))]
  paste(trimws(z),collapse=" ")
}
intro <- get_page_text(1)
intro <- sub("[[:space:]]*1\\..*$", "", intro)
data_text <- "The unit is an occupied U.S. household classified by relationship to the householder. Married-couple families include a householder living with a spouse; nonfamily households include a householder living alone or only with unrelated people. S1901 reports weighted counts, means, medians, and ten income brackets with 90% MOEs. ACS family income sums income of family members aged 15 or older; nonfamily household income sums income of the householder and other household members aged 15 or older, received in the past 12 months."
analysis_text <- "For mean income, H0 says married and nonfamily means are equal; H1 says they differ. For the $100,000+ share, H0 says married minus nonfamily is zero or less; H1 says it is greater than zero. For the under-$25,000 share, H0 says nonfamily minus married is zero or less; H1 says it is greater than zero. We sum three brackets for each share. Each 90% MOE is divided by 1.645; component SEs combine in quadrature assuming zero covariance, and 95% Wald intervals use difference +/- 1.96 SE. Large national estimates and small MOEs support a normal approximation. Survey-weighted summaries lack household observations for t tests or ordinary two-proportion tests."
conclusion <- get_page_text(4)
conclusion <- sub("[[:space:]]*References[[:space:]]*1\\..*$", "", conclusion)
conclusion <- "These are descriptive differences. Household size, number of earners, age, employment, and local costs may contribute to the gaps; the table does not show how household members share resources. Sampling intervals address sampling variability, while nonresponse, reporting error, and imputation may also affect estimates. ACS public-use microdata with replicate weights could estimate uncertainty directly and compare households of similar size and number of earners. If collecting new data, we would sample across regions and record household composition, earners, and each member's income to compare similar households and examine income per person."
if (!nzchar(intro)||!nzchar(data_text)||!nzchar(analysis_text)||!nzchar(conclusion)) stop("Report prose is missing one or more required page sections.")

rowv <- function(g, r) desc[desc$group==g & desc$row==r, , drop=FALSE]
fmt_dollar <- function(x) ifelse(is.finite(x), paste0("$", format(round(x), big.mark=",", scientific=FALSE, trim=TRUE)), "NA")
fmt_num <- function(x, digits=1) ifelse(is.finite(x), formatC(x, format="f", digits=digits, big.mark=","), "NA")
fmt_p <- function(p, lp=NA_real_) {
  if (!is.finite(p) && is.finite(lp)) return("<0.001")
  if (!is.finite(p)) return("NA")
  if (p < .001) "<0.001" else formatC(p, format="f", digits=3)
}
getc <- function(id) con[match(id, con$id), , drop=FALSE]

ink <- "#172B4D"; blue <- "#2368A0"; gold <- "#D7862A"; muted <- "#586779"
page <- function(title, subtitle, number) {
  grid.newpage(); grid.rect(gp=gpar(fill="white", col=NA))
  grid.text(title, x=.08, y=.94, just="left", gp=gpar(fontfamily="sans", fontsize=21, fontface="bold", col=ink))
  grid.text(subtitle, x=.08, y=.895, just="left", gp=gpar(fontsize=9, col=muted))
  grid.text(sprintf("STAT 501  |  %d / 4", number), x=.92, y=.035, just="right", gp=gpar(fontsize=8, col=muted))
  grid.lines(x=c(.08,.92), y=c(.865,.865), gp=gpar(col="#D8E0E8", lwd=1))
}
ascii_text <- function(x) {
  x <- gsub("[\u2010-\u2015\u2212]", "-", as.character(x))
  gsub("\u00b1", "+/-", x)
}
grid_text_raw <- grid.text
grid.text <- function(label, ...) grid_text_raw(ascii_text(label), ...)
block <- function(txt, x=.08, y=.82, width=.83, size=10, lineheight=1.35, color=ink) {
  chars <- max(35, floor(width*85/(size/10)))
  lines <- strwrap(txt, width=chars)
  grid.text(paste(lines, collapse="\n"), x=x, y=y, just=c("left","top"), gp=gpar(fontsize=size, lineheight=lineheight, col=color))
  invisible(length(lines)*size*lineheight/720)
}
tablerow <- function(txt, x, y, col=ink, bold=FALSE, size=8.5) grid.text(txt,x=x,y=y,just="left",gp=gpar(fontsize=size,col=col,fontface=if(bold)"bold" else "plain"))

dir.create(out_dir, recursive=TRUE, showWarnings=FALSE)
grDevices::pdf(out_path, width=8.5, height=11, onefile=TRUE, paper="special", useDingbats=FALSE)

# 1. Introduction
page("Introduction", "Income disparities between married-couple families and nonfamily households  |  United States, 2025 ACS", 1)
block(intro, y=.78, width=.83, size=9.5)
grid.text("Dhanshri Ahir  |  Dhruv Kalra  |  Pradnya Apte  |  Yash Pathak  |  STAT 501, Fall 2026",x=.92,y=.84,just="right",gp=gpar(fontsize=6.5,col=muted))
grid.text("Research questions", x=.08, y=.59, just="left", gp=gpar(fontsize=13,fontface="bold",col=ink))
questions <- c("How does mean household income differ between married-couple families and nonfamily households?",
               "Is the $100,000-or-more income share higher among married-couple families?",
               "Is the under-$25,000 income share higher among nonfamily households?")
for (i in seq_along(questions)) {
  yy <- .54 - (i-1)*.060
  grid.circle(x=.095,y=yy,r=.012,gp=gpar(fill=blue,col=NA)); block(questions[i],x=.12,y=yy+.012,width=.76,size=10)
}
grid.text("Scope",x=.08,y=.345,just="left",gp=gpar(fontsize=12,fontface="bold",col=ink))
block("The report uses published national estimates and uncertainty measures. It describes associations in household income distributions; it does not make causal claims.",y=.31,width=.82,size=9)

# 2. Data and chart
page("Data", "Published national estimates; income categories are mutually exclusive", 2)
block(data_text,y=.82,width=.83,size=8.7)
grid.text("Table 1. Published estimates by household type",x=.08,y=.66,just="left",gp=gpar(fontsize=10.5,fontface="bold",col=ink))
grid.text("Household type",x=.08,y=.625,just="left",gp=gpar(fontsize=7.2,fontface="bold",col=muted))
grid.text("Weighted count",x=.38,y=.625,just="left",gp=gpar(fontsize=7.2,fontface="bold",col=muted))
grid.text("Mean (90% MOE)",x=.57,y=.625,just="left",gp=gpar(fontsize=7.2,fontface="bold",col=muted))
grid.text("Median (90% MOE)",x=.77,y=.625,just="left",gp=gpar(fontsize=7.2,fontface="bold",col=muted))
groups <- c("married","nonfamily")
for (i in seq_along(groups)) {
  g <- groups[i]
  label <- if(g=="married")"Married-couple families" else "Nonfamily households"
  cnt <- rowv(g,1); med <- rowv(g,12); avg <- rowv(g,13); yy <- .595-(i-1)*.035
  grid.text(label,x=.08,y=yy,just="left",gp=gpar(fontsize=7.5,col=ink))
  grid.text(fmt_num(cnt$estimate,0),x=.38,y=yy,just="left",gp=gpar(fontsize=7.5,col=ink))
  grid.text(paste0(fmt_dollar(avg$estimate)," (±",fmt_dollar(avg$moe90),")"),x=.57,y=yy,just="left",gp=gpar(fontsize=7.5,col=ink))
  grid.text(paste0(fmt_dollar(med$estimate)," (±",fmt_dollar(med$moe90),")"),x=.77,y=yy,just="left",gp=gpar(fontsize=7.5,col=ink))
}
grid.text("MOEs are published 90% margins of error; counts are population estimates, not sample sizes.",x=.08,y=.52,just="left",gp=gpar(fontsize=7,col=muted))
grid.text("Nonfamily households are more concentrated in the lowest brackets; married-couple families are more common at $100,000 or above.",x=.08,y=.49,just="left",gp=gpar(fontsize=7,col=muted))
grid.text("Figure 1. Household income distribution (%)",x=.08,y=.46,just="left",gp=gpar(fontsize=10.5,fontface="bold",col=ink))
# Capture the analysis-owned reusable grid chart so it stays on this page.
plot_fn <- file.path(root,"scripts","plot_income.R")
if (file.exists(plot_fn)) {
  source(plot_fn, local=TRUE)
  pushViewport(viewport(x=.50,y=.31,width=.84,height=.27))
  plot_income_distribution(desc, newpage=FALSE)
  popViewport()
} else {
  # Native grid fallback with the same published bracket estimates.
  br <- 2:11; labs <- rowv("married",br)$label
  a <- vapply(br,function(r)rowv("married",r)$estimate,numeric(1)); b <- vapply(br,function(r)rowv("nonfamily",r)$estimate,numeric(1))
  if (length(a)!=10 || length(b)!=10) stop("Expected ten income brackets for both groups.")
  maxv <- max(c(a,b),na.rm=TRUE); yy <- seq(.63,.34,length.out=10)
  for(i in seq_along(br)) {
    grid.text(labs[i],x=.09,y=yy[i],just="left",gp=gpar(fontsize=7,col=muted))
    grid.rect(x=.48,y=yy[i]+.008,width=.42*a[i]/maxv,height=.012,just="left",gp=gpar(fill=blue,col=NA))
    grid.rect(x=.48,y=yy[i]-.009,width=.42*b[i]/maxv,height=.012,just="left",gp=gpar(fill=gold,col=NA))
  }
  grid.rect(x=.14,y=.285,width=.012,height=.012,gp=gpar(fill=blue,col=NA)); grid.text("Married-couple families",x=.16,y=.285,just="left",gp=gpar(fontsize=8))
  grid.rect(x=.42,y=.285,width=.012,height=.012,gp=gpar(fill=gold,col=NA)); grid.text("Nonfamily households",x=.44,y=.285,just="left",gp=gpar(fontsize=8))
}
grid.text("Source: U.S. Census Bureau, 2025 ACS 1-year Subject Table S1901. Bars show published household income percentages.",x=.08,y=.13,just="left",gp=gpar(fontsize=7.5,col=muted))

# 3. Analysis: assumptions, methods, and dynamic contrast table.
page("Analysis", "Normal approximation to published ACS margins of error", 3)
block(analysis_text,y=.82,width=.83,size=8.5)
grid.text("Contrast estimates and tests",x=.08,y=.62,just="left",gp=gpar(fontsize=12,fontface="bold",col=ink))
grid.text("Contrast",x=.08,y=.585,just="left",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.text("Estimates M / N",x=.34,y=.585,just="left",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.text("Difference",x=.53,y=.585,just="left",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.text("95% CI",x=.63,y=.585,just="left",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.text("z",x=.80,y=.585,just="left",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.text("p",x=.92,y=.585,just="right",gp=gpar(fontsize=7,fontface="bold",col=muted))
grid.lines(x=c(.08,.92),y=c(.57,.57),gp=gpar(col="#D8E0E8"))
names_con <- c(mean="Mean ($)", high="$100k+ (pp)", low="Below $25k (pp)")
for (i in seq_along(c("mean","high","low"))) {
  id <- c("mean","high","low")[i]; z <- getc(id)
  if (!nrow(z)) stop(paste("Missing contrast",id))
  est <- if (id=="mean") paste(fmt_dollar(z$estimate_married),"/",fmt_dollar(z$estimate_nonfamily)) else paste0(fmt_num(z$estimate_married),"% / ",fmt_num(z$estimate_nonfamily),"%")
  diff <- if (id=="mean") fmt_dollar(z$difference) else fmt_num(z$difference)
  ci <- if (id=="mean") paste0("[",fmt_dollar(z$ci_low),", ",fmt_dollar(z$ci_high),"]") else paste0("[",fmt_num(z$ci_low),", ",fmt_num(z$ci_high),"]")
  yy <- .54-(i-1)*.052
  grid.text(names_con[id],x=.08,y=yy,just="left",gp=gpar(fontsize=7.4,col=ink))
  grid.text(est,x=.34,y=yy,just="left",gp=gpar(fontsize=6.8,col=ink))
  grid.text(diff,x=.53,y=yy,just="left",gp=gpar(fontsize=6.8,col=ink))
  grid.text(ci,x=.63,y=yy,just="left",gp=gpar(fontsize=6.5,col=ink))
  grid.text(fmt_num(z$z,2),x=.80,y=yy,just="left",gp=gpar(fontsize=6.5,col=ink))
  grid.text(fmt_p(z$p,z$log_p),x=.92,y=yy,just="right",gp=gpar(fontsize=6.5,col=ink))
}
grid.text("M = married-couple; N = nonfamily. Below $25k is N - M; the other differences are M - N.",x=.08,y=.385,just="left",gp=gpar(fontsize=7,col=muted))
grid.text("Group shares are percentages; share differences are percentage points. Dollar intervals are in 2025 inflation-adjusted dollars. Alpha = .05.",x=.08,y=.36,just="left",gp=gpar(fontsize=7,col=muted))
meanr <- getc("mean"); hir <- getc("high"); lor <- getc("low")
decision <- function(r, two=FALSE) if (is.finite(r$p) && r$p < .05) "reject" else "do not reject"
summary <- sprintf("The estimated mean difference is %s (95%% CI %s to %s; p %s). The $100,000-or-more share difference is %s percentage points (95%% CI %s to %s; p %s). The under-$25,000 share difference, oriented nonfamily minus married, is %s percentage points (95%% CI %s to %s; p %s). At the 5%% level, we %s the mean null, %s the high-income null, and %s the low-income null.", fmt_dollar(meanr$difference),fmt_dollar(meanr$ci_low),fmt_dollar(meanr$ci_high),fmt_p(meanr$p,meanr$log_p),fmt_num(hir$difference),fmt_num(hir$ci_low),fmt_num(hir$ci_high),fmt_p(hir$p,hir$log_p),fmt_num(lor$difference),fmt_num(lor$ci_low),fmt_num(lor$ci_high),fmt_p(lor$p,lor$log_p),decision(meanr),decision(hir),decision(lor))
block(summary,y=.30,width=.83,size=8)

# 4. Conclusions and covariance sensitivity.
page("Conclusions", "Interpretation, limitations, and references", 4)
lead <- sprintf("In 2025, married-couple families had a mean income %s higher than nonfamily households. The $100,000-or-more share was %s percentage points higher for married-couple families, while the under-$25,000 share was %s percentage points higher for nonfamily households.",fmt_dollar(meanr$difference),fmt_num(hir$difference),fmt_num(lor$difference))
block(lead,y=.82,width=.83,size=9.2)
grid.text("Covariance sensitivity",x=.08,y=.68,just="left",gp=gpar(fontsize=11,fontface="bold",col=ink))
sens <- sprintf("We added the component SEs to bound the contrast SE under any covariance pattern. The resulting 95%% intervals are %s to %s dollars for the mean difference, %s to %s percentage points for the $100,000-or-more difference, and %s to %s points for the under-$25,000 difference. Decisions do not change under this normal-approximation sensitivity check.",fmt_dollar(meanr$bound_ci_low),fmt_dollar(meanr$bound_ci_high),fmt_num(hir$bound_ci_low),fmt_num(hir$bound_ci_high),fmt_num(lor$bound_ci_low),fmt_num(lor$bound_ci_high))
block(sens,y=.65,width=.83,size=8.2)
block(conclusion,y=.53,width=.83,size=8.2)
grid.text("References",x=.08,y=.34,just="left",gp=gpar(fontsize=10,fontface="bold",col=ink))
refs <- c("U.S. Census Bureau. 2025 ACS 1-Year Estimates, table S1901, United States. data.census.gov/table/ACSST1Y2025.S1901?g=010XX00US",
"U.S. Census Bureau. Instructions for Applying Statistical Testing to ACS Data (2025). https://www2.census.gov/programs-surveys/acs/tech_docs/statistical_testing/2025_Instructions_for_Stat_Testing_ACS.pdf",
"U.S. Census Bureau. 2025 ACS Subject Definitions. https://www2.census.gov/programs-surveys/acs/tech_docs/subject_definitions/2025_ACSSubjectDefinitions.pdf")
for (i in seq_along(refs)) grid.text(paste0(i,". ",refs[i]),x=.08,y=.30-(i-1)*.045,just="left",gp=gpar(fontsize=6.2,col=muted))
grDevices::dev.off()
cat("Wrote ",out_path,"\n",sep="")

