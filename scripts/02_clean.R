#source the setup and paths file
source("01_setup/setup.R")
source("02_config/paths.R")

#start logging
log_file <- file.path(log_dir, "02_clean.log")
log_con <- file(log_file, open = 'wt')
sink(log_con, split=TRUE)
sink(log_con, type = 'message')

cat("starting to log clean file\n")
print(as.character(Sys.time()))

#load datset

gti_raw <- readRDS(file.path(data_interm, "gti_raw_interim.rds"))

gti_data_2022_raw<-readRDS(file.path(data_interm, "gti_data_2022.rds"))

continents_raw <- readRDS(file.path(data_interm, "countries_and_continents.rds"))

cat("Datasets loaded successfully.\n\n")


#cleaning  dataset
gti_data_2022_clean <- gti_data_2022_raw |> 
clean_names() 



continents_clean <-continents_raw |> 
mutate(
    name=na_if(name,""), 
    official_name_en =na_if(official_name_en,""), 
    country_final= coalesce(official_name_en,name)
) |>
clean_names() |> 
select(country_final,iso3166_1_alpha_3,continent)




gti_clean <- gti_raw |> 
clean_names() |> 
rename_with(
    ~str_remove(.x,"^x(?=\\d)")
)


#check duplicates
cat("\nChecking duplicates in wide GTI data...\n")
gti_clean |> 
count(country,iso3c) |> 
filter(n>1)

#remove one  zimbabwe entry which is duplicated

gti_clean <- gti_clean |> 
distinct(country,iso3c,.keep_all=TRUE)
cat("\nDuplicate removal complete.\n")

#convert to panel format
gti_panel <- gti_clean |> 
pivot_longer(
    cols = c(-country,-iso3c),
    names_to =c("year", "type"),
    names_pattern = "(\\d{4})_(score|rank)",
    values_to = "value"
    
) |> 
pivot_wider(
    names_from = 'type', 
    values_from = 'value'
)  |> 
mutate(
    year=as.integer(year)
)

cat("\nCreated gti_panel successfully.\n")
cat("Rows:", nrow(gti_panel), "| Columns:", ncol(gti_panel), "\n\n")

#joining panel data with continet refernce data
panel_joined <- gti_panel |> 
left_join(continents_clean,
by = c("iso3c"="iso3166_1_alpha_3"))  |> 
select(-country_final)

#joining panel data plus 2022 incidents and ijuries report
panel_injuries_and_fatalities_2022 <- gti_data_2022_clean |>
  group_by(country, iso3c) |>
  summarise(
    total_incidents = n(),
    total_fatalities = sum(fatalities, na.rm = TRUE),
    total_injuries = sum(injuries, na.rm = TRUE),
    fatalities_per_incident = total_fatalities / total_incidents,
    injuries_per_incident = total_injuries / total_incidents,
    combined_harm_per_incident = (total_fatalities + total_injuries) / total_incidents,
    .groups = "drop"
  )

view(panel_injuries_and_fatalities_2022)

#data intergrity checks
#How many unique countries are in the cleaned panel dataset?
unique_countries <- panel_joined |> 
distinct(country) |> 
count()
cat("Unique countries in panel_joined:", unique_countries, "\n")

#What years are covered in the dataset, and does every country appear in every year?
years_covered <- panel_joined |>
 distinct(year) |>
arrange(year)

cat("\nYears covered:\n")
print(years_covered)
#panel balance check
panel_balance_check <- panel_joined |> 
group_by(iso3c) |> 
summarise(
    n_years=n_distinct(year)
)

total_years <- panel_joined |> 
  pull(year) |> 
  n_distinct()


panel_balance_check |>
  filter(n_years < total_years)
#“Are there any missing values in score or rank? Which years or countries have the most missingness?”
mising_summary <- panel_joined |> 
summarise(
    rank_na=sum(is.na(rank)),
    score_na=sum(sum(is.na(score)))
)
cat("\nMissing value summary:\n")
print(missing_summary)


#“Does each country-year appear exactly once in the cleaned panel?”
duplicate_country_year <- panel_joined |> 
count(country,year)  |> 
filter(n>1)

cat("\nDuplicate country-year rows:\n")
print(duplicate_country_year)
#save the cleaned dataset

saveRDS(gti_clean, file.path(data_cleaned, "gti_clean.rds"))
saveRDS(gti_panel, file.path(data_cleaned, "gti_panel.rds"))
saveRDS(panel_joined, file.path(data_cleaned, "panel_joined.rds"))
saveRDS(gti_data_2022_clean, file.path(data_cleaned, "gti_data_2022_clean.rds"))

write_csv(gti_clean,file.path(data_cleaned, "gti_clean.csv"))
write_csv(gti_panel, file.path(data_cleaned, "gti_panel.csv"))
write_csv(panel_joined, file.path(data_cleaned,"panel_joined.csv"))
write_csv(gti_data_2022_clean, file.path(data_cleaned, "gti_data_2022_clean.csv"))

#close log
sink(type = 'message')
sink()
close(log_con)


