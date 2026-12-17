#!/usr/bin/env Rscript
# Run from project root: Rscript scripts/analyze.R
input <- "data/s1901_2025_us.csv"
if (!file.exists(input)) stop("Missing data snapshot: ", input)
d <- read.csv(input, stringsAsFactors = FALSE, check.names = FALSE)
required <- c("group", "row", "label", "estimate", "moe90")
if (!identical(names(d), required)) stop("Input columns must be exactly: ", paste(required, collapse = ","))
if (nrow(d) != 26L || anyDuplicated(d[c("group", "row")])) stop("Input must contain exactly 26 unique group/row cells")
if (!setequal(d$group, c("married", "nonfamily")) || !setequal(d$row, 1:13)) stop("Expected groups married/nonfamily and rows 1 through 13")
if (!is.numeric(d$estimate) || !is.numeric(d$moe90) || any(!is.finite(d$estimate)) || any(!is.finite(d$moe90))) stop("Estimates and MOEs must be finite numeric values")
if (any(d$moe90 < 0)) stop("MOEs must be nonnegative")
for (g in c("married", "nonfamily")) {
  z <- d[d$group == g, ]
  if (!all(z$row %in% 1:13) || nrow(z) != 13L) stop("Each group must have rows 1 through 13")
  if (abs(sum(z$estimate[z$row >= 2 & z$row <= 11]) - 100) > .5) stop("Bracket percentages should sum to 100 (within rounding tolerance)")
}
high_label <- d$label[d$row == 9]
if (length(high_label) != 2L || any(!grepl("100,000", high_label, fixed = TRUE))) stop("Row 9 must start the $100,000+ brackets")
low_labels <- d$label[d$row %in% 2:4]
if (length(low_labels) != 6L || any(!nzchar(low_labels))) stop("Rows 2-4 must identify the three brackets below $25,000")
dir.create("results", showWarnings = FALSE, recursive = TRUE)
write.csv(d[order(d$group, d$row), required], "results/descriptive.csv", row.names = FALSE, na = "")
se <- d$moe90 / 1.645
names(se) <- paste(d$group, d$row)
getrow <- function(g, r, field = "estimate") d[d$group == g & d$row == r, field]
specs <- list(
  mean = list(married = c(13), nonfamily = c(13), coeff = c(1,-1), two = TRUE, unit = "dollars"),
  high = list(married = 9:11, nonfamily = 9:11, coeff = c(1,-1), two = FALSE, unit = "pp"),
  low = list(married = 2:4, nonfamily = 2:4, coeff = c(-1,1), two = FALSE, unit = "pp")
)
calc <- function(id, s) {
  mrows <- s$married; nrows <- s$nonfamily
  m <- sum(vapply(mrows, function(r) getrow("married", r), numeric(1)))
  n <- sum(vapply(nrows, function(r) getrow("nonfamily", r), numeric(1)))
  coefs <- c(rep(s$coeff[1], length(mrows)), rep(s$coeff[2], length(nrows)))
  ses <- c(vapply(mrows, function(r) se[paste("married", r)], numeric(1)), vapply(nrows, function(r) se[paste("nonfamily", r)], numeric(1)))
  delta <- s$coeff[1]*m + s$coeff[2]*n
  st <- sqrt(sum((coefs*ses)^2)); bound <- sum(abs(coefs)*ses)
  if (!is.finite(st) || st <= 0 || !is.finite(bound) || bound <= 0) stop("All contrasts require positive finite standard errors; check MOEs")
  crit <- qnorm(.975); z <- delta/st
  lp <- if (s$two) log(2) + pnorm(-abs(z), log.p = TRUE) else pnorm(z, lower.tail = FALSE, log.p = TRUE)
  zb <- delta/bound; lbp <- if (s$two) log(2) + pnorm(-abs(zb), log.p = TRUE) else pnorm(zb, lower.tail = FALSE, log.p = TRUE)
  p <- exp(lp); pb <- exp(lbp)
  data.frame(id=id, estimate_married=m, estimate_nonfamily=n, difference=delta, se=st,
    ci_low=delta-crit*st, ci_high=delta+crit*st, z=z, p=p, log_p=lp, se_bound=bound,
    bound_ci_low=delta-crit*bound, bound_ci_high=delta+crit*bound, bound_p=pb)
}
out <- do.call(rbind, Map(calc, names(specs), specs))
options(digits = 17)
write.csv(out, "results/contrasts.csv", row.names = FALSE, na = "")
source("scripts/plot_income.R")
grDevices::png("results/income_distribution.png", width = 2100, height = 990, res = 300)
plot_income_distribution(d); grDevices::dev.off()
grDevices::pdf("results/income_distribution.pdf", width = 7, height = 3.3)
plot_income_distribution(d); grDevices::dev.off()
cat("Analysis outputs written to results/.\n")
