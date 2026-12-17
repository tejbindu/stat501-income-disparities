# Report prose and layout guidance

Title: Income disparities between married-couple families and nonfamily households
Subtitle: United States | 2025 American Community Survey
Course: STAT 501 · Fall 2026
Authors: Dhanshri Ahir, Dhruv Kalra, Pradnya Apte, Yash Pathak

Four pages, with a page for each required section. Adapt formatting and insert computed values in the marked spots. Use the prose below in the report with light revisions for fit. Place Section titles as Introduction, Data, Analysis, Conclusions. Bracketed editorial instructions are not prose. Link/reference locations on page 4 should fit and be readable. Page 1 can include a compact three-question numbered list as laid out below and a lead result once verified, no need for unrelated decor. Aim for restrained academic layout.

## Page 1 — Introduction

National income averages can conceal how resources are distributed across different living arrangements. A family with two spouses may combine income from several members, while many nonfamily households consist of one person. Comparing both typical income and the shares at each end of the distribution gives a clearer picture of the size and shape of the gap.

This study uses the U.S. Census Bureau's 2025 American Community Survey (ACS) 1-year estimates for the United States. We compare married-couple families with nonfamily households on three questions.

1. Does mean annual income differ between married-couple families and nonfamily households?
2. Is income of $100,000 or more more common among married-couple families?
3. Is income below $25,000 more common among nonfamily households?

We compare national means and threshold shares, use 95% confidence intervals to quantify the gaps, and test the three hypotheses at the 5% level. All incomes refer to the past 12 months and are expressed in 2025 inflation-adjusted dollars. The comparisons describe a single survey year.

[If desired, use compact descriptive cards with the three estimated gaps, each explicitly oriented or described in its own label.]

## Page 2 — Data

The underlying unit is an occupied U.S. household classified by its relationship to the householder. A married-couple family has a householder living with a spouse. A nonfamily householder lives alone or only with people unrelated to them. Other family households are outside the comparison. We use the S1901 columns as published. The ACS family income measure sums income from family members aged 15 or older. The household income measure includes income from the householder and other household members aged 15 or older. The unit counts in Table 1 are survey-weighted population estimates.

The public table supplies estimated totals, means, medians, and percentages for ten income brackets with 90% margins of error (MOEs). The grouping variable is household type. Income is the numerical response, with two binary threshold indicators summarized by their within-group shares.

[Table 1. Published estimates by household type. Show weighted count, mean and median. Include legend/caption identifying 90% MOEs if displayed.]

[Figure 1. Income distribution by household type. Include ten brackets, separate bars for each group, and clear group-specific percent denominator. Source listed on page 4.]

[One short chart description using verified results, such as which group is more concentrated in the lowest and top brackets, and where the midpoint falls.]

## Page 3 — Analysis

For the mean, the null hypothesis is that the population means are equal and the alternative is that they differ. For the $100,000-or-more share, the alternative is that married-couple families have a higher share. For the below-$25,000 share, the alternative is that nonfamily households have a higher share. Each directional null sets the signed difference at zero or below. We use a two-sided test for the mean and one-sided tests for the two shares. Each share combines three adjacent published brackets.

We divided each published 90% MOE by 1.645 to estimate its standard error. For each difference we combined these errors in quadrature, assuming zero covariance between the published components. We computed z = difference / SE and reported two-sided 95% intervals as difference ± 1.96 × SE. The national ACS estimates and small published MOEs support a normal approximation for these contrasts. The Census table contains survey-weighted summaries, so it supplies neither household-level observations for a t test nor unweighted counts for a two-proportion z test.

[Table 2. For each contrast list group-specific estimates, signed difference, 95% CI, z and p, arranging in two compact tables if space requires. Explain directions and percent versus percentage-point units.]

[Interpret confidence intervals directly in context. A full sentence or two with directions, magnitude and/or intervals. State the test decision for every contrast and that reported p values are per comparison. Use p < 0.001 if confirmed, never p=0.]

## Page 4 — Conclusions

[Insert one short lead conclusion answering all three questions with estimated gaps or proportions.]

The published table omits the covariances between its estimates. As a sensitivity check, we added the component standard errors to get an upper bound on the standard error of each contrast. This follows from the triangle inequality and allows any correlations among the component estimates. [Report wider 95% intervals and whether decisions changed. Cite the normal approximation also applies to this check.]

These differences are descriptive. Household size and number of earners affect combined income, and the national totals also pool households that differ in age, employment and local costs. The table does not show whether members share resources equally. Sampling intervals address sampling variability. Survey nonresponse, reporting errors and imputation may also affect the estimates.

A follow-up could use ACS public-use microdata and its replicate weights to estimate sampling uncertainty directly and compare households of similar size or with the same number of earners. If we collected new data, we would sample households across regions and record household composition, number of earners and income for each member. This would let us assess whether the group gaps persist for comparable households and examine income per person.

References
1. U.S. Census Bureau. 2025 ACS 1-Year Estimates, table S1901, United States. https://data.census.gov/table/ACSST1Y2025.S1901?g=010XX00US
2. U.S. Census Bureau. Instructions for Applying Statistical Testing to ACS Data. https://www2.census.gov/programs-surveys/acs/tech_docs/statistical_testing/2025_Instructions_for_Stat_Testing_ACS.pdf
3. U.S. Census Bureau. 2025 ACS Subject Definitions, Household Type and Income. https://www2.census.gov/programs-surveys/acs/tech_docs/subject_definitions/2025_ACSSubjectDefinitions.pdf
