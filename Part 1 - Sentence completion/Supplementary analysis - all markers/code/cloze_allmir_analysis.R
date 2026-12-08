library(readr)
library(ggplot2)
library(ggpubr)
library(ggdist)
library(dplyr)
library(tidyr)
library(car)

setwd("") # set working directory

## p
df <- read.csv("") # open probability file


summary_df <- data.frame(
  condition = colnames(df),
  mean = colMeans(df, na.rm = TRUE),
  se = apply(df, 2, sd, na.rm = TRUE) / sqrt(nrow(df))
)

ref <- df[[1]]  # reference column

ttest_df <- lapply(seq_along(df), function(i) {
  test <- t.test(logit(ref), logit(df[[i]]), paired = TRUE)
  
  data.frame(
    condition = colnames(df)[i],
    mean_diff = mean(df[[i]] - ref, na.rm = TRUE),
    conf_low = test$conf.int[1],
    conf_high = test$conf.int[2],
    p_value = test$p.value
  )
}) |> bind_rows()

plot_df <- summary_df %>%
  left_join(ttest_df, by = "condition") %>%
  mutate(
    condition = factor(condition, levels = condition),
    sig = case_when(
      p_value < 0.001 ~ "***",
      p_value < 0.01  ~ "**",
      p_value < 0.05  ~ "*",
      TRUE            ~ ""
    )
  )
plot_df <- plot_df %>%
  mutate(
    group = ifelse(condition == colnames(df)[1], "Neutral", "Mirative")
  )

a <- ggplot(plot_df, aes(x = condition, y = mean, color = group)) +
  geom_errorbar(
    aes(ymin = mean-se, ymax = mean+se),
    width = 0
  ) +
  geom_point(size = 2) +
  scale_color_manual(
    values = c("Neutral" = "grey30", "Mirative" = "firebrick1")
  ) +
  ylim(c(0,0.25)) + 
  labs(y = "probability", x = NULL) +
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.text.x = element_text(size=12, angle=-55, hjust=0),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.title = element_blank(),
    legend.position = c(0.9, 0.8),
    plot.margin = margin(r=25)
  )
a

ggsave("figure_p.png",
       width=12,
       height=5,
       units = "in")


# entropy
df <- read.csv("") # open entropy file

summary_df <- data.frame(
  condition = colnames(df),
  mean = colMeans(df, na.rm = TRUE),
  se = apply(df, 2, sd, na.rm = TRUE) / sqrt(nrow(df))
)

ref <- df[[1]]  # reference column

ttest_df <- lapply(seq_along(df), function(i) {
  test <- t.test(ref, df[[i]], paired = TRUE)
  
  data.frame(
    condition = colnames(df)[i],
    mean_diff = mean(df[[i]] - ref, na.rm = TRUE),
    conf_low = test$conf.int[1],
    conf_high = test$conf.int[2],
    p_value = test$p.value
  )
}) |> bind_rows()

plot_df <- summary_df %>%
  left_join(ttest_df, by = "condition") %>%
  mutate(
    condition = factor(condition, levels = condition),
    sig = case_when(
      p_value < 0.001 ~ "***",
      p_value < 0.01  ~ "**",
      p_value < 0.05  ~ "*",
      TRUE            ~ ""
    )
  )
plot_df <- plot_df %>%
  mutate(
    group = ifelse(condition == colnames(df)[1], "Neutral", "Mirative")
  )

b <- ggplot(plot_df, aes(x = condition, y = mean, color = group)) +
  geom_errorbar(
    aes(ymin = mean-se, ymax = mean+se),
    width = 0
  ) +
  geom_point(size = 2) +
  scale_color_manual(
    values = c("Neutral" = "grey30", "Mirative" = "firebrick1")
  ) +
  ylim(c(6.5,9)) + 
  labs(y = "entropy", x = NULL) +
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.text.x = element_text(size=12, angle=-55, hjust=0),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.title = element_blank(),
    legend.position = c(0.9, 0.8),
    plot.margin = margin(r=25)
  )
b

ggsave("figure_ent.png",
       width=12,
       height=5,
       units = "in")

c <- ggarrange(a, b, ncol=1, nrow=2) + theme(plot.background = element_rect(color = "white", fill = "white"))
c

ggsave("figure.png",
       width=12,
       height=10,
       units = "in")


