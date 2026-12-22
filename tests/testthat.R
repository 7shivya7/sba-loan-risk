# Rscript tests/testthat.R
suppressPackageStartupMessages({
  library(testthat)
  library(tidyverse)
})
for (file in c("config", "clean", "metrics", "model", "charts", "pipeline")) {
  source(file.path("R", paste0(file, ".R")))
}
test_dir("tests/testthat", env = globalenv(), stop_on_failure = TRUE)
