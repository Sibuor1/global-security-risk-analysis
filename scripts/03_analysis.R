#source setup and paths
source("01_setup/setup.R")
source("02_config/paths.R")

#start logging
log_file <- file.path(log_dir, "03_analysis.log")
log_con <- file(log_file, open = 'wt')

sink(log_con, split = TRUE)
sink(log_con, type = 'message')

cat("starting to log analysis script", as.character(Sys.time()),"\n")
#load data
gti_clean <- readRDS(file.path(data_cleaned, "gti_clean.rds"))
gti_panel <- readRDS(file.path(data_cleaned, "gti_panel.rds"))
panel_joined <- readRDS(file.path(data_cleaned, "panel_joined.rds"))
gti_data_2022_clean <- readRDS(file.path(data_cleaned, "gti_data_2022_clean.rds"))
panel_injuries_and_fatalities_2022 <- readRDS(file.path(data_cleaned, "panel_injuries_and_fatalities_2022.rds"))

#Top 10 worst ranked countries in 2022


top_10_percent_2022 <- gti_panel |> 
filter(year==2022) |> 
slice_min(order_by=rank,prop=0.10) |> 
arrange(rank) |> 
select(country,iso3c,year,score,rank)

cat("Top 10% worst-ranked countries in 2022:\n")
print(top_10_percent_2022)
cat("\n")
#largest rank changes,2021 to 2022

rank_change_2021_2022 <- gti_panel  |> 
filter(year %in% c(2021,2022)) |> 
select(-score) |> 
pivot_wider(
    names_from =year , 
    values_from = rank
) |> 
mutate(
    change= `2022`-`2021`,
    abs_change=abs(change)
) |> 
slice_max(order_by = abs_change,n=20)

print(rank_change_2021_2022)

#Largest rank changes,2012 to 2022
rank_change_2012_2022 <- gti_panel |> 
filter(year %in% c(2012,2022)) |> 
select(-score) |> 
pivot_wider(
    names_from=year,
    values_from=rank
) |> 
mutate(
    change=`2022`-`2012`,
    abs_change=abs(change)
) |> 
slice_max(order_by=abs_change, n=20)
cat("20 countries with largest rank changes, 2012 to 2022:\n")
print(rank_change_2012_2022)
cat("\n")

#Worst continent by mean 2022 rank


continent_mean_rank_2022 <-panel_joined |> 
group_by(continent) |> 
filter(
year==2022
) |> 
summarise(
    mean_rank=mean(rank,na.rm=TRUE),
    .groups='drop'
) |> 
slice_min(order_by = mean_rank,n=10)

worst_continent_2022 <- continent_mean_rank_2022 |>
  slice_head(n = 1)
cat("\nWorst continent by mean 2022 rank:\n")
print(worst_continent_2022)
cat("\n")
cat("Mean 2022 rank by continent:\n")
print(continent_mean_rank_2022)
cat("\nWorst continent by mean 2022 rank:\n")
print(worst_continent_2022)
cat("\n")

#What countries are in the continent that had the worst mean score, and what were their terrorism ranks in 2022?
worst_continent_name <- worst_continent_2022$continent[[1]]

countries_in_worst_continent_2022 <- panel_joined |> 
filter(year==2022,continent==worst_continent_name) |> 
select(country,iso3c,continent,score,rank) |> 
arrange(rank)

cat("Countries in the worst continent in 2022 and their ranks:\n")
print(countries_in_worst_continent_2022)
cat("\n")


#Using the 2022 tab, in which 10 countries were there the most fatalities and injuries per terrorist incident?


fatalities_and_injuries_per_incident <-gti_data_2022_clean |> 
mutate(
    fatalities_per_incident= fatalities/incidents,
    injuries_per_incident= injuries/ incidents
) |> 
select(country,fatalities,injuries,incidents,fatalities_per_incident,injuries_per_incident)

most_fatalities_per_incident <- fatalities_and_injuries_per_incident |> 
slice_max(order_by=fatalities_per_incident, n=10)

cat("Countries with the most fatalities per incident:\n")
print(most_fatalities_per_incident)

most_injuries_per_incident <- fatalities_and_injuries_per_incident |> 
slice_max(order_by=injuries_per_incident, n=10) |> 
select(-fatalities_per_incident)
cat("Countries with the most injuries per incident:\n")
print(most_injuries_per_incident)


#In 2022, how many people were killed in the five largest terrorist attacks, and in what countries did those attacks take place?

top_five_attacks_2022 <-gti_data_2022_clean |> 
slice_max(order_by=fatalities,n=10) |> 
select(
    country,fatalities
)
cat("Five largest terrorist attacks in 2022:\n")
print(top_five_attacks_2022)
#For each country, what is the average year-to-year change in rank?

avg_year_to_year_rank_change <- gti_panel |>
  arrange(country, year) |>
  group_by(country, iso3c) |>
  mutate(
    yearly_rank_change = rank - lag(rank)
  ) |>
  summarise(
    avg_yearly_rank_change = mean(yearly_rank_change, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(desc(abs(avg_yearly_rank_change)))
  print(avg_year_to_year_rank_change)
cat("\n")


#save outputs
write_csv(top_10_percent_2022, file.path(tabs_dir, "top_10_percent_2022.csv"))
write_csv(rank_change_2021_2022, file.path(tabs_dir, "rank_change_2021_2022.csv"))
write_csv(rank_change_2012_2022, file.path(tabs_dir, "rank_change_2012_2022.csv"))
write_csv(continent_mean_rank_2022, file.path(tabs_dir, "continent_mean_rank_2022.csv"))
write_csv(countries_in_worst_continent_2022, file.path(tabs_dir, "countries_in_worst_continent_2022.csv"))
write_csv(top_five_attacks_2022, file.path(tabs_dir, "top_five_attacks_2022.csv"))
write_csv(avg_year_to_year_rank_change, file.path(tabs_dir, "avg_year_to_year_rank_change.csv"))

cat("Analysis tables saved successfully.\n")
cat("Finished 03_analysis.R successfully.\n")
cat("Average year-to-year rank change by country:\n")


#close log 
sink(type = 'message')
sink()
close(log_con)

