#' Failure rate and dollars lost for any grouping, e.g. failure_summary(loans, size, year)
failure_summary <- function(loans, ...) {
  loans |>
    group_by(...) |>
    summarise(
      loans        = n(),
      failures     = sum(failed),
      rate         = failures / loans,
      written_off  = sum(written_off),
      lost_per_100 = 100 * written_off / sum(paid_out),
      .groups      = "drop"
    )
}

#' Add each row's share of all loans and of all dollars written off.
add_shares <- function(summary) {
  mutate(summary, loan_share = loans / sum(loans), dollar_share = written_off / sum(written_off))
}

#' Counts for every mix of period, size, industry and state, so the page can filter them.
#' Text is stored once in `labels` and each row points to it by position, which keeps the page small.
explorer_cells <- function(loans) {
  cells <- loans |>
    mutate(
      period = cut(year, PERIOD_BREAKS, labels = PERIOD_LABELS),
      sector = fct_relevel(factor(str_replace(sector, "unknown", "Not recorded")), "Not recorded", after = Inf),
      state  = factor(replace_na(state, "Unknown"))
    ) |>
    failure_summary(period, size, sector, state)

  dimensions <- select(cells, period, size, sector, state)
  list(
    labels = map(dimensions, levels),
    cells  = c(map(dimensions, \(column) as.integer(column) - 1L),
               list(loans = cells$loans, failures = cells$failures, written_off = cells$written_off))
  )
}

#' Put a term into a standard length ("84") or the gap between two of them ("61-83").
term_band <- function(term, standard = STANDARD_TERMS) {
  gaps   <- paste0(head(standard, -1) + 1, "-", tail(standard, -1) - 1)
  levels <- c(rbind(standard, c(gaps, NA)))   # 36, 37-59, 60, 61-83, ...
  band   <- if_else(term %in% standard, as.character(term), gaps[findInterval(term, standard)])
  factor(band, levels = na.omit(levels))
}

#' Area under the ROC curve: the chance that a random failed loan scores higher
#' than a random repaid one. 0.5 is guessing, 1 is perfect.
auc <- function(score, failed) {
  ranks    <- rank(score)
  n_failed <- as.numeric(sum(failed))
  n_repaid <- sum(!failed)
  (sum(ranks[failed]) - n_failed * (n_failed + 1) / 2) / (n_failed * n_repaid)
}
