test_that("review_strategies picks the right loans", {
  # five loans, room to review one: the risky one is small, the large one holds the money
  test <- tibble(
    approved    = c(10, 1000, 20, 30, 40),
    risk        = c(0.9, 0.2, 0.1, 0.1, 0.1),
    risk_forest = c(0.1, 0.9, 0.1, 0.1, 0.1),
    failed      = c(TRUE, TRUE, FALSE, FALSE, FALSE),
    written_off = c(10, 90, 0, 0, 0)
  )
  result <- review_strategies(test, share = 0.2)
  expect_equal(result$dollar_share, c(0.1, 0.9, 0.9, 0.9))
  expect_equal(result$failure_share, rep(0.5, 4))
})

test_that("explorer cells keep every loan, including unknown states and industries", {
  loans <- tibble(
    year = c(2000, 2001, 2007, 2007), size = factor("Up to $25K", SIZE_LABELS),
    sector = c("Retail", "unknown", "Retail", "Retail"), state = c("AZ", NA, "AZ", "AZ"),
    failed = c(FALSE, FALSE, TRUE, FALSE), written_off = c(0, 0, 50, 0), paid_out = 100
  )
  explorer <- explorer_cells(loans)
  expect_equal(sum(explorer$cells$loans), 4)
  expect_equal(explorer$labels$period[explorer$cells$period + 1], c("1990-2000", "2001-2005", "2006-2008"))
  expect_equal(tail(explorer$labels$sector, 1), "Not recorded")
})
