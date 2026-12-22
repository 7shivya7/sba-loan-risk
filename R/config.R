# Every choice I made about the data lives here, so there is one place to change it.

DATA_FILE    <- "data/sba_loans.csv.gz"
RESULTS_FILE <- "output/results.rds"

STUDY_YEARS <- c(1990, 2010)   # earlier years look incomplete, later loans had no time to finish
TRAIN_YEARS <- c(2000, 2005)
TEST_YEARS  <- c(2006, 2008)

SIZE_BREAKS <- c(0, 25e3, 50e3, 100e3, 350e3, 1e6, Inf)
SIZE_LABELS <- c("Up to $25K", "$25K-$50K", "$50K-$100K", "$100K-$350K", "$350K-$1M", "Over $1M")
LARGE_LOAN  <- 350e3

STANDARD_TERMS <- c(36, 60, 84, 120)   # months

# First two digits of the NAICS industry code
SECTORS <- c(
  "11" = "Farming and forestry", "21" = "Mining, oil and gas", "22" = "Utilities",
  "23" = "Construction", "31" = "Manufacturing", "32" = "Manufacturing", "33" = "Manufacturing",
  "42" = "Wholesale", "44" = "Retail", "45" = "Retail", "48" = "Transport and storage",
  "49" = "Transport and storage", "51" = "Information", "52" = "Finance and insurance",
  "53" = "Real estate", "54" = "Professional services", "55" = "Company management",
  "56" = "Admin and support", "61" = "Education", "62" = "Health care",
  "71" = "Arts and recreation", "72" = "Hotels and restaurants", "81" = "Other services",
  "92" = "Public administration"
)
