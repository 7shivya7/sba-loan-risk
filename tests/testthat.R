# Rscript tests/testthat.R
library(testthat)
source("R/load.R")
test_dir("tests/testthat", env = globalenv(), stop_on_failure = TRUE)
