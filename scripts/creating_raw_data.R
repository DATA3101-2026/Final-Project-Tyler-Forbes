library(tidyverse)

years <- 2023:2026

football <- map_dfr(years, function(year) {
  url <- paste0(
    "https://github.com/uwaggs/usports-data/releases/download/fball_pbp/",
    "fball_pbp_", year, "-", substr(year + 1, 3, 4), ".csv"
  )
  
  read_csv(url, show_col_types = FALSE)
})

glimpse(football)
View(football)

write_csv(football, "data/raw/football_raw.csv")
