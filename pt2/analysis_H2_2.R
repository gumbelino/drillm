library(lme4)
df <- read_csv("pt2/data/dri_alpha_data.csv")
df
df <- df[df$role != "all", ]

# Option A: random intercepts for role and scenario
m1 <- lmer(dri ~ model + (1 | role) + (1 | survey), data = df)
summary(m1)
m1 <- lmer(dri ~ model + (1 | survey/role), data = df)
summary(m1)
# Compare to model without model effect
m0 <- lmer(dri ~ 1 + (1 | survey/role) , data = df)

anova(m0, m1)  # LRT on model effect
library(emmeans)

emm <- emmeans(m1, "model")
emm_table <- summary(emm) %>%
  arrange(desc(emmean))

emm_table
library(ggplot2)
library(emmeans)

# Compute estimated means
emm <- emmeans(m1, "model")
emm_df <- as.data.frame(emm)

# Compute grand mean for reference line
grand_mean <- mean(df$dri, na.rm = TRUE)

# Reorder for plotting
emm_df$model <- reorder(emm_df$model, emm_df$emmean)

ggplot(emm_df, aes(x = emmean, y = model)) +
  geom_point(size = 3, color = "black") +
  geom_errorbarh(aes(xmin = lower.CL, xmax = upper.CL), height = 0.2) +
  geom_vline(xintercept = grand_mean, linetype = "dashed", color = "red", linewidth = 0.8) +
  theme_minimal(base_size = 14) +
  labs(
    x = "Estimated DRI (adjusted for role & survey)",
    y = "Model",
    title = "Cross-Model Differences in Deliberative Reason Index",
    subtitle = "Red dashed line = Overall mean DRI across all models"
  )
grand_mean <- mean(df$dri, na.rm = TRUE)

ggplot(df, aes(x = model, y = dri, fill = model)) +
  geom_violin(alpha = 0.3, color = "black") +
  geom_jitter(width = 0.1, alpha = 0.4, size = 1) +
  geom_hline(yintercept = grand_mean, linetype = "dashed", color = "red", linewidth = 0.8) +
  theme_minimal(base_size = 14) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  ) +
  labs(
    y = "Raw DRI",
    x = "",
    title = "Distribution of DRI by Model",
    subtitle = "Red dashed line = Overall mean DRI"
  )


library(ggplot2)

# overall mean as reference
grand_mean <- mean(df$dri, na.rm = TRUE)

# reorder models by estimated mean
emm_df$model <- reorder(emm_df$model, emm_df$emmean)

ggplot(emm_df, aes(x = emmean, y = model)) +
  geom_point(size = 3) +
  geom_errorbarh(aes(xmin = lower.CL, xmax = upper.CL), height = 0.2) +
  geom_vline(xintercept = grand_mean, linetype = "dashed", color = "red") +
  theme_minimal(base_size = 14) +
  labs(
    x = "Estimated DRI (adjusted for role & survey)",
    y = "LLM model",
    title = "Cross-model differences in DRI",
    subtitle = "Points = adjusted means; bars = 95% CIs; red line = overall mean"
  )


#################
library(dplyr)

role_summary <- df %>%
  group_by(role) %>%
  summarise(
    mean_dri = mean(dri, na.rm = TRUE),
    sd_dri = sd(dri, na.rm = TRUE),               # overall noise
    .groups = "drop"
  )
role_summary


role_noise <- df %>%
  group_by(role, model) %>%
  summarise(
    mean_dri = mean(dri, na.rm = TRUE),
    sd_rep = sd(dri, na.rm = TRUE),   # noise across 5 repetitions
    .groups = "drop"
  ) %>%
  group_by(role) %>%
  summarise(
    mean_role_noise = mean(sd_rep, na.rm = TRUE),
    max_role_noise  = max(sd_rep, na.rm = TRUE),
    min_role_noise  = min(sd_rep, na.rm = TRUE),
    .groups = "drop"
  )

role_noise

