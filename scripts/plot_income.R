# Draw the S1901 bracket distribution in the current grid device. Set newpage=FALSE
# to place the drawing in an existing report page/viewport.
plot_income_distribution <- function(data, newpage = TRUE) {
  stopifnot(requireNamespace("grid", quietly = TRUE))
  required <- c("group", "row", "label", "estimate", "moe90")
  if (!all(required %in% names(data))) stop("data must contain: ", paste(required, collapse = ", "))
  bands <- data[data$row >= 2 & data$row <= 11, , drop = FALSE]
  expected <- expand.grid(row = 2:11, group = c("married", "nonfamily"))
  key <- function(x) paste(x$row, x$group)
  if (nrow(bands) != 20L || !setequal(key(bands), key(expected))) stop("Chart requires all ten brackets for both groups")
  vals <- sapply(c("married", "nonfamily"), function(g) {
    z <- bands[bands$group == g, ]; z$estimate[match(2:11, z$row)]
  })
  if (any(!is.finite(vals)) || any(vals < 0)) stop("Bracket percentages must be finite and nonnegative")
  max_y <- max(10, max(vals) * 1.12)
  cols <- c("#236192", "#D97706")
  labels <- c("<10", "10-<15", "15-<25", "25-<35", "35-<50", "50-<75", "75-<100", "100-<150", "150-<200", "200+")
  if (newpage) grid::grid.newpage()
  # Everything is contained within this viewport; outer margins are reserved for
  # ticks, bracket labels, axis titles, and the legend.
  grid::pushViewport(grid::viewport(x = .5, y = .5, width = .96, height = .94,
                                    name = "income_distribution", clip = "on"))
  grid::grid.rect(gp = grid::gpar(fill = "white", col = NA))
  grid::pushViewport(grid::viewport(x = .57, y = .52, width = .82, height = .70,
                                    xscale = c(.5, 10.5), yscale = c(0, max_y), clip = "on"))
  tick_values <- pretty(c(0, max_y), n = 4)
  tick_values <- tick_values[tick_values >= 0 & tick_values <= max_y]
  for (y in tick_values) {
    grid::grid.lines(x = grid::unit(c(.5, 10.5), "native"), y = grid::unit(y, "native"),
                     gp = grid::gpar(col = "#E4E7EB", lwd = .6))
  }
  for (i in 1:10) for (j in 1:2) {
    x <- i + if (j == 1) -.19 else .19
    grid::grid.rect(x = grid::unit(x, "native"), y = grid::unit(vals[i,j]/2, "native"),
                    width = grid::unit(.34, "native"), height = grid::unit(vals[i,j], "native"),
                    gp = grid::gpar(fill = cols[j], col = NA))
  }
  grid::popViewport()
  # Numeric tick labels sit in the reserved left strip, outside the clipped plot.
  plot_y <- .52 - .70/2
  plot_h <- .70
  for (y in tick_values) {
    grid::grid.text(format(y, trim = TRUE), x = .14,
                    y = plot_y + plot_h * y/max_y, just = "right",
                    gp = grid::gpar(cex = .68, col = "#4B5563"))
  }
  grid::pushViewport(grid::viewport(x = .57, y = .145, width = .82, height = .10,
                                    xscale = c(.5, 10.5), clip = "on"))
  for (i in 1:10) grid::grid.text(labels[i], x = grid::unit(i, "native"), y = .5,
                                   gp = grid::gpar(cex = .61, col = "#374151"))
  grid::popViewport()
  grid::grid.text("Income bracket ($ thousands)", x = .57, y = .065,
                  gp = grid::gpar(cex = .75, col = "#374151"))
  grid::grid.text("Households (%)", x = .055, y = .52, rot = 90,
                  gp = grid::gpar(cex = .72, col = "#374151"))
  grid::grid.rect(x = .46, y = .94, width = .018, height = .025,
                  gp = grid::gpar(fill = cols[1], col = NA))
  grid::grid.text("Married-couple families", x = .475, y = .94, just = "left",
                  gp = grid::gpar(cex = .65, col = "#374151"))
  grid::grid.rect(x = .70, y = .94, width = .018, height = .025,
                  gp = grid::gpar(fill = cols[2], col = NA))
  grid::grid.text("Nonfamily households", x = .715, y = .94, just = "left",
                  gp = grid::gpar(cex = .65, col = "#374151"))
  grid::popViewport()
  invisible(NULL)
}
