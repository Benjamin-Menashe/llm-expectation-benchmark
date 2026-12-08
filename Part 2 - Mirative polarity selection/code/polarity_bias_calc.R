df <- read_csv("human_polarity_all.csv")
df$subj_ID <- as.factor(df$subj_ID)
df$idx <- as.factor(df$idx)
df$response <- as.factor(df$response)
df$correct_response <- as.factor(df$correct_response)
df$list <- as.factor(df$list)
df$order <- as.factor(df$order)
summary(df)
str(df)

df$correct_response_bool <- if_else(df$correct_response %in% c("mir"), 0.5, -0.5)
df$response_bool <- if_else(df$response %in% c("mir"), 0.5, -0.5)
df$response <- factor(df$response, levels = c("anti", "mir"))
df$order_bool <- if_else(df$order %in% c("reverse"), 0.5, -0.5)

mdl <- glmer(response ~ 1 + order_bool + (1|idx) + (1|subj_ID),
             data=df, family="binomial")
summary(mdl)
mir_bias <- emmeans(mdl, ~ 1)
test(mir_bias)
mir_bias <- as.data.frame(mir_bias)
mir_bias

order_bias <- emtrends(mdl, ~ 1, var="order_bool")
test(order_bias)
order_bias <- as.data.frame(order_bias)
order_bias

# llama -------------------------------------------------------------------

df <- read_csv("LLAMA-3.1/df_polar_LLAMA-3.1-8B-Instruct_all.csv")

df$correct_response_bool <- if_else(df$correct_response %in% c("mir"), 0.5, -0.5)
df$order <- df$condition
df$response_bool <- if_else(df$response %in% c("mir"), 0.5, -0.5)
df$response <- factor(df$response, levels = c("anti", "mir"))
df$order_bool <- if_else(df$order %in% c("reverse"), 0.5, -0.5)

mdl <- glmer(response ~ 1 + order_bool + (1|idx),
           data=df, family="binomial")
summary(mdl)
mir_bias <- emmeans(mdl, ~ 1)
test(mir_bias)
mir_bias <- as.data.frame(mir_bias)
mir_bias

order_bias <- emtrends(mdl, ~ 1, var="order_bool")
test(order_bias)
order_bias <- as.data.frame(order_bias)
order_bias


# GPT3/4 --------------------------------------------------------------------

df <- read_csv("GPT-4o/df_polar_gpt-4o_all.csv")

df$correct_response_bool <- if_else(df$correct_response %in% c("mir"), 0.5, -0.5)
df$order <- df$condition
df$response_bool <- if_else(df$response %in% c("mir"), 0.5, -0.5)
df$response <- factor(df$response, levels = c("anti", "mir"))
df$order_bool <- if_else(df$order %in% c("reverse"), 0.5, -0.5)

mdl <- glmer(response ~ 1 + order_bool + (1|idx),
           data=df, family="binomial")
summary(mdl)
mir_bias <- emmeans(mdl, ~ 1)
test(mir_bias)
mir_bias

order_bias <- emtrends(mdl, ~ 1, var = "order_bool")
test(order_bias)
order_bias


# only 22
subj_list <- c("A01", "A03", "A13", "A14", "A15", "A16", "A17", "A18", "A19", "A20", "A23",
               "B02", "B03", "B07", "B13", "B14", "B16", "B19", "B20", "B21", "B22", "B23")

df <- subset(df, df$subj_ID %in% subj_list)

mdl <- glmer(response ~ 1 + order_bool + (1|idx) + (1|subj_ID),
             data=df, family="binomial")
summary(mdl)
mir_bias <- emmeans(mdl, ~ 1)
test(mir_bias)
mir_bias <- as.data.frame(mir_bias)
mir_bias

order_bias <- emtrends(mdl, ~ 1, var="order_bool")
test(order_bias)
order_bias <- as.data.frame(order_bias)
order_bias