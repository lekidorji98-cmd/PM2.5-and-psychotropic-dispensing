# 03_generate_figures_tables.R -- tables and exploratory trends from fitted models.
library(dplyr)
library(ggplot2)
library(fixest)
if (!file.exists("outputs/final_models.rds")) stop("Run R/02_run_models.R first")
models <- readRDS("outputs/final_models.rds")
data <- readRDS("outputs/analysis_complete.rds")
extract_linear <- function(model, period) {
  ct <- coeftable(model)
  ci <- confint(model)
  data.frame(Period = period, Observations = nobs(model),
             Coefficient = ct["PM", "Estimate"],
             Standard_Error = ct["PM", "Std. Error"],
             CI_Lower = ci["PM", 1], CI_Upper = ci["PM", 2],
             P_Value = ct["PM", "Pr(>|t|)"], row.names = NULL)
}
table2 <- bind_rows(extract_linear(models$full_linear, "Full study period"),
                    extract_linear(models$black_summer_linear, "Black Summer"))
write.csv(table2, "outputs/Table_2_Final_Main_Regression_Results.csv", row.names = FALSE)
writeLines(capture.output(etable(models$full_linear, models$full_nonlinear,
                                 models$black_summer_linear,
                                 models$black_summer_nonlinear)),
           "outputs/Regression_Comparison.txt")
monthly <- data %>% filter(Date >= as.Date("2018-01-01"),
                            Date <= as.Date("2020-06-01")) %>%
  group_by(Date) %>% summarise(Mean_PM25 = mean(PM),
                               Mean_dispensing = mean(Scripts_per_ERP_checked),
                               LGAs = n_distinct(LGA_code), .groups = "drop")
write.csv(monthly, "outputs/monthly_trends.csv", row.names = FALSE)
long <- tidyr::pivot_longer(monthly, c(Mean_PM25, Mean_dispensing),
                            names_to = "Measure", values_to = "Value")
p <- ggplot(long, aes(Date, Value)) +
  annotate("rect", xmin = as.Date("2019-09-01"),
           xmax = as.Date("2020-03-01"), ymin = -Inf, ymax = Inf,
           fill = "orange", alpha = .15) +
  geom_line(colour = "steelblue") + facet_wrap(~Measure, ncol = 1,
                                               scales = "free_y") +
  labs(x = "Month", y = NULL,
       title = "PM2.5 and psychotropic dispensing, 2018–2020") + theme_minimal()
ggsave("outputs/PM25_Dispensing_Trends.png", p, width = 8, height = 6, dpi = 300)
# The original final nonlinear figure requires a careful reconstruction of
# the fixest estimation sample and spline knots; it is intentionally NOT
# recreated here to avoid a graph that differs from the checked manuscript.
# See archive/01_Data_Exploration_original.R, Lessons 127–128.
