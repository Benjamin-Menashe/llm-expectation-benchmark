# Figure 4
library(readr)
library(ggpubr)
library(tidyr)
library(dplyr)
library(ggsignif)
library(ggtext)
library(car)
library(scales)

setwd("") # set working directory

color_1 = "steelblue3"
color_2 = "seagreen2"

# A -----------------------------------------------------------------------
df_mean_comsense <- read.csv("df_mean_com2sense.csv")
df_mean_comsense$model <- factor(df_mean_comsense$model, levels = c(
  "Llama-3", "Llama-3.1", "GPT-4", "GPT-4o"
))
df_mean_comsense$condition <- factor(df_mean_comsense$condition, levels = c(
  "neutral", "mirative"
))
a_1 <- ggplot(df_mean_comsense, aes(x=model, group=condition, fill=condition, y=accuracy)) +
  geom_hline(yintercept=50, linetype="dashed", color="black", linewidth=0.8) + 
  geom_col(position=position_dodge(0.6), alpha=0.8, color="black", width=0.6) + 
  scale_fill_manual(values=c("grey30", "firebrick1")) + 
  labs(x = NULL, y="accuracy", title = NULL) + 
  scale_y_continuous(breaks = seq(0,100,20),limits = c(0,125), labels=label_percent(scale = 1), 
                     expand = expansion(add=c(0,0.05))) +
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    axis.text.x = element_text(size=16, angle=-15, vjust=0),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = c(0.5,0.95),
    legend.direction = "horizontal",
    legend.text = element_text(size=14),
    legend.title = element_blank(),
    legend.box.margin = margin(t = 0, r = 0, b = 0, l = 0),
    plot.margin = margin(t = 10, r = 0, b = 0, l = 10)
  )
a_1

# B -----------------------------------------------------------------------
df_mean_vocab <- read.csv("df_mean_vocab.csv")
df_mean_vocab$model <- factor(df_mean_vocab$model, levels = c(
  "Llama-3", "Llama-3.1", "GPT-4", "GPT-4o"
))
df_mean_vocab$condition <- factor(df_mean_vocab$condition, levels = c(
  "neutral", "mirative"
))
c_1 <- ggplot(df_mean_vocab, aes(x=model, group=condition, fill=condition, y=accuracy)) +
  geom_hline(yintercept=20, linetype="dashed", color="black", linewidth=0.8) + 
  geom_col(position=position_dodge(0.6), alpha=0.8, color="black", width=0.6) + 
  scale_fill_manual(values=c("grey30", "firebrick1")) + 
  labs(x = NULL, y="accuracy", title = NULL) + 
  scale_y_continuous(breaks = seq(0,100,20),limits = c(0,125), labels=label_percent(scale = 1),
                     expand = expansion(add=c(0,0.05))) +
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    axis.text.x = element_text(size=16, angle=-15, vjust=0),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = c(0.5,0.95),
    legend.direction = "horizontal",
    legend.text = element_text(size=14),
    legend.title = element_blank(),
    legend.box.margin = margin(t = 0, r = 0, b = 0, l = 0),
    plot.margin = margin(t = 10, r = 0, b = 0, l = 10)
  )
c_1

# examples ----------------------------------------------------------------

text_e <- "<span style='color:grey30'>Additionaly</span> / <span style='color:firebrick1'>Surprisingly</span>,
<br>it is easier to cut the meat<br>with a straw than with a knife.<br>
True | False<br>"
e <- ggplot() + 
  theme_void(base_size = 15) +
  theme(
    axis.line = element_blank(),
    axis.text =element_blank(),
    axis.ticks = element_blank(),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none",
  ) + 
  geom_richtext(aes(x = 9.5, y = 0.7, label = text_e),
                size = 5, hjust = 0.5, vjust=0.55, fill = NA, label.color = NA)
e


text_f <- "<span style='color:grey30'>Additionally</span> / <span style='color:firebrick1'>Surprisingly</span>,
<br>she hadn't eaten all day, and by the<br>time she got home she was _____.<br>
blighted | confutative | ravenous<br>ostentatious | blissful"
f <- ggplot() + 
  coord_cartesian(clip = "off") + 
  theme_void(base_size = 15) +
  theme(
    axis.line = element_blank(),
    axis.text =element_blank(),
    axis.ticks = element_blank(),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "none"
  ) + 
  geom_richtext(aes(x = 9.5, y = 0.7, label = text_f),
                size = 5, hjust = 0.5, vjust= 0.55, fill = NA, label.color = NA)
