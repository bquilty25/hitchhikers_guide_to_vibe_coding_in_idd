# Test Setup Script — Hitchhiker's Guide to Vibe Coding in IDD
# Verifies that all packages, files, and project structure are ready.

# Test 1: Load required packages
cat("Testing package loading...\n")
required_packages <- c(
    "tidyverse", "ggplot2", "lubridate", "scales",
    "knitr", "here", "testthat", "styler"
)

for (pkg in required_packages) {
    if (requireNamespace(pkg, quietly = TRUE)) {
        cat("\u2713", pkg, "available\n")
    } else {
        cat("\u2717", pkg, "not installed — run: install.packages(\"", pkg, "\")\n", sep = "")
    }
}

if (!requireNamespace("here", quietly = TRUE)) {
    stop("The 'here' package is required. Install with: install.packages('here')")
}
library(here)

# Test 2: Check if data files exist
cat("\nTesting data files...\n")
data_files <- c(
    here::here("data", "malaria_facility_count_data.rds"),
    here::here("data", "malaria_data.csv")
)

for (file in data_files) {
    if (file.exists(file)) {
        cat("✓", file, "exists\n")
    } else {
        cat("✗", file, "missing\n")
    }
}

# Test 3: Load and examine data
cat("\nTesting data loading...\n")
tryCatch(
    {
        malaria_data <- readRDS(data_files[1])
        cat("✓ Data loaded successfully\n")
        cat("  - Rows:", nrow(malaria_data), "\n")
        cat("  - Columns:", ncol(malaria_data), "\n")
        cat("  - Districts:", length(unique(malaria_data$District)), "\n")
        cat("  - Facilities:", length(unique(malaria_data$location_name)), "\n")
        cat("  - Date range:", min(malaria_data$data_date), "to", max(malaria_data$data_date), "\n")
    },
    error = function(e) {
        cat("✗ Data loading failed:", e$message, "\n")
    }
)

# Test 4: Check project structure (.github/ and R/)
cat("\nTesting project structure...\n")

expected_dirs <- c(
    here::here(".github"),
    here::here(".github", "instructions"),
    here::here(".github", "agents"),
    here::here(".github", "prompts"),
    here::here(".github", "hooks"),
    here::here("R"),
    here::here("tests", "testthat"),
    here::here("vignettes")
)

for (d in expected_dirs) {
    rel <- gsub(here::here(), ".", d, fixed = TRUE)
    if (dir.exists(d)) {
        cat("\u2713", rel, "exists\n")
    } else {
        cat("\u2717", rel, "missing\n")
    }
}

expected_files <- c(
    here::here(".github", "copilot-instructions.md"),
    here::here(".github", "instructions", "r-style.instructions.md"),
    here::here(".github", "instructions", "quarto-style.instructions.md"),
    here::here(".github", "agents", "analyst.agent.md"),
    here::here(".github", "agents", "tester.agent.md"),
    here::here(".github", "agents", "documenter.agent.md"),
    here::here(".github", "prompts", "new-analysis.prompt.md"),
    here::here(".github", "prompts", "create-vignette.prompt.md"),
    here::here(".github", "hooks", "post-edit.json"),
    here::here("R", "analysis.R"),
    here::here("tests", "testthat", "test-analysis.R"),
    here::here("vignettes", "malaria-surveillance.qmd")
)

for (f in expected_files) {
    rel <- gsub(here::here(), ".", f, fixed = TRUE)
    if (file.exists(f)) {
        cat("\u2713", rel, "\n")
    } else {
        cat("\u2717", rel, "missing\n")
    }
}

# Test 5: Source R/analysis.R and run unit tests
cat("\nRunning unit tests...\n")
if (file.exists(here::here("R", "analysis.R"))) {
    tryCatch(
        {
            results <- testthat::test_dir(here::here("tests", "testthat"), reporter = "minimal")
            cat("\u2713 Tests complete\n")
        },
        error = function(e) {
            cat("\u2717 Tests failed:", e$message, "\n")
        }
    )
} else {
    cat("  Skipped — R/analysis.R not found\n")
}

# Test 6: Check Quarto availability
cat("\nTesting Quarto availability...\n")
quarto_path <- Sys.which("quarto")
if (nchar(quarto_path) > 0) {
    quarto_version <- system2(quarto_path, "--version", stdout = TRUE, stderr = FALSE)
    cat("✓ Quarto is available\n")
    if (length(quarto_version) > 0) {
        cat("  Version:", quarto_version[1], "\n")
    }
} else {
    cat("✗ Quarto not found or not working\n")
}

cat("\n=== Setup Check Complete ===\n")
cat("All \u2713 items are ready. Fix any \u2717 items before the workshop.\n")
cat("\nQuick install for missing packages:\n")
cat("  install.packages(c('tidyverse', 'testthat', 'styler', 'here', 'knitr', 'quarto'))\n")
