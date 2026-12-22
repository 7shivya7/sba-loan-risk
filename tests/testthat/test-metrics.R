test_that("failure_summary counts loans, failures and dollars", {
  loans <- tibble(size = c("a", "a", "b"), failed = c(TRUE, FALSE, TRUE), written_off = c(10, 0, 30), paid_out = 100)
  result <- add_shares(failure_summary(loans, size))
  expect_equal(result$rate, c(0.5, 1))
  expect_equal(result$dollar_share, c(0.25, 0.75))
})

test_that("term_band separates standard lengths from the gaps between them", {
  bands <- term_band(c(36, 37, 59, 60, 83, 84, 119, 120))
  expect_equal(as.character(bands), c("36", "37-59", "37-59", "60", "61-83", "84", "85-119", "120"))
  expect_equal(levels(bands), c("36", "37-59", "60", "61-83", "84", "85-119", "120"))
})

test_that("auc matches cases worked out by hand", {
  failed <- c(FALSE, FALSE, TRUE, TRUE)
  expect_equal(auc(1:4, failed), 1)
  expect_equal(auc(4:1, failed), 0)
  expect_equal(auc(rep(1, 4), failed), 0.5)
  expect_equal(auc(c(1, 3, 2, 4), failed), 0.75)
})

test_that("the tile map has every state and DC once", {
  tiles <- tile_positions()
  expect_setequal(tiles$state, c(state.abb, "DC"))
  expect_equal(nrow(distinct(tiles, row, col)), 51)
})