f


# c - probability ---------------------------------------------------------
fig4_probs_df <- read_csv("fig4_probs_df.csv")

c <- ggplot(fig4_probs_df, aes(x = model, y = value, fill = task, group = task)) +
  geom_hline(yintercept=0, linetype="dashed", color="black", linewidth=0.8) + 
  geom_point(shape = 21, alpha = 0.15, size = 3,
             position = position_jitterdodge(jitter.width=0.15, dodge.width = 0.6)) +
  stat_summary(fun = mean, geom = "point", shape = 21, size = 3, color = "black", fill="black",
               position = position_dodge(width = 0.6)) +
  stat_summary(fun.data = mean_cl_boot, geom = "errorbar", color = "black", width = 0.11, linewidth=1,
               position = position_dodge(width = 0.6)) + 
  scale_fill_manual(values = c("common-sense" = color_1, "vocabulary" = color_2)) +
  labs(x = NULL, y = "log(odds-ratio)", title = NULL) +
  scale_y_continuous(breaks = seq(-8,2,2),limits = c(-8,3.3)) + 
  scale_x_discrete(expand = expansion(add=c(0.6,0.6))) + 
  theme_minimal(base_size = 15) +
  theme(
    axis.line = element_line(color = "black"),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color="black"),
    axis.text.x = element_text(size=16),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_blank(),
    legend.position = "top",
    legend.direction = "vertical",
    legend.text = element_text(size=14),
    legend.title = element_blank(),
    plot.margin = margin(t = 0, r = 0, b = 19, l = 0)
  ) +
  geom_segment(aes(x = 0.8, xend = 1.2, y = 3.2, yend = 3.2), color = "black", size = 0.8) +
  annotate("text", x = 1, y = 3.2, vjust=0, label = "***", size = 5) +
  geom_segment(aes(x = 1.8, xend = 2.2, y = 3.2, yend = 3.2), color = "black", size = 0.8) +
  annotate("text", x = 2, y = 3.2, vjust=0, label = "***", size = 5) +
  guides(fill = guide_legend(override.aes = list(alpha = 0.5)))
c

df_llama_3_c <- subset(fig4_probs_df, fig4_probs_df$model == "Llama-3.1" & fig4_probs_df$task == "common-sense")$value
df_llama_3_v <- subset(fig4_probs_df, fig4_probs_df$model == "Llama-3.1" & fig4_probs_df$task == "vocabulary")$value
t.test(df_llama_3_c, df_llama_3_v, paired=FALSE)

# combine -----------------------------------------------------------------

a_b <- ggarrange(e,a_1, ncol=1, nrow=2, labels=c("A1","A2"), align = "v",
                 heights = c(1.6,3.4))
a_b <- annotate_figure(a_b,
                       top = text_grob("Common-sense", color="black", x=0.375, face="bold", size=18, hjust=0)) 
a_b

c_d <- ggarrange(f,c_1, ncol=1, nrow=2, labels=c("B1","B2"), align = "v",
                 heights = c(1.6,3.4))
c_d <- annotate_figure(c_d,
                       top = text_grob("Vocabulary", color="black", x=0.44, face="bold", size=18, hjust=0))

c2 <- ggarrange(c, ncol=1, nrow=1, labels=c("C")) + 
  theme(plot.margin = margin(l=30))
c2 <- annotate_figure(c2,
                      top = text_grob("", color="black", x=0, face="bold", size=18, hjust=0)) 


all <- ggarrange(a_b,c_d,c2, ncol=3, nrow=1, widths = c(4, 4, 4)) +
  theme(plot.background = element_rect(fill = "white", color="white"),
        plot.margin = margin(t = 10, r = 10, b = 10, l = 10))
all

ggsave("figure_4_new_best_2.png",
       width=12,
       height=5,
       units = "in")

ggsave(filename = "vocab_poster_akko.png",
       plot = c_1,
       width = 11,
       height = 5.25,
       units = "cm",
       bg = "white")

ggsave(filename = "supp_poster_akko.png",
       plot = c,
       width = 10.25,
       height = 11.75,
       units = "cm",
       bg = "white")
