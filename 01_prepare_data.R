# 01_prepare_data.R
# Rebuild corrected N05/N06 dispensing outcome and join to mentor's processed PM data.
# This does NOT regenerate PM rasters from NetCDF. See archive for provenance.
# Run from repository root. Required private inputs: see README.

library(readxl)
library(dplyr)
library(tidyr)

input_dir <- Sys.getenv("BUSHFIRE_INPUT_DIR", unset = "private_data")
output_dir <- "outputs"
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

read_psychotropic <- function(path, sheet) {
  if (!file.exists(path)) stop("Missing input: ", path)
  # The original Excel files have an extra header row; the mentor used skip = 1.
  raw <- readxl::read_excel(path, sheet = sheet, skip = 1)
  required <- c("LGA code", "LGA name", "Type of script", "Value")
  if (!all(required %in% names(raw))) stop("Unexpected AIHW headers in ", path,
                                           ". Inspect the workbook before continuing.")
  month_cols <- grep("^[A-Za-z]{3}[- ][0-9]{4}$", names(raw), value = TRUE)
  if (!length(month_cols)) stop("No recognised monthly columns in ", path)
  raw %>%
    filter(`Type of script` %in% c("Psychoanaleptics", "Psycholeptics"),
           Value == "Scripts per ERP") %>%
    select(`LGA code`, `LGA name`, `Type of script`, all_of(month_cols)) %>%
    pivot_longer(all_of(month_cols), names_to = "Month", values_to = "Rate") %>%
    mutate(LGA_code = as.character(`LGA code`),
           Date = as.Date(paste0("01-", gsub(" ", "-", Month)), "%d-%b-%Y"),
           Rate = suppressWarnings(as.numeric(Rate))) %>%
    select(LGA_code, LGA_name = `LGA name`, Date,
           Category = `Type of script`, Rate)
}

old <- read_psychotropic(file.path(input_dir, "AIHW_LGA Data_2002_2015-ATC2.xlsx"), "Table 6")
new <- read_psychotropic(file.path(input_dir, "AIHW_LGA Data_2015_2026.xlsx"), "Sheet 6")
# Original analysis removed January 2015 from older file to avoid overlap.
old <- filter(old, Date != as.Date("2015-01-01"))
combined <- bind_rows(old, new) %>% filter(Date >= as.Date("2004-01-01"),
                                           Date <= as.Date("2023-12-01"))
# A complete outcome requires both ATC categories to have a nonmissing value.
# Verify that no LGA/month/category has duplicate source rows.
duplicates <- combined %>% count(LGA_code, Date, Category) %>% filter(n > 1)
if (nrow(duplicates)) stop("Duplicate LGA-month-category rows; inspect source overlap.")
psychotropic_checked <- combined %>%
  group_by(LGA_code, Date) %>%
  summarise(LGA_name = first(LGA_name),
            Categories_present = n_distinct(Category[!is.na(Rate)]),
            Scripts_per_ERP_checked = if (Categories_present == 2L)
              sum(Rate, na.rm = TRUE) else NA_real_, .groups = "drop")

pm_path <- file.path(input_dir, "PMdays_scripts.csv")
if (!file.exists(pm_path)) stop("Missing mentor's processed PM file: ", pm_path)
pm_raw <- read.csv(pm_path, check.names = FALSE)
needed <- c("LGA_CODE11", "month_year", "PM")
if (!all(needed %in% names(pm_raw))) stop("PM file missing columns: ",
                                        paste(setdiff(needed, names(pm_raw)), collapse = ", "))
pm_exposure <- pm_raw %>%
  mutate(LGA_code = as.character(LGA_CODE11),
         Date = as.Date(paste0("01 ", month_year), "%d %b %Y")) %>%
  select(LGA_code, Date, PM, any_of("hazdays")) %>% distinct()
if (anyDuplicated(pm_exposure[c("LGA_code", "Date")]))
  stop("Duplicate PM observations per LGA-month")

analysis_complete <- pm_exposure %>%
  left_join(psychotropic_checked, by = c("LGA_code", "Date")) %>%
  filter(is.finite(PM), is.finite(Scripts_per_ERP_checked),
         Scripts_per_ERP_checked >= 0) %>%
  mutate(YearMonth = format(Date, "%Y-%m"))

saveRDS(analysis_complete, file.path(output_dir, "analysis_complete.rds"))
cat("Complete rows:", nrow(analysis_complete), "\nLGAs:",
    n_distinct(analysis_complete$LGA_code), "\nMonths:",
    n_distinct(analysis_complete$Date), "\n")
# IMPORTANT: Compare these counts and a few source rows against the final checked
# RStudio analysis before using this pipeline for a published reproduction claim.
