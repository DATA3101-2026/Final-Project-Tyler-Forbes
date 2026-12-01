library(tidyverse)

football_clean <- read_csv("data/clean/football_clean.csv")
third_down <- read_csv("data/clean/3rd_down_plays.csv")


# go for it attempts
conversion_attempts <- third_down %>%
  filter(
    play_type == "Go for it",
    !is.na(converted),
    between(yards_to_gain, 1, 30)
  )

# third-down conversion rates for each yard distance
conversion_rates <- conversion_attempts %>%
  group_by(yards_to_gain) %>%
  summarise(
    attempts = n(),
    conversions = sum(converted),
    conversion_rate = mean(converted),
    .groups = "drop"
  )

# model conversion probability based on yards to gain
conversion_model <- glm(
  converted ~ yards_to_gain,
  data = conversion_attempts,
  family = binomial
)

# Predict conversion probabilities for 1-20 yards
conversion_predictions <- tibble(
  yards_to_gain = 1:20
) %>%
  mutate(
    probability = predict(
      conversion_model,
      newdata = .,
      type = "response"
    )
  )

View(conversion_predictions)

# Extract the actual distance of each field goal attempt, which is about an extra 7 yards, indicated in most pbp descriptions
fg_attempts <- football_clean %>%
  filter(play_type == "Field goal") %>% #str_extract extracts string from the description to find info that wasn't in other columns
  mutate(
    kick_distance = as.numeric(
      str_extract(
        description,
        regex("(?<=field goal attempt from )\\d+",
              ignore_case = TRUE)
      )
    )
  ) %>%
  filter(
    !is.na(fg_success),
    between(kick_distance, 8, 63)
  )

# field goal success rates
fg_rates <- fg_attempts %>%
  group_by(kick_distance) %>%
  summarise(
    attempts = n(),
    successful = sum(fg_success),
    success_rate = mean(fg_success),
    .groups = "drop"
  )

# Model the success probability based on kicking distance
fg_model <- glm(
  fg_success ~ kick_distance,
  data = fg_attempts,
  family = binomial
)

# Predict field goal success from different field positions, applying the model to a table
fg_predictions <- tibble(
  yards_to_endzone = 1:55,
  kick_distance = yards_to_endzone + 7
) %>%
  mutate(
    probability = predict(
      fg_model,
      newdata = .,
      type = "response"
    )
  )

View(fg_predictions)


decision_frequency <- third_down %>% #frequency of each third down decision
  filter(
    play_type != "Field goal" | yards_to_endzone <= 63
  ) %>%
  mutate(
    field_position = ceiling(yards_to_endzone / 10) * 10 #rounding to ten yard intervals
  ) %>%
  group_by(field_position, play_type) %>%
  summarise(
    attempts = n(),
    .groups = "drop"
  ) %>%
  group_by(field_position) %>%
  mutate(
    frequency = attempts / sum(attempts)
  ) %>%
  ungroup()

View(decision_frequency)

# Saving fitted regression models
saveRDS(conversion_model, "models/conversion_model.rds")
saveRDS(fg_model, "models/fg_model.rds")

# Export conversion and field goal data
write_csv(conversion_rates, "data/modelled/conversion_rates.csv")
write_csv(fg_rates, "data/modelled/fg_rates.csv")
write_csv(conversion_predictions, "data/modelled/conversion_predictions.csv")
write_csv(fg_predictions, "data/modelled/fg_predictions.csv")
write_csv(decision_frequency, "data/modelled/decision_frequency.csv")




