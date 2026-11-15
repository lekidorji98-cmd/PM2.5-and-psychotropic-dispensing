# PM2.5 Exposure and Psychotropic Medication Dispensing During Australia's Black Summer Bushfires

## Overview

This repository contains R code supporting the research study:

**Association Between Ambient PM2.5 and Psychotropic Medication Dispensing During the 2019–2020 Black Summer Bushfires in Australia.**

The study examines associations between ambient fine particulate matter (PM2.5) exposure and psychotropic medication dispensing across Australian Local Government Areas (LGAs).

## Study Design

The study uses longitudinal monthly LGA-level data from January 2004 to December 2023.

The analyses include:

- Linear fixed-effects regression models.
- Nonlinear models using natural cubic splines.
- Analyses focusing on the 2019–2020 Black Summer period.
- Sensitivity analyses assessing the robustness of findings.

Models account for LGA and calendar-month fixed effects, with standard errors clustered by LGA.

## Data Sources

Psychotropic medication dispensing data were obtained from the Australian Institute of Health and Welfare (AIHW).

Ambient PM2.5 exposure estimates were derived from the CARDAT air pollution dataset.

## Repository Files

- `01_prepare_data.R` — prepares the analysis dataset.
- `02_run_models.R` — performs the main regression analyses.
- `03_generate_figures_tables.R` — generates research figures and tables.

## Data Availability

The underlying datasets are not included in this repository.

Access to source datasets is subject to the relevant data providers' access conditions. In particular, the CARDAT exposure data are not redistributed here.

## Reproducibility

The analyses were conducted using R. To reproduce the findings, users require access to the underlying datasets and the R packages specified in the scripts.

## Research Status

This repository supports an academic manuscript being prepared for submission to *GeoHealth*.

## Contact

For questions regarding the research or code, please use the GitHub Issues section of this repository.
