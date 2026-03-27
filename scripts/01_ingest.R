#connect to the setup.R script and paths.R
source("01_setup/setup.R")
source("02_config/paths.R")

#start logging
log_file <- file.path(log_dir, "01_ingest.log")
log_con <- file(log_file, open = 'wt')

sink(log_con, split = TRUE)
sink(log_con, type = 'message')
#get the raw data path
raw_data_path <- file.path(data_raw, "GTI_PublicReleaseData_2025.xlsx")

#load data

gti_raw <- read_excel(
    path = raw_data_path,
    sheet = 2,
    skip = 6
)

cat("Basic dataset info:\n")
cat("rows:",nrow(gti_raw),"columns:",ncol(gti_raw),"\n")

cat("column names:\n")
print(names(gti_raw))

cat("\n Dataset structure:\n")
glimpse(gti_raw)

saveRDS(gti_raw,file.path(data_interm,"gti_raw_interim"))

sink(type = 'message')
sink()
close(log_con)

