library(testthat)
library(tidyverse)
library(here)

source(here::here("R", "analysis.R"))

# ---- load_malaria_data -------------------------------------------------------

test_that("load_malaria_data returns a data frame with expected columns", {
  df <- load_malaria_data()
  expect_s3_class(df, "data.frame")
  required_cols <- c(
    "data_date", "submitted_date", "District",
    "location_name", "malaria_tot",
    "malaria_rdt_0-4", "malaria_rdt_5-14", "malaria_rdt_15"
  )
  expect_true(all(required_cols %in% names(df)))
})

test_that("load_malaria_data parses dates correctly", {
  df <- load_malaria_data()
  expect_s3_class(df$data_date, "Date")
  expect_s3_class(df$submitted_date, "Date")
})

test_that("load_malaria_data returns non-empty data", {
  df <- load_malaria_data()
  expect_gt(nrow(df), 0)
})

# ---- prep_malaria_data -------------------------------------------------------

test_that("prep_malaria_data adds expected derived columns", {
  df <- load_malaria_data() |> prep_malaria_data()
  derived_cols <- c(
    "reporting_delay", "week", "month",
    "prop_0_4", "prop_5_14", "prop_15_plus"
  )
  expect_true(all(derived_cols %in% names(df)))
})

test_that("prep_malaria_data reporting_delay is non-negative", {
  df <- load_malaria_data() |> prep_malaria_data()
  expect_true(all(df$reporting_delay >= 0, na.rm = TRUE))
})

test_that("prep_malaria_data proportions are in [0, 1]", {
  df <- load_malaria_data() |> prep_malaria_data()
  expect_true(all(df$prop_0_4 >= 0 & df$prop_0_4 <= 1, na.rm = TRUE))
  expect_true(all(df$prop_5_14 >= 0 & df$prop_5_14 <= 1, na.rm = TRUE))
  expect_true(all(df$prop_15_plus >= 0 & df$prop_15_plus <= 1, na.rm = TRUE))
})

test_that("prep_malaria_data week is floored to week boundary", {
  df <- load_malaria_data() |> prep_malaria_data()
  expect_s3_class(df$week, "Date")
  # All week values should equal floor_date of data_date
  expected <- lubridate::floor_date(df$data_date, "week")
  expect_equal(df$week, expected)
})

# ---- weekly_summary ----------------------------------------------------------

test_that("weekly_summary has one row per week-district combination", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  n_expected <- n_distinct(df$week) * n_distinct(df$District)
  expect_equal(nrow(df), n_expected)
})

test_that("weekly_summary total_cases is non-negative", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  expect_true(all(df$total_cases >= 0))
})

test_that("weekly_summary proportions are in [0, 1]", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  expect_true(all(df$prop_0_4 >= 0 & df$prop_0_4 <= 1, na.rm = TRUE))
  expect_true(all(df$prop_5_14 >= 0 & df$prop_5_14 <= 1, na.rm = TRUE))
  expect_true(all(df$prop_15_plus >= 0 & df$prop_15_plus <= 1, na.rm = TRUE))
})

# ---- summarise_by_district ---------------------------------------------------

test_that("summarise_by_district has one row per district", {
  raw <- load_malaria_data() |> prep_malaria_data()
  summary_df <- summarise_by_district(raw)
  expect_equal(nrow(summary_df), n_distinct(raw$District))
})

test_that("summarise_by_district peak_date is a valid date in the data", {
  raw <- load_malaria_data() |> prep_malaria_data()
  summary_df <- summarise_by_district(raw)
  expect_s3_class(summary_df$peak_date, "Date")
  expect_true(all(summary_df$peak_date %in% raw$data_date))
})

# ---- plot functions ----------------------------------------------------------

test_that("plot_temporal_trends returns a ggplot object", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  p <- plot_temporal_trends(df)
  expect_s3_class(p, "gg")
})

test_that("plot_age_distribution returns a ggplot object", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  p <- plot_age_distribution(df)
  expect_s3_class(p, "gg")
})

test_that("plot_reporting_delays returns a ggplot object", {
  df <- load_malaria_data() |> prep_malaria_data() |> weekly_summary()
  p <- plot_reporting_delays(df)
  expect_s3_class(p, "gg")
})
