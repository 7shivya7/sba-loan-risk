# Loads the packages and functions. run.R, the dashboard and the tests all start here.
suppressPackageStartupMessages({
  library(tidyverse)
  library(plotly)
})

for (file in c("config", "format", "clean", "metrics", "model", "charts", "evidence", "pipeline")) {
  source(file.path("R", paste0(file, ".R")))
}