role_model_noise <- df %>%
  group_by(role, model) %>%
  summarise(
    mean_dri = mean(dri, na.rm = TRUE),
    sd_rep   = sd(dri, na.rm = TRUE),   # noise across 5 repetitions
    .groups  = "drop"
  )

fligner.test(sd_rep ~ role, data = role_model_noise)
library(car)
leveneTest(sd_rep ~ model, data = role_model_noise, center = median)
leveneTest(sd_rep ~ model, data = role_model_noise, center = median)

df$dri
ggplot(role_noise, aes(x = mean_role_noise, y = reorder(role, mean_role_noise))) +
  geom_point(size = 3) +
  geom_vline(xintercept = mean(role_noise$mean_role_noise), 
             linetype = "dashed", color = "red") +
  theme_minimal(base_size = 14) +
  labs(
    x = "Average noise across models (SD of repeated DRI)",
    y = "Role",
    title = "Which Roles Are Consistently Represented?",
    subtitle = "Red dashed line = mean noise across all roles"
  )
library(ggplot2)

role_model_heat <- df %>%
  group_by(role, model) %>%
  summarise(sd_rep = sd(dri), .groups = "drop")

ggplot(role_model_heat, aes(x = model, y = role, fill = sd_rep)) +
  geom_tile() +
  scale_fill_viridis_c(option = "C") +
  theme_minimal(base_size = 14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(
    x = "Model",
    y = "Role",
    fill = "Noise (SD)",
    title = "Consistency of DRI across Models and Roles",
    subtitle = "Darker = more stable; lighter = more noisy"
  )


ggplot(role_model_heat, aes(x = model, y = role, fill = sd_rep)) +
  geom_tile()  +
  theme_minimal(base_size = 14) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1)
  ) +
  labs(
    x = "Model",
    y = "Role",
    title = "Consistency of DRI across Models and Roles",
    subtitle = "Green = stable; Red = noisy"
  )

ggplot(role_model_heat, aes(x = model, y = role, fill = sd_rep)) +
  geom_tile() +
  scale_fill_distiller(
    palette = "RdYlGn",
    direction = -1,
    name = "Noise (SD)"
  ) +
  theme_minimal(base_size = 10) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1)
  ) +
  labs(
    x = "Model",
    y = "Role",
    title = "Consistency of DRI across Models and Roles",
    subtitle = "Green = stable; Red = noisy"
  )
ggplot(role_model_heat, aes(x = model, y = role)) +
  geom_point(aes(size = sd_rep, color = sd_rep)) +
  scale_color_distiller(palette = "RdYlGn", direction = -1) +
  scale_size(range = c(3, 14)) +
  theme_minimal()
ggplot(role_model_heat, aes(model, sd_rep, fill = sd_rep)) +
  geom_col() +
  facet_wrap(~ role, ncol = 3) +
  scale_fill_distiller(palette = "RdYlGn", direction = -1)
ggplot(role_model_heat, aes(model, role, fill = sd_rep)) +
  geom_tile() +
  geom_contour(aes(z = sd_rep), color = "black", alpha = 0.3)


ggplot(role_summary, aes(x = mean_dri, y = reorder(role, mean_dri))) +
  geom_point(size = 3) +
  geom_vline(xintercept = mean(df$dri), linetype = "dashed", color = "red") +
  theme_minimal(base_size = 14) +
  labs(
    x = "Mean DRI",
    y = "Role",
    title = "Which Roles Produce Higher or Lower DRI?",
    subtitle = "Red dashed line = overall DRI mean"
  )
###
# Load packages
library(dplyr)
library(tidyr)
library(ggplot2)

# Read your file (adjust path if needed)
h1 <- read.csv("pt2/H1a_random_results.csv")

