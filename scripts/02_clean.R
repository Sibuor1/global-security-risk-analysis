#source the setup and paths file
source("01_setup/setup.R")
source("02_config/paths.R")

#start logging
log_file <- file.path(log_dir, "02_analysis.log")
log_con <- file(log_file, open = 'wt')
sink(log_con, split=TRUE)
sink(log_con, type = 'message')

cat("starting to log clean file\n")
print(as.character(Sys.time()))

#load datset

gti_raw <- readRDS(file.path(data_interm, "gti_raw_interim.rds"))

continents_raw <- readRDS(file.path(data_interm, "countries_and_continents.rds"))
head(continents_raw)
head(gti_raw)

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

str(gti_clean)

view(gti_clean)
#check duplicates
gti_clean |> 
count(country,iso3c) |> 
filter(n>1)

#remove one  zimbabwe entry which is duplicated

gti_clean <- gti_clean |> 
distinct(country,iso3c,.keep_all=TRUE)

view(gti_clean)
#convert to panel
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

view(gti_panel)

panel_joined <- gti_panel |> 
left_join(continents_clean,
by = c("iso3c"="iso3166_1_alpha_3"))  |> 
select(-country_final)



#save the cleaned dataset

saveRDS(gti_clean, file.path(data_cleaned, "gti_clean.rds"))
saveRDS(gti_panel, file.path(data_cleaned, "gti_panel.rds"))
saveRDS(panel_joined, file.path(data_cleaned, "panel_joined.rds"))
write_csv(gti_clean,file.path(data_cleaned, "gti_clean.csv"))
write_csv(gti_panel, file.path(data_cleaned, "gti_panel.csv"))
write_csv(panel_joined, file.path(data_cleaned,"panel_joined.csv"))
#close log
sink(type = 'message')
sink()
close(log_con)
