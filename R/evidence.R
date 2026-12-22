#' Every number quoted in the README, taken straight from the results.
#' run.R saves this as output/key_results.csv, and a test checks the README against it.
key_results <- function(r) {
  large    <- filter(r$large_loans, large)
  small    <- filter(r$small_loans, small)
  covered  <- deframe(select(r$review, strategy, dollar_share))
  peak     <- slice_max(r$by_year, rate, n = 1)
  score    <- \(model) sprintf("%.2f", r$auc[[model]])
  odd      <- deframe(r$odd_terms)
  per_100  <- \(group) sprintf("$%.2f", 100 * group$written_off / group$paid_out)

  tribble(
    ~result,                                                         ~value,                                  ~computed_in,
    "Finished loans studied",                                        commas(r$overall$loans),                 "R/clean.R",
    "Loans that failed",                                             percent(r$overall$rate),                 "failure_summary()",
    "Dollars written off",                                           dollars(r$overall$written_off),          "failure_summary()",
    "Highest failure rate by year (2007 approvals)",                 percent(peak$rate),                      "failure_summary()",
    "Loans over $350K, share of all loans",                          percent(large$loan_share),               "add_shares()",
    "Loans over $350K, share of dollars written off",                percent(large$dollar_share),             "add_shares()",
    "Loans up to $50K, share of all loans",                          percent(small$loan_share),               "add_shares()",
    "Loans up to $50K, share of dollars written off",                percent(small$dollar_share),             "add_shares()",
    "Written off per $100 paid out, loans over $350K",               per_100(large),                          "failure_summary()",
    "Written off per $100 paid out, loans up to $50K",               per_100(small),                          "failure_summary()",
    "Failed loans whose term isn't a whole number of years",         percent(odd[["TRUE"]]),                  "analyze_loans()",
    "Repaid loans whose term isn't a whole number of years",         percent(odd[["FALSE"]]),                 "analyze_loans()",
    "AUC with the loan term",                                        score("with_term"),                      "fit_models()",
    "AUC without it, logistic regression",                           score("logistic"),                       "fit_models()",
    "AUC without it, random forest",                                 score("forest"),                         "fit_models()",
    "2006-2008 loans the model expected to fail",                    percent(r$test_overall$expected),        "fit_models()",
    "2006-2008 loans that did fail",                                 percent(r$test_overall$actual),          "fit_models()",
    "Losses covered by reviewing the top 20% by risk score",         percent(covered[["Highest risk score"]]), "review_strategies()",
    "Losses covered by reviewing the largest 20%",                   percent(covered[["Largest loans"]]),     "review_strategies()",
    "Losses covered by random forest score x loan size, top 20%",    percent(covered[["Random forest score x loan size"]]), "review_strategies()"
  )
}
