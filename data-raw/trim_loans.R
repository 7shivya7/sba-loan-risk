# Only needed to rebuild data/sba_loans.csv.gz from the original download.
# Save SBAnational.csv from Kaggle (link in the README) in data-raw/, then run:
#   Rscript data-raw/trim_loans.R
# Every row is kept. Business names, cities and zip codes are left out because I don't use them.
library(readr)

columns <- c("LoanNr_ChkDgt", "State", "NAICS", "ApprovalFY", "Term", "NoEmp", "NewExist",
             "FranchiseCode", "RevLineCr", "LowDoc", "DisbursementGross", "MIS_Status",
             "ChgOffPrinGr", "GrAppv", "SBA_Appv")

loans <- read_csv("data-raw/SBAnational.csv", col_types = cols(.default = "c"))
write_csv(loans[columns], "data/sba_loans.csv.gz", na = "")
