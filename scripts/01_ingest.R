#connect to the setup.R script and paths.R
source("01_setup/setup.R")
source("02_config/paths.R")

# start logging

log_file <- file.path(log_dir, "01_ingest.log")
log_con <- file(log_file, open = 'wt')

sink(log_con, split = TRUE)
sink(log_con, type = 'message')

cat("Starting 01_ingest.R\n")
cat("Timestamp:", as.character(Sys.time()), "\n\n")
#get the raw data path
raw_data_path <- file.path(data_raw, "GTI_PublicReleaseData_2025.xlsx")
countries_and_continets_path <- file.path(data_raw,"countries_and_continents.csv")
#load data

gti_raw <- read_excel(
    path = raw_data_path,
    sheet = 2,
    skip = 6
)

gti_data_2022 <- read_excel(
    path = raw_data_path,
    sheet = 5,
    skip = 6
)
countries_and_continets_raw <- read_csv(
    file = countries_and_continets_path
)


#Basic dataset information for the logs

cat("Basic dataset info:\n")
cat("rows:",nrow(gti_raw),"columns:",ncol(gti_raw),"\n")

cat(
  "gti_raw -> rows:", nrow(gti_raw),
  "| columns:", ncol(gti_raw), "\n"
)

cat(
  "gti_data_2022 -> rows:", nrow(gti_data_2022),
  "| columns:", ncol(gti_data_2022), "\n"
)

cat(
  "countries_and_continents_raw -> rows:", nrow(countries_and_continents_raw),
  "| columns:", ncol(countries_and_continents_raw), "\n\n"
)

cat("\n Dataset structure:\n")
glimpse(gti_raw)

#save interim datasets
saveRDS(gti_data_2022, file.path(data_interm, "gti_data_2022.rds"))
saveRDS(countries_and_continets_raw, file.path(data_interm, "countries_and_continents.rds"))
saveRDS(gti_raw,file.path(data_interm,"gti_raw_interim.rds"))


#close logging
sink(type = 'message')
sink()

close(log_con)