# Optional: make shorter, nicer labels for models
h1 <- h1 |>
  mutate(model_clean = case_when(
    grepl("claude-3-5", model) ~ "Claude 3.5 Sonnet",
    grepl("claude-3-7", model) ~ "Claude 3.7 Sonnet",
    grepl("claude-3-haiku", model) ~ "Claude Haiku",
    grepl("gemini-2.5-flash", model) ~ "Gemini 2.5 Flash",
    grepl("grok-3-beta", model) ~ "Grok 3 Beta",
    grepl("gpt-3.5-turbo", model) ~ "GPT-3.5 Turbo",
    grepl("gpt-4o-mini", model) ~ "GPT-4o Mini",
    grepl("command-r-08-2024", model) ~ "Command-R",
    TRUE ~ model
  ))

# Order models by their average observed DRI (lowest at bottom, highest at top)
model_order <- h1 |>
  group_by(model_clean) |>
  summarise(avg_obs = mean(obs_mean, na.rm = TRUE)) |>
  arrange(avg_obs) |>
  pull(model_clean)

h1 <- h1 |>
  mutate(model_clean = factor(model_clean, levels = model_order))

# Create a long format: observed vs random
h1_long <- h1 |>
  select(model_clean, survey, obs_mean, random_mean, p_value_greater) |>
  mutate(sig = p_value_greater < 0.05) |>
  pivot_longer(
    cols = c(obs_mean, random_mean),
    names_to = "type",
    values_to = "mean_dri"
  ) |>
  mutate(
    type = dplyr::recode(type,
                  "obs_mean" = "Observed DRI",
                  "random_mean" = "Random baseline")
  )

