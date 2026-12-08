library(readr)
library(dplyr)
library(lmerTest)
library(ggpubr)
library(irrCAC)
library(ggpattern)
library(scales)
library(emmeans)
library(tidyr)

setwd("") # set working directory


# LLAMA3 ------------------------------------------------------------------

df <- read_csv("") # read LLAMA file
  
df$idx <- as.factor(df$idx)
df$response <- as.factor(df$response)
df$correct_response <- as.factor(df$correct_response)

df_wide <- df %>% 
  pivot_wider(id_cols = "idx", names_from = "condition", values_from = "is_response_correct") %>%
  mutate(xor = if_else(regular==1 & reverse==1, 1, 0))
mutual <- mean(df_wide$xor)

no_responses <- sum(is.na(df$response)) / length(df$response)

df <- df[!is.na(df$response), ]

acc <- mean(df$is_response_correct)

summary_df <- df %>% group_by(condition) %>%
  summarise(
    overall_accuracy = mean(is_response_correct, na.rm = TRUE),
    accuracy_for_mir = mean(is_response_correct[correct_response == "mir"], na.rm = TRUE),
    accuracy_for_anti = mean(is_response_correct[correct_response == "anti"], na.rm = TRUE),
    percent_mir = mean(response == "mir"),
    percent_anti = mean(response == "anti")
  )
  
acc
mutual
no_responses
summary_df


# GPT ---------------------------------------------------------------------
df <- read_csv("") # read GPT file

df$idx <- as.factor(df$idx)
df$response <- as.factor(df$response)
df$correct_response <- as.factor(df$correct_response)

df_wide <- df %>% 
  pivot_wider(id_cols = "idx", names_from = "condition", values_from = "is_response_correct") %>%
  mutate(xor = if_else(regular==1 & reverse==1, 1, 0))
mutual <- mean(df_wide$xor)

no_responses <- sum(is.na(df$response)) / length(df$response)

df <- df[!is.na(df$response), ]

acc <- mean(df$is_response_correct)

summary_df <- df %>% group_by(condition) %>%
  summarise(
    overall_accuracy = mean(is_response_correct, na.rm = TRUE),
    accuracy_for_mir = mean(is_response_correct[correct_response == "mir"], na.rm = TRUE),
    accuracy_for_anti = mean(is_response_correct[correct_response == "anti"], na.rm = TRUE),
    percent_mir = mean(response == "mir"),
    percent_anti = mean(response == "anti")
  )

acc
mutual
no_responses
summary_df

# human -------------------------------------------------------------------

df <- read_csv("human_polarity.csv") # read human data
df$subj_ID <- as.factor(df$subj_ID)
df$idx <- as.factor(df$idx)
df$response <- as.factor(df$response)
df$correct_response <- as.factor(df$correct_response)
df$list <- as.factor(df$list)
df$order <- as.factor(df$order)
summary(df)
str(df)

# agreement ---------------------------------------------------------------
df_matrix <- df %>%
  select(c(idx, subj_ID, response)) %>%
  pivot_wider(id_cols = idx, names_from = subj_ID, values_from = response)

fleiss_kappa <- fleiss.kappa.raw(df_matrix, weights = "unweighted", categ.labels = c("mir","anti"))
fleiss_kappa$est
# fleiss.bf(fleiss_kappa$est$coeff.val, fleiss_kappa$est$coeff.se)

agree <- gwet.ac1.raw(df_matrix, weights = "unweighted", categ = c("mir", "anti"))$est
agree
altman.bf(agree$coeff.val, agree$coeff.se)


# Per human ---------------------------------------------------------------

summary_df <- df %>%
  group_by(subj_ID, order) %>%
  summarise(
    overall_accuracy = mean(is_response_correct, na.rm = TRUE),
    accuracy_for_mir = mean(is_response_correct[correct_response == "mir"], na.rm = TRUE),
    accuracy_for_anti = mean(is_response_correct[correct_response == "anti"], na.rm = TRUE),
    percent_mir = mean(response == "mir"),
    percent_anti = mean(response == "anti")
  )

calc_mean_se <- function(x) {
  mean_val <- mean(x, na.rm = TRUE)
  se <- sd(x, na.rm = TRUE) / sqrt(length(x))
  tibble(
    mean = mean_val,
    se = se
  )
}

calc_mean_se(summary_df$overall_accuracy)

calc_mean_se(summary_df[summary_df$order=="regular",]$overall_accuracy)
calc_mean_se(summary_df[summary_df$order=="regular",]$accuracy_for_mir)
calc_mean_se(summary_df[summary_df$order=="regular",]$accuracy_for_anti)
calc_mean_se(summary_df[summary_df$order=="regular",]$percent_mir)
calc_mean_se(summary_df[summary_df$order=="regular",]$percent_anti)
t.test(summary_df[summary_df$order=="regular",]$percent_mir, mu = 0.5)

calc_mean_se(summary_df[summary_df$order=="reverse",]$overall_accuracy)
calc_mean_se(summary_df[summary_df$order=="reverse",]$accuracy_for_mir)
calc_mean_se(summary_df[summary_df$order=="reverse",]$accuracy_for_anti)
calc_mean_se(summary_df[summary_df$order=="reverse",]$percent_mir)
calc_mean_se(summary_df[summary_df$order=="reverse",]$percent_anti)
t.test(summary_df[summary_df$order=="reverse",]$percent_mir, mu = 0.5)


# shuffle 

df <- read_csv("", show_col_types = FALSE) # read shuffle GPT file
mean(df$is_response_correct)

df <- read_csv("") # read shuffle LLAMA file

df$idx <- as.factor(df$idx)
df$response <- as.factor(df$response)
df$correct_response <- as.factor(df$correct_response)

df_wide <- df %>% 
  pivot_wider(id_cols = "idx", names_from = "condition", values_from = "is_response_correct") %>%
  mutate(xor = if_else(regular==1 & reverse==1, 1, 0))
mutual <- mean(df_wide$xor)

no_responses <- sum(is.na(df$response)) / length(df$response)

df <- df[!is.na(df$response), ]

acc <- mean(df$is_response_correct)

summary_df <- df %>%
  summarise(
    overall_accuracy = mean(is_response_correct, na.rm = TRUE),
    accuracy_for_mir = mean(is_response_correct[correct_response == "mir"], na.rm = TRUE),
    accuracy_for_anti = mean(is_response_correct[correct_response == "anti"], na.rm = TRUE),
    percent_mir = mean(response == "mir"),
    percent_anti = mean(response == "anti")
  )

acc
mutual
no_responses
summary_df
