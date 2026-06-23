---
name: "quarto-report"
description: "Structural and style rules for Quarto reports. Apply whenever creating or editing .qmd files."
---

## Document structure

Every report must have these sections in order:

1. YAML frontmatter (title, author, date, format)
2. Setup chunk: load libraries, source `R/analysis.R`, set global chunk options
3. **Summary:** 3–5 bullet points stating the key findings — written last, placed first
4. Introduction: context and research question
5. Data: brief description, row count, key variables — never hardcoded, always inline R
6. Results: one section per analysis strand, each with a figure or table
7. Discussion / Conclusions

## Code chunks

- Every chunk must have `#| label:` — use kebab-case, unique within the document
- Figure chunks must also have `#| fig-cap:` and `#| fig-alt:`
- Never use `echo: true` in the output — set `echo: false` globally in the setup chunk
- Never show raw R output unless it is the intended result; use `knitr::kable()` or `gt::gt()` for tables

```r
#| label: fig-weekly-cases
#| fig-cap: "Weekly malaria cases by district, May–August 2020"
#| fig-alt: "Line chart showing weekly case counts for each district"
plot_weekly_trend(weekly_df)
```

## Inline R

- All numbers in prose must come from inline R: `` `r nrow(df)` `` not "1,234 rows"
- Percentages: `` `r round(x / n * 100, 1)`% ``
- Dates: `` `r format(min(df$data_date), "%B %Y")` ``

## Cross-references

- Reference every figure: "as shown in @fig-weekly-cases"
- Label pattern: `fig-` prefix for figures, `tbl-` for tables
- Never refer to "the plot above" or "the table below"

## Setup chunk template

```r
#| label: setup
#| include: false
library(tidyverse)
library(here)
library(knitr)
source(here::here("R", "analysis.R"))

knitr::opts_chunk$set(
  echo = FALSE,
  message = FALSE,
  warning = FALSE,
  fig.width = 8,
  fig.height = 5
)
```

## Template

A starter report is available at `.github/skills/quarto-report/assets/template.qmd`.
When creating a new report, copy this file rather than starting from scratch.

## What not to do

- No `setwd()` — use `here::here()` for all paths
- No `install.packages()` in a report
- No hardcoded file paths as strings
- No `print()` around ggplot objects — just call the function
