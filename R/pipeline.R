#' Build every table the dashboard needs from the cleaned loans.
analyze_loans <- function(cleaned) {
  loans  <- cleaned$loans
  models <- fit_models(loans)

  list(
    excluded     = cleaned$excluded,
    overall      = failure_summary(loans),
    by_year      = failure_summary(loans, year),
    by_size      = failure_summary(loans, size) |> add_shares(),
    by_size_year = failure_summary(loans, size, year),
    explorer     = explorer_cells(loans),
    by_term      = loans |>
      filter(between(term, min(STANDARD_TERMS), max(STANDARD_TERMS))) |>
      failure_summary(term_band = term_band(term)),
    large_loans  = failure_summary(loans, large = approved > LARGE_LOAN) |> add_shares() |> filter(large),
    small_loans  = failure_summary(loans, small = approved <= SMALL_LOAN) |> add_shares() |> filter(small),
    odd_terms    = c(failed = mean(loans$odd_term[loans$failed]),
                     repaid = mean(loans$odd_term[!loans$failed])),
    paid_with_loss = sum(!loans$failed & loans$written_off > 0),
    rate_if_those_failed = mean(loans$failed | loans$written_off > 0),
    auc          = models$auc,
    coefficients = models$coefficients,
    test_overall = summarise(models$test, expected = mean(risk), actual = mean(failed)),
    risk_groups  = risk_groups(models$test),
    review       = review_strategies(models$test),
    test_written_off = sum(models$test$written_off)
  )
}

#' Stop the run if the tables don't agree with each other or with the raw file.
check_results <- function(results, raw) {
  total  <- results$overall
  states <- setdiff(results$explorer$labels$state, "Unknown")
  stopifnot(
    "loan numbers are not unique"      = n_distinct(raw$LoanNr_ChkDgt) == nrow(raw),
    "some rows went missing"           = total$loans + sum(results$excluded$loans) == nrow(raw),
    "years don't add up"               = sum(results$by_year$failures) == total$failures,
    "sizes don't add up"               = sum(results$by_size$written_off) == total$written_off,
    "a rate is outside 0-1"            = all(between(results$by_size_year$rate, 0, 1)),
    "explorer cells don't add up"      = sum(results$explorer$cells$failures) == total$failures,
    "a state is missing from the map"  = setequal(states, tile_positions()$state),
    "a model did worse than guessing"  = all(results$auc > 0.5)
  )
  invisible(results)
}
