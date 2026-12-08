library(readr)
library(car)

df <- read_csv("FILENAME") # change per model


# run tests ---------------------------------------------------------------
t_test_entropy <- t.test(df$entropy_mir, df$entropy_neut, paired = TRUE)

summary_table_entropy <- data.frame(
  Mean_Difference = round(t_test_entropy$estimate,3),
  Standard_Error = round(t_test_entropy$stderr,2),
  t_Statistic = round(t_test_entropy$statistic,2),
  Degrees_of_Freedom = t_test_entropy$parameter,
  p_Value = round(t_test_entropy$p.value,3)
)

t_test_p <- t.test(logit(df$top_token_p_neut_mir), logit(df$top_token_p_neut), paired = TRUE)

summary_table_p <- data.frame(
  Mean_Difference = round(t_test_p$estimate,3),
  Standard_Error = round(t_test_p$stderr,2),
  t_Statistic = round(t_test_p$statistic,2),
  Degrees_of_Freedom = t_test_p$parameter,
  p_Value = round(t_test_p$p.value,3)
)

summary_table_entropy
summary_table_p
