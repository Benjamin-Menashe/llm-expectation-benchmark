library(readr)
library(ggpubr)
library(tidyr)
library(dplyr)
library(splines)
library(sjPlot)
library(lme4)
library(lmerTest)
library(emmeans)

setwd("") # set working directory

df <- read_csv("") # load file

df_full <- df %>%
  select(word_ID, text_ID, word,
         sentence_n, word_n_in_text_no, word_n_in_sentence_no,
         entropy_no, top_token_p_no,
         entropy_mir, entropy_diff)

df_full <- df_full %>%
  subset(word_n_in_text_no>3) %>%
  subset(sentence_n<=3) %>%
  mutate(across(c(word_ID, text_ID,Word_Content_Or_Function, Word_POS, sentence_n),
                as.factor))
str(df_full)

df_full$entropy_diff <- df_full$entropy_mir1 - df_full$entropy_no
t.test(df_full$entropy_diff)


# by word position --------------------------------------------------------
mdl1 <- lmer(entropy_diff ~ sentence_n + (1|text_ID),
             data = df_full)
summary(mdl1)
em <- as.data.frame(emmeans(mdl1, ~ sentence_n, lmer.df = "satterthwaite"))

x <- emmeans(mdl1, ~ sentence_n, lmer.df = "satterthwaite")
test(x)
contrast(x, "pairwise", adjust="tukey")

loess_model <- loess(entropy_diff ~ word_n_in_text_no, data = df_full, span = 20/60)

new_data <- data.frame(word_n_in_text_no = seq(min(df_full$word_n_in_text_no), max(df_full$word_n_in_text_no), length.out = 100))
predictions <- predict(loess_model, newdata = new_data)
plot(df_full$word_n_in_text_no, df_full$entropy_diff, alpha = 0.1, col = "firebrick1")
lines(new_data$word_n_in_text_no, predictions, col = "black")

a <- ggplot() + 
  geom_hline(yintercept=0, color="black", linetype="dashed") + 
  geom_point(data=df_full, aes(x=sentence_n, y=entropy_diff),
             alpha=0.05, color="darkred", position = position_jitter(width=0.15)) + 
  geom_point(data=em, aes(x=sentence_n, y=emmean), color = "black", size = 3) +
  geom_errorbar(data=em, aes(x=sentence_n, ymin=lower.CL, ymax=upper.CL), 
                width = 0.1, linewidth=1, color = "black") + 
  scale_y_continuous(limits = c(-0.8, 1.2)) + 
  labs(x = "sentence number", y = "entropy difference (bits)\nmirative - neutral",
       title = "Sentence number") + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none",
    plot.margin = margin(b=27, t=10)
  ) +
  geom_segment(aes(x = 1, xend = 2, y = 1.036, yend = 1.036), color = "black", size = 0.8) +
  annotate("text", x = 1.5, y = 1.036, vjust=-0.2, label = "n.s.", size = 4) +
  geom_segment(aes(x = 1, xend = 3, y = 1.01, yend = 1.01), color = "black", size = 0.8) +
  geom_segment(aes(x = 2, xend = 3, y = 0.984, yend = 0.984), color = "black", size = 0.8) +
  annotate("text", x = 2.5, y = 1.06, label = "***", size = 5)
a
  
  
b <- ggplot(df_full, aes(x=word_n_in_text_no, y=entropy_diff)) + 
  geom_hline(yintercept=0, color="black", linetype="dashed") + 
  geom_point(alpha=0.05, color="darkred") +
  geom_smooth(method = "loess", color="black", se=FALSE, span = 20/60) + lims(y=c(-3,4)) +
  labs(x = "distance", y = "entropy difference (bits)\nmirative - neutral",
       title = "Distance from marker") + 
  scale_y_continuous(breaks = seq(-2,4,2),limits = c(-3,4)) +
  scale_x_continuous(breaks = seq(10,60,10), limits = c(3,62)) + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none",
    plot.margin = margin(b=27, t=10)
  )
b


# subset analysis ---------------------------------------------------------
POS_list <- c("adjective", "adverb", "noun", "verb",
              "article", "conjunction", "determiner", "preposition", "pronoun")

df_sub <- df_full %>% 
  subset(df_full$word_n_in_text_no >= 5 &
           df_full$word_n_in_text_no <= 35 & 
           df_full$sentence_n != 3) %>%
  subset(Word_POS %in% POS_list) %>%
  mutate(Word_POS = factor(Word_POS, levels=POS_list))

mdl2 <- lmer(entropy_diff ~ bs(word_n_in_text_no, df=6, degree=3) + entropy_no + Word_POS +
               (1|text_ID),
             data=df_sub)
