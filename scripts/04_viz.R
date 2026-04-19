source("01_setup/setup.R")
source("02_config/paths.R")

log_file <- file.path(log_dir, "04_viz.log")
log_con <- file(log_file, open = "wt")

sink(log_con, split = TRUE)
sink(log_con, type = "message")

cat("Starting 04_viz.R\n")
cat("Timestamp:", as.character(Sys.time()), "\n\n")


# Load cleaned data and analysis outputs


gti_panel <- readRDS(file.path(data_cleaned, "gti_panel.rds"))
panel_joined <- readRDS(file.path(data_cleaned, "panel_joined.rds"))

rank_change_2021_2022 <- read_csv(
  file.path(tabs_dir, "rank_change_2021_2022.csv"),
  show_col_types = FALSE
)

cat("Datasets loaded successfully.\n\n")


# 1. Global average terrorism score over time


global_mean_score <- gti_panel |>
group_by(year) |>
summarise(
    mean_score = mean(score, na.rm = TRUE),
    .groups = "drop"
  )

plot_global_mean_score <- ggplot(
  global_mean_score,
  aes(x = year, y = mean_score)
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    title = "Global Average Terrorism Score Over Time",
    x = "Year",
    y = "Mean score"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "global_mean_score_over_time.png"),
  plot = plot_global_mean_score,
  width = 8,
  height = 5,
  dpi = 300
)

cat("Saved: global_mean_score_over_time.png\n")


# 2. Mean terrorism score by continent over time


continent_mean_score <- panel_joined |>
filter(!is.na(continent)) |>
  group_by(continent, year) |>
  summarise(
    mean_score = mean(score, na.rm = TRUE),
    .groups = "drop"
  )

plot_continent_mean_score <- ggplot(
  continent_mean_score,
  aes(x = year, y = mean_score, color = continent)
) +
  geom_line(linewidth = 1) +
 geom_point(size = 1.5) +
  labs(
    title = "Mean Terrorism Score by Continent Over Time",
    x = "Year",
    y = "Mean score",
    color = "Continent"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "continent_mean_score_over_time.png"),
  plot = plot_continent_mean_score,
  width = 9,
  height = 5.5,
  dpi = 300
)

cat("Saved: continent_mean_score_over_time.png\n")


# 3. Distribution of terrorism scores in 2022


scores_2022 <- gti_panel |>
 filter(year == 2022)

plot_score_distribution_2022 <- ggplot(
  scores_2022,
  aes(x = score)
) +
  geom_histogram(bins = 30, fill = "steelblue", color = "white") +
  labs(
    title = "Distribution of Terrorism Scores in 2022",
    x = "Score",
    y = "Number of countries"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "score_distribution_2022.png"),
  plot = plot_score_distribution_2022,
  width = 8,
  height = 5,
  dpi = 300
)

cat("Saved: score_distribution_2022.png\n")


# 4. Top 10 countries by terrorism score in 2022


top_10_score_2022 <- gti_panel |>
 filter(year == 2022) |>
  arrange(desc(score)) |>
 slice_head(n = 10) |>
  mutate(
    country = forcats::fct_reorder(country, score)
  )

plot_top_10_score_2022 <- ggplot(
  top_10_score_2022,
  aes(x = country, y = score)
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Top 10 Countries by Terrorism Score in 2022",
    x = "Country",
    y = "Score"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "top_10_countries_score_2022.png"),
  plot = plot_top_10_score_2022,
  width = 8,
  height = 5.5,
  dpi = 300
)

cat("Saved: top_10_countries_score_2022.png\n")


# 5. Largest rank changes from 2021 to 2022


top_rank_changes_2021_2022 <- rank_change_2021_2022 |>
  slice_head(n = 20) |>
  mutate(
    country = forcats::fct_reorder(country, abs_change)
  )

plot_rank_changes_2021_2022 <- ggplot(
  top_rank_changes_2021_2022,
aes(x = country, y = abs_change)
) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Largest Absolute Rank Changes, 2021 to 2022",
    x = "Country",
    y = "Absolute rank change"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "largest_rank_changes_2021_2022.png"),
  plot = plot_rank_changes_2021_2022,
  width = 8,
  height = 6,
  dpi = 300
)

cat("Saved: largest_rank_changes_2021_2022.png\n")


# 6. Boxplot of 2022 terrorism scores by continent


scores_2022_by_continent <- panel_joined |>
filter(year == 2022, !is.na(continent))

plot_scores_2022_by_continent <- ggplot(
  scores_2022_by_continent,
  aes(x = continent, y = score)
) +
  geom_boxplot() +
  labs(
    title = "Distribution of 2022 Terrorism Scores by Continent",
    x = "Continent",
    y = "Score"
  ) +
  theme_minimal()

ggsave(
  filename = file.path(fig_dir, "scores_2022_by_continent_boxplot.png"),
  plot = plot_scores_2022_by_continent,
  width = 8,
  height = 5,
  dpi = 300
)

cat("Saved: scores_2022_by_continent_boxplot.png\n")


cat("\nAll core visualizations saved successfully.\n")
cat("Finished 04_viz.R successfully.\n")

# Close logging
sink(type = "message")
sink()
close(log_con)

