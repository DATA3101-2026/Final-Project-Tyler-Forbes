# Data Dictionary

## Cleaned Data

The primary dataset, `football_clean.csv`, contains 56,761 observations and 38 variables. Each observation = a play in a U SPORTS canadian football game. The `3rd_down_plays.csv` dataset contains the same variables, filtered to third-down plays.

U SPORTS refers to the original play-by-play data accessed through the UWAGGS GitHub repository. Derived variables were created during data processing.

| Variable | Description | Type | Units | Permitted Values | Missing Values | Source |
|---|---|---|---|---|---|---|
| down | Down at the beginning of the play | Numeric | None | 1, 2, 3 | Removed | U SPORTS |
| drive_start | Recorded drive-start clock value | Numeric | Clock units | 0-900 | None | U SPORTS |
| yards_for_next_down | Original distance required for a first down or touchdown | Character | Yards | Numeric text or Goal | Removed | U SPORTS |
| yardline | Team abbreviation identifying the side of the field | Character | None | Team abbreviations | None | U SPORTS |
| side_of_field | Numerical yard line at the beginning of the play | Numeric | Yards | 1-55 | Removed | U SPORTS, converted to numeric |
| description | Written description of the play and its outcome | Character | None | Text | None | U SPORTS |
| quarter | Quarter in which the play occurred | Numeric | None | 1-4 | NA, retained | U SPORTS |
| team | Team associated with the play, usually the team in possession | Character | None | 27 university teams | Removed | U SPORTS |
| drive_id | Identifier distinguishing drives within a game | Numeric | None | 2-48 | None | U SPORTS |
| kick | Whether a kick was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| kickoff | Whether the play was a kickoff | Numeric | None | 0, 1 | None | U SPORTS |
| punt | Whether the play was a punt | Numeric | None | 0, 1 | None | U SPORTS |
| pass_complete | Whether a completed pass was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| pass_incomplete | Whether an incomplete pass was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| rush | Whether the play was a rushing attempt | Numeric | None | 0, 1 | None | U SPORTS |
| sack | Whether a quarterback sack occurred | Numeric | None | 0, 1 | None | U SPORTS |
| fumble | Whether a fumble occurred | Numeric | None | 0, 1 | None | U SPORTS |
| fumble_forced | Whether a forced fumble occurred | Numeric | None | 0, 1 | None | U SPORTS |
| touchdown | Whether a touchdown was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| timeout | Whether a timeout was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| penalty | Whether a penalty was recorded | Numeric | None | 0, 1; only 0 retained | None | U SPORTS |
| intercepted | Whether an interception was recorded | Numeric | None | 0, 1; only 0 remains | None | U SPORTS |
| fumble_recovered | Whether a fumble recovery was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| rouge_point | Whether a rouge  was recorded | Numeric | None | 0, 1 | None | U SPORTS |
| date | Date on which the game occurred | Date | YYYY-MM-DD | 2023-08-18 to 2026-10-31 | None | U SPORTS |
| sport | Identifier for the sport being played | Character | None | fball | None | U SPORTS |
| link | URL of the original game's box score or stats | Character | None | URL | None | U SPORTS |
| game_id | Unique identifier distinguishing individual games | Character | None | Game identifiers | None | U SPORTS |
| season | season in which the game occurred | Character | None | 2023-24 to 2026-27 | None | U SPORTS |
| field_team | Standardized team name obtained by recoding yardline abbreviations | Character | None | Team names and unmatched source labels | None | Derived from yardline |
| play_id | Unique play identifier assigned using row_number() before filtering | Integer | None | 1-111169 before filtering | None | Derived |
| yards_to_endzone | Distance to the opposing goal line, calculated using team, field_team, side_of_field and a 110-yard field | Numeric | Yards | 1-109 | Removed | Derived |
| yards_to_gain | Distance required for a first down, with goal-to-go situations using yards_to_endzone | Numeric | Yards | 1-109 | Removed | Derived |
| play_type | Classification of plays using descriptions and event indicators | Character | None | Go for it, Punt, Field goal | Other plays removed | Derived |
| first_down | Whether the play description identifies a first down | Logical | None | TRUE, FALSE | None | Derived from description |
| converted | Whether an offensive attempt resulted in a first down or touchdown | Integer | None | 0, 1 | NA for punts, field goals and excluded fumbles | Derived from first_down, yards_gained |
| fg_success | Whether a field goal attempt was successful according to its description | Integer | None | 0, 1 | NA for non-field-goal plays | Derived from description |
| yards_gained | Yardage gained extracted from play descriptions | Numeric | Yards | Non-negative numeric values | NA when yardage cannot be extracted | Derived from description |

## Modelled Data

The following variables were created during statistical modelling and are stored separately from the primary cleaned dataset.

| Variable | Description | Type | Units | Permitted Values | Missing Values | Source |
|---|---|---|---|---|---|---|
| kick_distance | Field goal distance extracted from the description, or estimated as yards_to_endzone + 7 for predictions | Numeric | Yards | 8-63 for fitting; 8-62 for predictions | Invalid distances removed | Derived |
| attempts | Number of eligible attempts at a specified distance | Integer | Attempts | Positive integers | None expected | Derived |
| conversions | Number of successful third-down conversions at a specified distance | Integer | Conversions | 0 to attempts | None expected | Derived from converted |
| conversion_rate | Proportion of successful third-down attempts | Numeric | Proportion | 0-1 | Missing outcomes excluded | Derived |
| successful | Number of successful field goal attempts at a specified distance | Integer | Field goals | 0 to attempts | None expected | Derived from fg_success |
| success_rate | Proportion of successful field goal attempts | Numeric | Proportion | 0-1 | Missing outcomes excluded | Derived |
| probability | Estimated probability of success calculated using predict() on the relevant logistic regression model | Numeric | Probability | 0-1 | None expected | Derived |
| field_position | Distance to the opposing endzone rounded upward to the nearest 10 yards | Numeric | Yards | 10, 20, ..., 110 | None | Derived from yards_to_endzone |
| frequency | Proportion of a given play type within a field position interval | Numeric | Proportion | 0-1 | None | Derived from attempts |

## Data Quality

Some extreme values remain in the due to inconsistencies in the original play-by-play descriptions and tracking methods. 
The conversion regression is restricted to attempts requiring between 1 and 30 yards (a very generous range), with predictions generated for 1 to 20 yd range. The field goal regression model is restricted to attempts between 8 and 63 yards.
Inconsistencies in first-down reporting across seasons were addressed by extracting yardage gained from play descriptions.