summary(mdl2)


# C - POS -----------------------------------------------------------------
plot_model(mdl2, type="emm", terms = "Word_POS [all]")

mdl2b <- lmer(entropy_diff ~ bs(word_n_in_text_no, df=6, degree=3) + entropy_no + Word_Content_Or_Function +
               (1|text_ID),
             data=df_sub)
summary(mdl2b)



x <- emmeans(mdl2b, ~Word_Content_Or_Function, lmer.df = "satterthwaite")
contrast(x, "pairwise", lmer.df = "satterthwaite")

cont_or_func_dict <- c(rep("content", 4), rep("function", 5))
em_POS <- as.data.frame(emmeans(mdl2, ~Word_POS, lmer.df = "satterthwaite")) %>%
  mutate(order = match(Word_POS, POS_list)) %>%
  arrange(order) %>%
  select(-order) %>%
  mutate(Word_POS = factor(Word_POS, levels=POS_list),
         Word_Content_Or_Function = cont_or_func_dict)

c <- ggplot() + 
  geom_hline(yintercept=0, color="black", linetype="dashed") + 
  geom_point(data=df_sub, aes(x=Word_POS, y=entropy_diff),
             alpha=0.1, color="darkred", position = position_jitter(width=0.2)) +
  geom_point(data=em_POS, aes(x=Word_POS, y=emmean), color = "black", size = 3) + 
  geom_errorbar(data=em_POS, aes(x=Word_POS, ymin=lower.CL, ymax=upper.CL),
                width = 0.2, linewidth=1, color = "black") +
  labs(x=NULL, y="entropy difference (bits)\nmirative - neutral", title="Part-of-speech") +
  scale_y_continuous(limits = c(-0.8, 1.2)) + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    axis.text.x = element_text(size=12, angle=-55, hjust=0),
    axis.title.x = element_blank(),
    legend.position = "none",
    plot.margin = margin(b=0, t=10, r=15)
  ) +
  geom_segment(aes(x = 1, xend = 4, y = 1.01, yend = 1.01), color = "black", size = 0.8) +
  geom_segment(aes(x = 5, xend = 9, y = 1.01, yend = 1.01), color = "black", size = 0.8) +
  geom_segment(aes(x = 2.5, xend = 7, y = 1.036, yend = 1.036), color = "black", size = 0.8) +
  annotate("text", x = 4.5, y = 1.06, label = "***", size = 5)
c

emm <- emmeans(mdl2, 
               specs = ~ word_n_in_text_no, 
               at = list(word_n_in_text_no = seq(5,35,5)),
               lmer.df = "satterthwaite")
test(emm)
contrast(emm, "pairwise")


# D - entropy -------------------------------------------------------------

plot_model(mdl2, type="emm", terms="entropy_no [all]")
intercept = as.data.frame(emmeans(mdl2, ~entropy_no, at = list(entropy_no = 0)))$emmean
slope = as.data.frame(emtrends(mdl2, ~entropy_no, var="entropy_no", lmer.df = "satterthwaite"))$entropy_no.trend

d <- ggplot() + 
  geom_hline(yintercept=0, color="black", linetype="dashed") + 
  geom_point(data=df_sub, aes(x=entropy_no, y=entropy_diff),
             alpha=0.05, color="darkred") +
  geom_segment(aes(x=0, y=intercept, xend=10, yend=intercept + 10*slope), color="black", linewidth=0.8) +
  labs(x="entropy of neutral marker", y="entropy difference (bits)\nmirative - neutral", title="Neutral entropy") +
  scale_y_continuous(limits = c(-3, 4)) + 
  scale_x_continuous(limits = c(0,10)) + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none",
    plot.margin = margin(b=27, t=10)
    )
d


d_1 <- ggplot() + 
  geom_abline(intercept=0, slope=1, color="black", linetype="dashed") + 
  geom_point(data=df_sub, aes(x=entropy_no, y=entropy_mir1),
             alpha=0.05, color="darkred") +
  labs(x="neutral entropy (bits)", y="mirative entropy (bits)", title="Neutral entropy") +
  scale_y_continuous(limits = c(0,10)) + 
  scale_x_continuous(limits = c(0,10)) + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none"
  )
d_1

a_b_c <- ggarrange(a,b,c,d, labels=c("A","B","C","D"), ncol=4) + 
  theme(plot.background = element_rect(fill = "white", color="white"),
        plot.margin = margin(t = 10, r = 10, b = 10, l = 10))
a_b_c
ggsave("figure_2_best.png",
       width=12,
       height=4,
       units = "in")

