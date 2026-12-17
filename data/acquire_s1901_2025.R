# Rebuild the analysis snapshot from preserved official Census table response.
# Run from project root; requires jsonlite.
response <- jsonlite::fromJSON(
  file.path('data', 'census_s1901_2025_us_response.json'), simplifyVector = FALSE
)$response
raw_data <- response$data
headers <- unlist(raw_data[[1]])
values <- raw_data[[2]]
names(values) <- headers
stopifnot(identical(unname(values[['GEO_ID']]), '0100000US'),
          identical(unname(values[['NAME']]), 'United States'))
variables <- jsonlite::fromJSON(file.path('data', 'S1901_group_metadata.json'))$variables
parts <- list()
groups <- c(married = 'C03', nonfamily = 'C04')
for (group in names(groups)) {
  col <- unname(groups[[group]])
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
stopifnot(nrow(out) == 26L, all(is.finite(out$estimate)),
          all(is.finite(out$moe90)), all(out$moe90 >= 0))
write.csv(out, file.path('data', 's1901_2025_us.csv'), row.names = FALSE, na = '')
