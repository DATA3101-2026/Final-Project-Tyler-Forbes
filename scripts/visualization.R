library(tidyverse)
library(ggplot2)

# importing modelled data
conversion_rates <- read_csv("data/modelled/conversion_rates.csv")
conversion_predictions <- read_csv("data/modelled/conversion_predictions.csv")
fg_rates <- read_csv("data/modelled/fg_rates.csv")
fg_predictions <- read_csv("data/modelled/fg_predictions.csv")


# third-down conversion probability
conversion_plot <- ggplot(
  conversion_rates %>% filter(between(yards_to_gain, 1, 20)) #re-filtering
) +
  geom_point(
    aes(
      x = yards_to_gain,
      y = conversion_rate,
      size = attempts
    ),
    alpha = 0.6
  ) +
  geom_line(
    data = conversion_predictions,
    aes(
      x = yards_to_gain,
      y = probability
    ),
    colour = "steelblue",
    linewidth = 1
  ) +
  scale_y_continuous(
    labels = scales::percent,
    limits = c(0, 1)
  ) +
  labs(
    title = "Third-Down Conversion Probability",
    subtitle = "U SPORTS Football, 2023-2026",
    x = "Yards to Gain",
    y = "Conversion Probability",
    size = "Attempts",
    caption = "Source: UWAGGS U SPORTS play-by-play data"
  ) +
  theme_minimal()

conversion_plot

ggsave("images/thirddownconversion.png",
       width = 10, height = 6, dpi = 300)


# Field goal success probability!!! same as last time
fg_plot <- ggplot(fg_rates) +
  geom_point(
    aes(
      x = kick_distance,
      y = success_rate,
      size = attempts
    ),
    alpha = 0.6
  ) +
  geom_line( #fitting the regression line to the data
    data = fg_predictions,
    aes(
      x = kick_distance,
      y = probability
    ),
    colour = "steelblue",
    linewidth = 1
  ) +
  scale_y_continuous(
    labels = scales::percent,
    limits = c(0, 1)
  ) +
  labs(
    title = "Field Goal Success Probability",
    subtitle = "U SPORTS Football, 2023-2026",
    x = "Field Goal Distance (Yards)",
    y = "Success Probability",
    size = "Attempts",
    caption = "Source: UWAGGS U SPORTS play-by-play data"
  ) +
  theme_minimal()

fg_plot

ggsave("images/fgsuccesses.png",
       width = 10, height = 6, dpi = 300)


# Third-down decision frequency by field position
frequency_plot <- ggplot(decision_frequency) +
  geom_col(
    aes(
      x = field_position,
      y = attempts,
      fill = play_type
    ),
    width = 9
  ) +
  scale_fill_manual(
    values = c(
      "Go for it" = "orange",
      "Field goal" = "steelblue",
      "Punt" = "forestgreen"
    )
  ) +
  scale_x_reverse( #reversing to make it look like we're moving downfield with the graph
    breaks = seq(10, 110, 10)
  ) +
  labs(
    title = "Third-Down Decisions by Field Position",
    subtitle = "U SPORTS Football, 2023-2026",
    x = "Yards to Endzone (10-yard intervals)",
    y = "Number of Third-Down Decisions",
    fill = "Decision",
    caption = "Source: UWAGGS U SPORTS play-by-play data"
  ) +
  theme_minimal()

frequency_plot

ggsave("images/decision_frequency.png",
       width = 10, height = 6, dpi = 300)
