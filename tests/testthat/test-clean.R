raw_loan <- function(...) {
  defaults <- tibble(
    LoanNr_ChkDgt = "1", State = "AZ", NAICS = "621210", ApprovalFY = "2004", Term = "84",
    NoEmp = "3", NewExist = "1", FranchiseCode = "1", RevLineCr = "N", LowDoc = "N",
    DisbursementGross = "$50,000.00", MIS_Status = "P I F", ChgOffPrinGr = "$0.00",
    GrAppv = "$50,000.00", SBA_Appv = "$25,000.00"
  )
  mutate(defaults, ...)
}

test_that("a normal loan is read correctly", {
  loan <- clean_loans(raw_loan())$loans
  expect_equal(loan$approved, 50000)
  expect_equal(loan$guarantee, 0.5)
  expect_equal(loan$sector, "Health care")
  expect_equal(as.character(loan$size), "$25K-$50K")
  expect_false(loan$failed)
  expect_false(loan$franchise)
})

test_that("charged-off loans count as failed", {
  loan <- clean_loans(raw_loan(MIS_Status = "CHGOFF", ChgOffPrinGr = "$1,234.00"))$loans
  expect_true(loan$failed)
  expect_equal(loan$written_off, 1234)
})

test_that("unusable loans are removed and counted", {
  raw <- bind_rows(raw_loan(), raw_loan(MIS_Status = NA_character_), raw_loan(ApprovalFY = "1976A"),
                   raw_loan(ApprovalFY = "2012"))
  cleaned <- clean_loans(raw)
  expect_equal(nrow(cleaned$loans), 1)
  expect_setequal(cleaned$excluded$reason,
                  c("No final outcome recorded", "Approved before 1990", "Approved after 2010"))
})

test_that("stray codes become unknown instead of a guess", {
  loan <- clean_loans(raw_loan(RevLineCr = "T", LowDoc = NA_character_, NAICS = "0", NewExist = "0"))$loans
  expect_equal(c(loan$credit_line, loan$low_doc, loan$sector, loan$business), rep("unknown", 4))
})
