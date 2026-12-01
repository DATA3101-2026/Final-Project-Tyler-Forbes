# Third-Down Decision-Making in U SPORTS Football

This project uses U SPORTS canadian football data from 2023-2026 to examine third down decision-making. Logistic regression is used to estimate conversion and field goal success probabilities based on distance.
The project originally intended to use CFL data but transitioned to U SPORTS due to difficulties accessing the original data source.

## Reproduction

Requires R, tidyverse and ggplot2. Run the following scripts from the repository root in order:

1) `scripts/creating_raw_data.R`
2) `scripts/cleaning_data.R`
3) `scripts/modelling.R`
4) `scripts/visualization.R`

Variable descriptions are provided in `DATA_DICTIONARY.md`.

## Visualizations

![Conversion Probability](images/thirddownconversion.png)

![Field Goal Probability](images/fgsuccesses.png)

![Third-Down Decisions](figures/decision_frequency.png)

The graphs compare observed success rates with predicted probabilities made using a regression model. Team strength and game circumstances are not mostly not considered, only kneels & misc were removed.
The third graph shows historical third-down decision-making across 10-yard field position intervals.

## Ethics

Publicly available data is used for academic purposes rather than evaluating individual athletes. Original sources should be credited, and redistribution permissions should be verified before reuse.

## Sources

- [UWAGGS](https://github.com/uwaggs/usports-data/releases/tag/fball_pbp) - Football play-by-play datasets combined across four seasons.
- [U SPORTS](https://en.usports.ca/) - Original source of game statistics.