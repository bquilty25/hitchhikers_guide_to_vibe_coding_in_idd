# Malaria Surveillance Analysis — Specification

## Purpose

This document is a **specification for the Analyst agent**. It defines what to build, how to build it,
and acceptance criteria. Each criterion maps directly to a test in `tests/testthat/test-analysis.R`.

Hand this document to the Analyst agent:
> *"Read `workshop_materials/06_analysis_plan.md` and implement the functions and Quarto report it describes."*

---

## Environment

- **Language:** R with tidyverse
- **File paths:** `here::here()` throughout — no hardcoded strings
- **Output format:** Quarto document (`.qmd`) rendering to HTML
- **Functions:** place reusable logic in `R/analysis.R`; vignettes source from there

---

## Data

**File:** `here::here("data", "malaria_facility_count_data.rds")`

| Column | Type | Description |
|--------|------|-------------|
| `data_date` | Date | When cases were recorded |
| `submitted_date` | Date | When data was submitted |
| `District` | character | Geographic district |
| `location_name` | character | Facility identifier |
| `malaria_tot` | integer | Total cases |
| `malaria_rdt_0-4` | integer | Cases aged 0–4 |
| `malaria_rdt_5-14` | integer | Cases aged 5–14 |
| `malaria_rdt_15` | integer | Cases aged 15+ |

---

## Functions to implement (`R/analysis.R`)

### `load_malaria_data(path)`

Load data and parse date columns.

**Acceptance criteria:**
- Returns a `data.frame`/tibble
- `data_date` and `submitted_date` are class `Date`
- Contains the 8 columns listed above

### `prep_malaria_data(df)`

Add derived columns: `reporting_delay`, `week`, `month`, `prop_0_4`, `prop_5_14`, `prop_15_plus`.

**Acceptance criteria:**
- `reporting_delay` = `submitted_date - data_date` (numeric, ≥ 0)
- `week` = floor of `data_date` to week boundary
- All `prop_*` columns are in [0, 1]

### `weekly_summary(df)`

Aggregate to one row per week × district.

**Acceptance criteria:**
- Returns exactly `n_distinct(week) × n_distinct(District)` rows
- `total_cases` ≥ 0 for all rows

### `summarise_by_district(df)`

One row per district with totals, mean delay, facility count, and peak date.

**Acceptance criteria:**
- Returns exactly `n_distinct(District)` rows
- `peak_date` is a valid `Date` value present in the input data

### `plot_temporal_trends(weekly_df)` → ggplot

Line plot of total cases over time by district.

**Acceptance criteria:** returns an object of class `gg`

### `plot_age_distribution(weekly_df)` → ggplot

Stacked area chart of age-group proportions over time, faceted by district.

**Acceptance criteria:** returns an object of class `gg`

### `plot_reporting_delays(weekly_df)` → ggplot

Line plot of average reporting delay over time by district.

**Acceptance criteria:** returns an object of class `gg`

---

## Quarto report (`vignettes/malaria-surveillance.qmd`)

Build a Quarto document with these sections:

1. **Introduction** — dataset overview (n observations, n districts, date range — computed from data)
2. **Temporal trends** — `@fig-temporal` with caption; district summary table (`@tbl-district`)
3. **Age distribution** — `@fig-age` with caption
4. **Reporting delays** — `@fig-delays` + `@tbl-delays` with median delay and % reported within 7 days
5. **Conclusions** — main findings
6. **How to reproduce** — commands to re-run tests and re-render

**Required YAML header:**

```yaml
---
title: "Malaria Surveillance Analysis"
date: today
format:
  html:
    toc: true
    embed-resources: true
    theme: flatly
execute:
  message: false
  warning: false
---
```

**Quality standards:**

- No hardcoded numbers in prose — inline R only: `` `r nrow(df)` ``
- `#| label:` on every chunk; `#| fig-cap:` on every figure chunk
- Source `R/analysis.R` via `here::here()`; no analysis code duplicated in the document
- Renders successfully from a fresh R session with `quarto render`
