# Rebuild the analysis snapshot from preserved official Census table response.
# Run from project root; requires jsonlite.
response <- jsonlite::fromJSON(
  file.path('data', 'census_s1901_2025_us_response.json'), simplifyVector = FALSE
)$response
data <- response$data
headers <- unlist(data[[1]])
values <- unlist(data[[2]])
names(values) <- headers
variables <- jsonlite::fromJSON(file.path('data', 'S1901_group_metadata.json'))$variables
parts <- list()
for (item in list(married = 'C03', nonfamily = 'C04')) {
  group <- names(item)
  col <- unname(unlist(item))
  for (row in 1:13) {
    suffix <- sprintf('%03d', row)
    est <- sprintf('S1901_%s_%sE', col, suffix)
    moe <- sprintf('S1901_%s_%sM', col, suffix)
    parts[[length(parts) + 1]] <- data.frame(
      group = group, row = row,
      label = sub('^.*!!', '', variables[[est]]$label),
      estimate = as.numeric(values[[est]]), moe90 = as.numeric(values[[moe]]),
      stringsAsFactors = FALSE
    )
  }
}
out <- do.call(rbind, parts)
stopifnot(nrow(out) == 26L, all(is.finite(out$estimate)), all(is.finite(out$moe90)))
write.csv(out, file.path('data', 's1901_2025_us.csv'), row.names = FALSE, na = '')