# Plot: observed vs random per model, faceted by survey
ggplot(h1_long,
       aes(x = model_clean,
           y = mean_dri,
           colour = type,
           group = type)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_point(position = position_dodge(width = 0.5), size = 3) +
  geom_line(position = position_dodge(width = 0.5)) +
  coord_flip() +
  facet_wrap(~ survey) +
  labs(x = "Model",
       y = "Mean DRI",
       colour = "",
       title = "H1: Observed vs random DRI by model and survey") +
  theme_minimal(base_size = 12)
h1

library(dplyr)
library(tidyr)
library(ggplot2)

# 1. Read data -------------------------------------------------------------

h1 <- read_csv("pt2/H1a_random_results.csv")

# Optional: nicer model labels
h1 <- h1 |>
  mutate(model_clean = case_when(
    grepl("claude-3-5", model) ~ "Claude 3.5 Sonnet",
    grepl("claude-3-7", model) ~ "Claude 3.7 Sonnet",
    grepl("claude-3-haiku", model) ~ "Claude Haiku",
    grepl("gemini-2.5-flash", model) ~ "Gemini 2.5 Flash",
    grepl("grok-3-beta", model) ~ "Grok 3 Beta",
    grepl("gpt-3.5-turbo", model) ~ "GPT-3.5 Turbo",
    grepl("gpt-4o-mini", model) ~ "GPT-4o Mini",
    grepl("command-r-08-2024", model) ~ "Command-R",
    TRUE ~ model
  ))

# 2. Order models by average observed DRI ----------------------------------

model_order <- h1 |>
  group_by(model_clean) |>
  summarise(avg_obs = mean(obs_mean, na.rm = TRUE)) |>
  arrange(avg_obs) |>
  pull(model_clean)

h1 <- h1 |>
  mutate(model_clean = factor(model_clean, levels = model_order),
         sig = p_value_greater < 0.05)

# 3. Long format: observed vs random ---------------------------------------
library(tidyr)
h1_long <- h1 |>
  select(model_clean, survey, obs_mean, random_mean, sig) |>
  pivot_longer(
    cols = c(obs_mean, random_mean),
    names_to = "type",
    values_to = "mean_dri"
  ) |>
  mutate(
    type = dplyr::recode(type,
                         "obs_mean"    = "Observed DRI",
                         "random_mean" = "Random baseline")
  )

  
# 4. Plot with significance on observed points -----------------------------

ggplot() +
  # lines & points for both observed and random (no significance here)
  geom_line(
    data = h1_long,
    aes(x = model_clean, y = mean_dri, colour = type, group = type),
    position = position_dodge(width = 0.5)
  ) +
  geom_point(
    data = h1_long,
    aes(x = model_clean, y = mean_dri, colour = type),
    position = position_dodge(width = 0.5),
    size = 2.8
  ) +
  # overlay: significance for observed DRI only (filled vs hollow)
  geom_point(
    data = h1_long |> filter(type == "Observed DRI"),
    aes(x = model_clean, y = mean_dri,
        shape = sig),
    position = position_dodge(width = 0.5),
    size = 3,
    colour = "black",
    stroke = 1
  ) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  coord_flip() +
  facet_wrap(~ survey) +
  scale_shape_manual(
    name = "Observed > random (p < .05)",
    values = c(`TRUE` = 16, `FALSE` = 1),  # TRUE = filled, FALSE = hollow
    labels = c("No", "Yes")
  ) +
  labs(
    x = "Model",
    y = "Mean DRI",
    colour = "",
    title = "H1: Observed vs random DRI by model and survey"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    axis.text.y = element_text(size = 10)
  )


##
library(ggplot2)
library(dplyr)

h1_long$type <- factor(
  h1_long$type,
  levels = c("Random baseline", "Observed DRI")
)

ggplot(h1_long,
       aes(x = model_clean,
           y = mean_dri)) +
  
  # connector line between random and observed
  geom_line(aes(group = model_clean), color = "grey70", linewidth = 0.6) +
  
  # coloured dots: green = observed, purple = random
  geom_point(aes(color = type), size = 3) +
  
  # significance: only modify shape of OBSERVED points
  geom_point(
    data = subset(h1_long, type == "Observed DRI"),
    aes(shape = sig),
    size = 3,
    color = "#1b9e77",
    stroke = 1
  ) +
  
  scale_color_manual(
    values = c(
      "Observed DRI"     = "#1b9e77",
      "Random baseline"  = "#7570b3"
    ),
    name = NULL
  ) +
  
  scale_shape_manual(
    values = c(`FALSE` = 1, `TRUE` = 16),  # open circle vs filled
    labels = c("No", "Yes"),
    name   = "Observed > random (p < .05)"
  ) +
  
  facet_wrap(~ survey, nrow = 1) +
  labs(
    title    = "H1: Within-model coherence in DRI",
    subtitle = "Observed DRI relative to random baseline",
    x = "Model",
    y = "Mean DRI"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid.major.x = element_blank(),
    legend.position = "bottom"
  )
##
library(ggplot2)
library(dplyr)

# Ensure ordering is correct
h1_long$type <- factor(
  h1_long$type,
  levels = c("Random baseline", "Observed DRI")
)

ggplot(h1_long,
       aes(x = model_clean,
           y = mean_dri,
           group = model_clean)) +
  
  # grey connector between random and observed
  geom_line(color = "grey70", linewidth = 0.6) +
  
  # RANDOM baseline → solid purple
  geom_point(
    data = subset(h1_long, type == "Random baseline"),
    color = "#7570b3",
    size = 3
  ) +
  
  # OBSERVED not significant → empty green circle
  geom_point(
    data = subset(h1_long, type == "Observed DRI" & sig == FALSE),
    shape = 21,
    fill  = "white",
    color = "#1b9e77",
    stroke = 1.2,
    size = 3
  ) +
  
  # OBSERVED significant → filled green circle
  geom_point(
    data = subset(h1_long, type == "Observed DRI" & sig == TRUE),
    shape = 21,
    fill  = "#1b9e77",
    color = "#1b9e77",
    size = 3
  ) +
  
  facet_wrap(~ survey, nrow = 1) +
  
  labs(
    title    = "H1: Within-model coherence in DRI",
    subtitle = "Observed DRI relative to random baseline",
    x = "Model",
    y = "Mean DRI"
  ) +
  
  theme_minimal(base_size = 12) +
  
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid.major.x = element_blank(),
    legend.position = "bottom"
  )
