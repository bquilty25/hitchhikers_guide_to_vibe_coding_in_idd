# Project Guidelines

## Language & Tools

- **Language:** R (≥ 4.3)
- **Data manipulation:** tidyverse (`dplyr`, `tidyr`, `readr`, `lubridate`)
- **Visualisation:** `ggplot2` with `theme_minimal()` as default theme
- **Reports:** Quarto (`.qmd`) rendering to HTML
- **File paths:** `here::here()` for all paths — never hardcoded strings or `setwd()`
- **Testing:** `testthat` framework; tests live in `tests/testthat/`

## Code Style

- **Naming:** `snake_case` for all functions, variables, and file names
- **Pipe:** native pipe `|>` (not magrittr `%>%`)
- **Imports:** `library()` calls at the top of every script; never `require()`
- **Functions over scripts:** analysis logic goes in named functions in `R/`, not inline in scripts

## Project Structure

- `R/analysis.R` — core analysis functions (load, prepare, summarise, plot)
- `tests/testthat/` — unit tests mirroring `R/` structure
- `vignettes/` — Quarto documents that source from `R/`
- `data/` — raw data files (do not modify)
- `images/` — generated plots (do not commit binary blobs; regenerate from code)

## Output Standards

- No hardcoded numbers in Quarto text — use inline R (`` `r nrow(df)` ``)
- Every code chunk has a `#| label:`; figure chunks also have `#| fig-cap:`
- Cross-reference figures with `@fig-label`
- Tables via `knitr::kable()` or `gt::gt()`

## Keeping the Repo Current

- Update `README.md` when adding new files or changing the repo structure
- Keep `tests/testthat/` in sync with `R/` — every exported function should have tests
