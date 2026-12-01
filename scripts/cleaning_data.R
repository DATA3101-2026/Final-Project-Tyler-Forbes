library(tidyverse)

football <- read_csv("data/raw/football_raw.csv")

team_codes <- c(
  ACA = "Acadia",
  BIS = "Bishop's",
  MTA = "Mount Allison",
  SMU = "Saint Mary's",
  STFX = "StFX",
  SFX = "StFX",
  CAR = "Carleton",
  CARL = "Carleton",
  GUE = "Guelph",
  WLU = "Laurier",
  LAU = "Laurier",
  MAC = "McMaster",
  OTT = "Ottawa",
  QUE = "Queen's",
  QUEENS = "Queen's",
  TOR = "Toronto",
  TORONT = "Toronto",
  WAT = "Waterloo",
  UW = "Waterloo",
  WES = "Western",
  UWO = "Western",
  WSR = "Windsor",
  YRK = "York",
  YORK = "York",
  YU = "York",
  CON = "Concordia",
  CONC = "Concordia",
  LAV = "Laval",
  MCG = "McGill",
  MTL = "Montreal",
  SHE = "Sherbrooke",
  ALB = "Alberta",
  CGY = "Calgary",
  MAN = "Manitoba",
  REG = "Regina",
  SSK = "Saskatchewan",
  SASK = "Saskatchewan",
  SASKATCH = "Saskatchewan",
  UBC = "UBC"
)

football <- football %>% # Fixing inconsistent team abbreviations in data
  mutate(
    field_team = recode(
      str_to_upper(yardline),
      !!!team_codes,
      .default = str_to_title(yardline)
    )
  )

# Convert field position from text to a number
football <- football %>%
  mutate(
    side_of_field = suppressWarnings(as.numeric(side_of_field))
  )

football <- football %>%
  # Assign each play an identifier based on its row
  mutate(play_id = row_number()) %>%
  group_by(game_id) %>%
  
  mutate(
    # calculate the distance to the opponent's end zone
    yards_to_endzone = case_when(
      # midfield is 55 yards from either end zone, 110 yard field
      side_of_field == 55 ~ 55,
      field_team == team ~ 110 - side_of_field,
      field_team %in% team ~ side_of_field,
      
      # for unknown field positions
      TRUE ~ NA_real_
    ),
    
    #distance needed for a first down - "goal" is listed when less than 10 yards away, but not helpful in data analysis
    yards_to_gain = case_when(
      yards_for_next_down == "Goal" ~ yards_to_endzone,
      
      # converting the recorded distance to a number
      TRUE ~ suppressWarnings(as.numeric(yards_for_next_down))
    )
  ) %>%
  ungroup()

football <- football %>% #We are splitting decisions that teams made on a down and we will filter to 3rd down later
  mutate(
    play_type = case_when(
      str_detect(description, regex("field goal attempt",
                                    ignore_case = TRUE)) ~ "Field goal",
      punt == 1 ~ "Punt",
      rush == 1 | pass_complete == 1 | intercepted == 1 |
        pass_incomplete == 1 | sack == 1 ~ "Go for it", #indicates that they tried a play not involving kicking
      TRUE ~ "Other"
    )
  )

football_clean <- football %>%
  filter(
    # Only include actual offensive downs - pbp is also used for things like injuries and times or kickoffs
    down %in% c(1, 2, 3),
    
    # Removing plays without an identifiable offensive team
    !is.na(team),
    team != "OT",
    # penalties
    penalty == 0,
    !str_detect(description, regex("NO PLAY", ignore_case = TRUE)),
    
    # Ensure field position and distance are valid
    between(side_of_field, 1, 55),
    between(yards_to_endzone, 1, 109),
    between(yards_to_gain, 1, 110),
    yards_to_gain <= yards_to_endzone,
    !(yards_for_next_down == "Goal" & field_team == team), #removes incorrectly labelled plays where a team has goal to go but is listed in their own territory
    
    # Exclude kneels and other misc plays
    !str_detect(description, regex("^team rush|kneel", ignore_case = TRUE)),
    
    # Only retain relevant play types - field goal, punt, go for it
    play_type != "Other"
  )

#Identify success with variables that have a 1, 0, or na, 1 being success
football_clean <- football_clean %>%
  mutate(
    # find in play description whether there was a first down or not
    first_down = str_detect(
      description,
      regex("1ST DOWN|FIRST DOWN", ignore_case = TRUE)
    ),
    
    yards_gained = as.numeric(
      str_match(
        description,
        regex("\\bfor\\s+(\\d+)\\s+yards?\\b",
              ignore_case = TRUE)
      )[, 2]
    ),
    
    # identifying successful "go for it" attempts
    converted = case_when(
      play_type != "Go for it" ~ NA_integer_,
      intercepted == 1 ~ 0L,
      fumble == 1 ~ NA_integer_,
      touchdown == 1 | first_down ~ 1L,
      (rush == 1 | pass_complete == 1) &
        yards_gained >= yards_to_gain ~ 1L,
      TRUE ~ 0L
    ),
    
    # successful field goal attempts
    fg_success = case_when(
      play_type != "Field goal" ~ NA_integer_,
      str_detect(description, regex("field goal attempt from \\d+ GOOD\\b",
                                    ignore_case = TRUE)) ~ 1L,
      TRUE ~ 0L
    )
  )

#Isolating 3rd down finally!

third_down <- football_clean %>%
  filter(down == 3)

# Examine the distribution of decisions
third_down %>%
  count(play_type)

View(third_down)

write_csv(football_clean, "data/clean/football_clean.csv")
write_csv(third_down, "data/clean/3rd_down_plays.csv")

