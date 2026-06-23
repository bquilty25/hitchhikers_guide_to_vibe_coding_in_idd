# Malaria Surveillance Analysis — Core Functions
# Reusable, testable functions for the malaria facility count dataset.
# These are sourced by vignettes and scripts; not run directly.

library(tidyverse)
library(lubridate)
library(scales)
library(here)

#' Load malaria surveillance data
#'
#' @param path Path to .rds file. Defaults to the project data directory.
#' @return A tibble with `data_date` and `submitted_date` parsed as Date.
load_malaria_data <- function(
    path = here::here("data", "malaria_facility_count_data.rds")) {
  readRDS(path) |>
    mutate(
      data_date = as.Date(data_date),
      submitted_date = as.Date(submitted_date)
    )
}

#' Add derived columns to malaria data
#'
#' Adds `reporting_delay`, `week`, `month`, and age-group proportion columns.
#'
#' @param df Raw malaria data tibble (output of `load_malaria_data()`).
#' @return Tibble with additional derived columns.
prep_malaria_data <- function(df) {
  df |>
    mutate(
      reporting_delay = as.numeric(submitted_date - data_date),
      week = floor_date(data_date, "week"),
      month = floor_date(data_date, "month"),
      prop_0_4 = `malaria_rdt_0-4` / malaria_tot,
      prop_5_14 = `malaria_rdt_5-14` / malaria_tot,
      prop_15_plus = `malaria_rdt_15` / malaria_tot
    ) |>
    mutate(
      across(
        starts_with("prop_"),
        ~ replace_na(replace(., !is.finite(.), NA_real_), 0)
      )
    )
}

#' Aggregate malaria data to weekly level by district
#'
#' @param df Prepared malaria data (output of `prep_malaria_data()`).
#' @return Tibble with one row per week × district combination.
weekly_summary <- function(df) {
  df |>
    group_by(week, District) |>
    summarise(
      total_cases = sum(malaria_tot, na.rm = TRUE),
      total_0_4 = sum(`malaria_rdt_0-4`, na.rm = TRUE),
      total_5_14 = sum(`malaria_rdt_5-14`, na.rm = TRUE),
      total_15_plus = sum(`malaria_rdt_15`, na.rm = TRUE),
      avg_reporting_delay = mean(reporting_delay, na.rm = TRUE),
      num_facilities = n(),
      .groups = "drop"
    ) |>
    complete(week, District, fill = list(
      total_cases = 0,
      total_0_4 = 0,
      total_5_14 = 0,
      total_15_plus = 0,
      num_facilities = 0L
    )) |>
    mutate(
      prop_0_4 = total_0_4 / total_cases,
      prop_5_14 = total_5_14 / total_cases,
      prop_15_plus = total_15_plus / total_cases
    ) |>
    mutate(
      across(
        starts_with("prop_"),
        ~ replace_na(replace(., !is.finite(.), NA_real_), 0)
      )
    )
}

#' Summarise malaria cases by district
#'
#' @param df Prepared malaria data (output of `prep_malaria_data()`).
#' @return Tibble with one row per district including totals and peak date.
summarise_by_district <- function(df) {
  df |>
    group_by(District) |>
    summarise(
      total_cases = sum(malaria_tot, na.rm = TRUE),
      total_0_4 = sum(`malaria_rdt_0-4`, na.rm = TRUE),
      total_5_14 = sum(`malaria_rdt_5-14`, na.rm = TRUE),
      total_15_plus = sum(`malaria_rdt_15`, na.rm = TRUE),
      avg_reporting_delay = mean(reporting_delay, na.rm = TRUE),
      num_facilities = n_distinct(location_name),
      peak_date = data_date[which.max(malaria_tot)],
      .groups = "drop"
    ) |>
    mutate(
      prop_0_4 = total_0_4 / total_cases,
      prop_5_14 = total_5_14 / total_cases,
      prop_15_plus = total_15_plus / total_cases
    )
}

#' Plot weekly malaria cases by district
#'
#' @param weekly_df Weekly summary tibble (output of `weekly_summary()`).
#' @return A ggplot object.
plot_temporal_trends <- function(weekly_df) {
  ggplot(weekly_df, aes(x = week, y = total_cases, colour = District)) +
    geom_line(linewidth = 0.8) +
    geom_smooth(
      aes(group = District),
      method = "loess", se = FALSE, linetype = "dashed",
      linewidth = 0.4, alpha = 0.6
    ) +
    labs(
      title = "Weekly Malaria Cases by District",
      subtitle = "May–August 2020",
      x = "Date",
      y = "Total cases",
      colour = "District"
    ) +
    theme_minimal() +
    theme(
      legend.position = "bottom",
      axis.text.x = element_text(angle = 45, hjust = 1)
    ) +
    scale_x_date(date_labels = "%b %d", date_breaks = "2 weeks")
}

#' Plot age group distribution of malaria cases
#'
#' Returns a stacked area chart of age-group proportions, faceted by district.
#'
#' @param weekly_df Weekly summary tibble (output of `weekly_summary()`).
#' @return A ggplot object.
plot_age_distribution <- function(weekly_df) {
  weekly_df |>
    select(week, District, prop_0_4, prop_5_14, prop_15_plus) |>
    pivot_longer(
      cols = starts_with("prop_"),
      names_to = "age_group",
      values_to = "proportion"
    ) |>
    mutate(age_group = case_when(
      age_group == "prop_0_4" ~ "0-4 years",
      age_group == "prop_5_14" ~ "5-14 years",
      age_group == "prop_15_plus" ~ "15+ years"
    )) |>
    ggplot(aes(x = week, y = proportion, fill = age_group)) +
    geom_area() +
    facet_wrap(~District, scales = "free_y") +
    labs(
      title = "Age Group Distribution of Malaria Cases",
      x = "Date",
      y = "Proportion of cases",
      fill = "Age group"
    ) +
    theme_minimal() +
    theme(
      legend.position = "bottom",
      axis.text.x = element_text(angle = 45, hjust = 1)
    ) +
    scale_y_continuous(labels = percent_format()) +
    scale_x_date(date_labels = "%b %d", date_breaks = "2 weeks")
}

#' Plot average reporting delay over time by district
#'
#' @param weekly_df Weekly summary tibble (output of `weekly_summary()`).
#' @return A ggplot object.
plot_reporting_delays <- function(weekly_df) {
  ggplot(weekly_df, aes(x = week, y = avg_reporting_delay, colour = District)) +
    geom_line(linewidth = 0.8) +
    labs(
      title = "Average Reporting Delay by District",
      subtitle = "Days between data collection and submission",
      x = "Date",
      y = "Average reporting delay (days)",
      colour = "District"
    ) +
    theme_minimal() +
    theme(
      legend.position = "bottom",
      axis.text.x = element_text(angle = 45, hjust = 1)
    ) +
    scale_x_date(date_labels = "%b %d", date_breaks = "2 weeks")
}
