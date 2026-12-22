# Loads the packages and functions. run.R and the tests both start here.
suppressPackageStartupMessages(library(tidyverse))

for (file in c("config", "clean", "metrics", "model", "charts", "pipeline")) {
  source(file.path("R", paste0(file, ".R")))
}
