# 02_run_models.R -- original manuscript model specifications retained.
library(fixest)
library(splines)
library(dplyr)
input <- "outputs/analysis_complete.rds"
if (!file.exists(input)) stop("Run R/01_prepare_data.R first")
regression_data <- readRDS(input) %>%
  filter(is.finite(PM), is.finite(Scripts_per_ERP_checked),
         Scripts_per_ERP_checked >= 0)
# Main manuscript: LGA and year-month fixed effects; SE clustered by LGA.
model_122_linear <- feols(Scripts_per_ERP_checked ~ PM | LGA_code + YearMonth,
                          data = regression_data, vcov = ~LGA_code)
model_122_nonlinear <- feols(Scripts_per_ERP_checked ~ ns(PM, df = 3) |
                              LGA_code + YearMonth,
                            data = regression_data, vcov = ~LGA_code)
# Exactly July 2019 through June 2020, as in the final original R script.
data_126 <- filter(regression_data, Date >= as.Date("2019-07-01"),
                   Date <= as.Date("2020-06-01"))
model_126_linear <- feols(Scripts_per_ERP_checked ~ PM | LGA_code + YearMonth,
                          data = data_126, vcov = ~LGA_code)
model_126_nonlinear <- feols(Scripts_per_ERP_checked ~ ns(PM, df = 3) |
                              LGA_code + YearMonth,
                            data = data_126, vcov = ~LGA_code)
models <- list(full_linear = model_122_linear, full_nonlinear = model_122_nonlinear,
               black_summer_linear = model_126_linear,
               black_summer_nonlinear = model_126_nonlinear)
saveRDS(models, "outputs/final_models.rds")
capture.output(lapply(models, summary), file = "outputs/model_summaries.txt")
print(etable(model_122_linear, model_122_nonlinear,
             model_126_linear, model_126_nonlinear, digits = 6))
cat("Black Summer nonlinear spline joint test:\n")
print(wald(model_126_nonlinear, keep = "ns\\(PM"))
