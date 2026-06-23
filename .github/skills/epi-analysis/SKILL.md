---
name: "epi-analysis"
description: "Epidemiological analysis patterns for malaria facility surveillance data in R."
---

## Domain concepts

- **Epi week:** use `lubridate::epiweek()` — not calendar week
- **Reporting delay:** `submitted_date - data_date`, in days; values < 0 indicate data entry errors
- **Age bands:** three groups — `malaria_rdt_0-4`, `malaria_rdt_5-14`, `malaria_rdt_15`
- **District:** primary grouping variable; validate levels against expected list before analysis

## Analysis conventions

- Check `glimpse()` and `count(District)` before writing any analysis code
- Stratify summaries by District and age band unless a single stratum is explicitly requested
- Flag implausible values: dates in the future, negative case counts, reporting delay < 0
- Use `here::here()` for all file paths — never hardcoded strings

## Output conventions

- Plots: `ggplot2` with `theme_minimal()`, returned as objects from functions; saved with `ggsave()` to `here::here("images", ...)`
- Reports: Quarto `.qmd` in `vignettes/`; no hardcoded numbers — use inline R
- Functions: reusable logic in `R/analysis.R`, sourced by reports
