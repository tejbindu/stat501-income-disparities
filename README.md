# STAT 501 final project

Dhanshri Ahir, Dhruv Kalra, Pradnya Apte, and Yash Pathak · Fall 2026

This project compares the national income distributions of married-couple families and nonfamily households using the 2025 American Community Survey 1-year estimates. The analysis answers the three questions in the [proposal](STATS_501_project_proposal.pdf) using the course methods specified in the [project brief](project_description.md).

## Deliverables

- [Final report](output/pdf/stat501-income-disparities.pdf)
- [Income distribution figure](results/income_distribution.pdf), [descriptive estimates](results/descriptive.csv), and [hypothesis tests and confidence intervals](results/contrasts.csv)
- [R analysis](scripts/analyze.R), [figure source](scripts/plot_income.R), [LaTeX report source](report/report.tex), and [report build driver](scripts/report.R)
- [Analysis input](data/s1901_2025_us.csv), [official Census table response](data/census_s1901_2025_us_response.json), [variable metadata](data/S1901_group_metadata.json), and [input rebuild script](data/acquire_s1901_2025.R)

## Reproduce the results

Run these commands from the project root. The analysis and report use the checked-in official Census response and run offline. The response preserves the S1901 estimate and 90% margin-of-error cells used by the analysis, along with the Census API and metadata URLs. Report rendering requires R, `pdflatex`, and the standard LaTeX packages used in `report/report.tex` (geometry, lmodern, microtype, amsmath, booktabs, graphicx, xcolor, and hyperref).

```sh
Rscript scripts/analyze.R
Rscript scripts/report.R
```

To rebuild the CSV from the checked-in official Census response, install the R package `jsonlite` and run `Rscript data/acquire_s1901_2025.R`. The response retains estimates and published 90% margins of error for S1901 columns `C03` and `C04`, rows `001`–`013`. Rows `002`–`011` are within-group percentages, rounded by Census to one decimal place. [Official S1901 national table](https://data.census.gov/table/ACSST1Y2025.S1901?g=010XX00US) · [Census variable definitions](https://api.census.gov/data/2025/acs/acs1/subject/groups/S1901.html)

## Read the analysis output

The mean and $100,000-or-more contrasts subtract the nonfamily estimate from the married-couple estimate. The under-$25,000 contrast subtracts the married-couple estimate from the nonfamily estimate. The mean is in 2025 dollars and differences in shares are in percentage points. All intervals are two-sided 95% intervals. The mean test is two-sided and the two share tests are one-sided. The `bound_` columns use the upper bound on the contrast standard error to check sensitivity to unknown covariances. Ordinary p-values can underflow to zero in R for these contrasts. `log_p` retains the natural log of the primary p-value.
