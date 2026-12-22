# Runs the whole project: clean -> analyze -> check -> dashboard.
# From the project folder:  Rscript run.R

needed  <- c("tidyverse", "scales", "ranger", "plotly", "rmarkdown", "knitr", "jsonlite", "base64enc")
missing <- setdiff(needed, rownames(installed.packages()))
if (length(missing)) stop("Install these packages first: ", toString(missing))
if (!rmarkdown::pandoc_available()) {
  stop("Install pandoc first (it comes with RStudio): https://pandoc.org/installing.html")
}

source("R/load.R")
if (!l10n_info()[["UTF-8"]]) invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))

message("Cleaning loans")
raw     <- read_loans()
cleaned <- clean_loans(raw)

message("Analyzing and fitting models")
results <- analyze_loans(cleaned)
check_results(results, raw)

dir.create("output", showWarnings = FALSE)
saveRDS(results, RESULTS_FILE)
write_csv(key_results(results), "output/key_results.csv")

message("Building the dashboard")
rmarkdown::render("dashboard.Rmd", output_file = "dashboard.html", output_dir = "output",
                  knit_root_dir = getwd(), quiet = TRUE)
message("Done: output/dashboard.html")
