# Reusable base-grid chart for the S1901 income distribution.
# data must contain group, row, label, estimate, and moe90.
plot_income_distribution <- function(data) {
  stopifnot(requireNamespace("grid", quietly = TRUE))
  bands <- data[data$row >= 2 & data$row <= 11, , drop = FALSE]
  bands <- bands[order(bands$row, bands$group), , drop = FALSE]
  expected <- expand.grid(row = 2:11, group = c("married", "nonfamily"))
  key <- function(x) paste(x$row, x$group)
  if (!setequal(key(bands), key(expected))) stop("Chart requires all ten brackets for both groups")
  labs <- vapply(2:11, function(i) unique(bands$label[bands$row == i])[1], character(1))
  vals <- sapply(c("married", "nonfamily"), function(g) {
    z <- bands[bands$group == g, ]; z$estimate[match(2:11, z$row)]
  })
  max_y <- max(vals, na.rm = TRUE) * 1.18
  cols <- c("#236192", "#D97706")
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(xscale = c(0.5, 10.5), yscale = c(0, max_y),
                                    clip = "off", width = grid::unit(1, "npc"),
                                    height = grid::unit(1, "npc")))
  grid::grid.rect(gp = grid::gpar(fill = "white", col = NA))
  for (y in pretty(c(0, max_y), n = 4)) {
    if (y >= 0 && y <= max_y) {
      grid::grid.lines(x = grid::unit(c(.07, .98), "npc"), y = grid::unit(y/max_y, "npc"),
                       gp = grid::gpar(col = "#E4E7EB", lwd = .6))
      grid::grid.text(format(y, trim = TRUE), x = grid::unit(.055, "npc"),
                      y = grid::unit(y/max_y, "npc"), just = "right",
                      gp = grid::gpar(cex = .7, col = "#4B5563"))
    }
  }
  for (i in 1:10) for (j in 1:2) {
    x <- i + if (j == 1) -.19 else .19
    grid::grid.rect(x = grid::unit(x, "native"), y = grid::unit(vals[i,j]/2, "native"),
                    width = grid::unit(.34, "native"), height = grid::unit(vals[i,j], "native"),
                    gp = grid::gpar(fill = cols[j], col = NA))
  }
  for (i in 1:10) grid::grid.text(labs[i], x = grid::unit(i, "native"), y = grid::unit(-.045, "npc"),
                                   just = "top", gp = grid::gpar(cex = .66, col = "#374151"))
  grid::grid.text("Household income bracket", x = grid::unit(.53, "npc"), y = grid::unit(-.20, "npc"),
                  gp = grid::gpar(cex = .8, col = "#374151"))
  grid::grid.text("Share of households (%)", x = grid::unit(.012, "npc"), y = grid::unit(.52, "npc"),
                  rot = 90, gp = grid::gpar(cex = .75, col = "#374151"))
  grid::grid.rect(x = grid::unit(.70, "npc"), y = grid::unit(1.08, "npc"),
                  width = grid::unit(.018, "npc"), height = grid::unit(.035, "npc"),
                  gp = grid::gpar(fill = cols[1], col = NA))
  grid::grid.text("Married-couple families", x = grid::unit(.715, "npc"), y = grid::unit(1.08, "npc"),
                  just = "left", gp = grid::gpar(cex = .7))
  grid::grid.rect(x = grid::unit(.87, "npc"), y = grid::unit(1.08, "npc"),
                  width = grid::unit(.018, "npc"), height = grid::unit(.035, "npc"),
                  gp = grid::gpar(fill = cols[2], col = NA))
  grid::grid.text("Nonfamily households", x = grid::unit(.885, "npc"), y = grid::unit(1.08, "npc"),
                  just = "left", gp = grid::gpar(cex = .7))
  grid::popViewport()
  invisible(NULL)
}
