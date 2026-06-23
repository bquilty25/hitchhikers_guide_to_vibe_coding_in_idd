# The Hitchhiker's Guide to Vibe Coding in IDD

**GitHub Copilot Agents, Best Practices & Reproducible Research**

*Workshop by Billy Quilty — April 2026*

## Overview

An 80-minute hands-on workshop for PhD students in epidemiological modelling. We use a malaria
surveillance dataset to show how configuring GitHub Copilot — rather than just prompting it —
produces a principled, reproducible workflow.

The workshop covers: project repo structure, Copilot workspace instructions, custom specialist
agents, reusable prompt templates, unit testing with testthat, and automation with hooks.

## Workshop Structure

| Part | Topic | Time |
|------|-------|------|
| 1 | Try it yourself (+ ChatGPT) | 10 min |
| 2 | Copilot in RStudio | 5 min |
| 3 | VS Code: project setup & configuration | 15 min |
| 4 | The default agent | 10 min |
| 5 | Custom agents & spec-driven development | 20 min |
| — | Wrap-up | 5 min |

## Prerequisites

1. **VS Code** with the GitHub Copilot extension (chat + agents enabled)
2. **R ≥ 4.3** — [CRAN](https://cran.r-project.org/)
3. **Quarto** — [quarto.org](https://quarto.org/docs/get-started/)
4. **R packages:** `tidyverse`, `testthat`, `styler`, `here`, `knitr`

```r
install.packages(c("tidyverse", "testthat", "styler", "here", "knitr"))
```

5. **GitHub Copilot access** — [GitHub Student Developer Pack](https://education.github.com/pack)
   (free for students) or institutional licence

## Quick Start

```r
# Verify your setup
source("workshop_materials/07_test_setup.R")

# Run the unit tests
testthat::test_dir("tests/testthat")

# Render the example vignette
quarto::quarto_render("vignettes/malaria-surveillance.qmd")
```

## Repository Structure

```
├── .github/
│   ├── copilot-instructions.md         ← project-wide Copilot rules
│   ├── agents/
│   │   └── analyst.agent.md            ← epidemiological analysis specialist
│   └── skills/
│       ├── epi-analysis/SKILL.md       ← epi analysis conventions
│       └── quarto-report/SKILL.md      ← Quarto report conventions
├── R/
│   └── analysis.R                      ← core analysis functions (testable)
├── tests/
│   └── testthat/
│       └── test-analysis.R             ← unit tests mirroring R/analysis.R
├── vignettes/
│   └── malaria-surveillance.qmd        ← example reproducible report
├── data/
│   ├── malaria_facility_count_data.rds ← Epi R Handbook malaria dataset
│   └── malaria_data.csv                ← CSV version of the dataset
├── images/                             ← generated plots (regenerate from code)
├── docs/
│   ├── brief.md
│   └── materials_plan.md
└── workshop_materials/
    ├── 01_workshop_slides.qmd          ← ⭐ Reveal.js presentation slides
    ├── 01_workshop_slides_presenter.qmd ← Presenter version with speaker notes
    ├── 02_manual_analysis.R            ← Manual analysis (no Copilot)
    ├── 03_copilot_demo.R               ← Copilot-assisted analysis demo
    ├── 04_vs_code_demo.md              ← ⭐ Agent workflow demo guide
    ├── 06_analysis_plan.md             ← ⭐ Analysis specification / agent prompt
    └── 07_test_setup.R                 ← Environment and dependency checks
```

## Dataset

The malaria facility count dataset from the [Epi R Handbook](https://epirhandbook.com/):

- **Period:** May–August 2020
- **Variables:** `data_date`, `submitted_date`, `District`, `location_name`,
  `malaria_tot`, `malaria_rdt_0-4`, `malaria_rdt_5-14`, `malaria_rdt_15`
- **Loaded with:** `readRDS(here::here("data", "malaria_facility_count_data.rds"))`

## The `.github/` Configuration

This repo demonstrates a layered Copilot agent configuration:

- **`copilot-instructions.md`** — read at the start of every Copilot session; sets language,
  style, and project context
- **`agents/analyst.agent.md`** — epidemiological analysis specialist selectable in the
  VS Code Copilot Chat dropdown; loads both skills automatically
- **`skills/epi-analysis/SKILL.md`** — epi-specific rules: epi weeks, age bands, reporting delay
- **`skills/quarto-report/SKILL.md`** — Quarto conventions: chunk labels, inline R, figure
  cross-references

See `workshop_materials/04_vs_code_demo.md` for a complete usage guide with troubleshooting.

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Agent not in Copilot picker | Check YAML frontmatter in `.github/agents/*.agent.md` — no tabs, no unescaped colons |
| Instructions not loading | Verify `applyTo` glob matches your file path |
| Tests failing | Run `source("R/analysis.R")` first; check the data file exists |
| Quarto render fails | Run `quarto check` in terminal to diagnose |

## Workshop Instructors

- **Billy Quilty** — billy.quilty@charite.de

## Licence

These workshop materials are provided for educational reuse — adapt and share with attribution.
