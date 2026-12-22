# What a lender knows on the day it decides. The loan term is left out on purpose.
KNOWN_AT_APPROVAL <- failed ~ size + guarantee + sector + business + log_employees +
  credit_line + low_doc + franchise

#' Train on earlier loans and score later ones, the way a lender would have to.
#' The second model adds the loan term, to show how much that one column changes the score.
fit_models <- function(loans) {
  loans <- mutate(loans, log_employees = log1p(pmin(employees, 500)), term_capped = pmin(term, 360))
  train <- filter(loans, between(year, TRAIN_YEARS[1], TRAIN_YEARS[2]))
  test  <- filter(loans, between(year, TEST_YEARS[1], TEST_YEARS[2]))

  logistic  <- glm(KNOWN_AT_APPROVAL, binomial, train)
  with_term <- glm(update(KNOWN_AT_APPROVAL, . ~ . + odd_term + term_capped), binomial, train)
  forest    <- ranger::ranger(KNOWN_AT_APPROVAL, mutate(train, failed = factor(failed)),
                              num.trees = 200, min.node.size = 200, sample.fraction = 0.3,
                              probability = TRUE, seed = 1)

  test <- mutate(test,
                 risk        = predict(logistic, test, type = "response"),
                 risk_forest = predict(forest, test)$predictions[, "TRUE"],
                 risk_group  = ntile(risk, 5))

  list(
    test         = test,
    coefficients = coef(logistic),
    auc = c(logistic  = auc(test$risk, test$failed),
            forest    = auc(test$risk_forest, test$failed),
            with_term = auc(predict(with_term, test), test$failed))
  )
}

#' If a lender could only look closely at some of the loans, how much of the money lost
#' would be in the ones it picked? Compares four ways of choosing them.
review_strategies <- function(test, share = REVIEW_SHARE) {
  priority <- list(
    "Highest risk score"              = test$risk,
    "Largest loans"                   = test$approved,
    "Risk score x loan size"          = test$risk * test$approved,
    "Random forest score x loan size" = test$risk_forest * test$approved
  )
  n_reviewed <- round(share * nrow(test))

  imap(priority, \(score, strategy) {
    picked <- rank(-score, ties.method = "first") <= n_reviewed
    tibble(strategy,
           failure_share = sum(test$failed[picked]) / sum(test$failed),
           dollar_share  = sum(test$written_off[picked]) / sum(test$written_off))
  }) |>
    list_rbind()
}

#' Compare what the model expected with what happened, from the safest fifth to the riskiest.
risk_groups <- function(test) {
  test |>
    group_by(risk_group) |>
    summarise(min_risk = min(risk), expected = mean(risk), actual = mean(failed),
              large_loans = sum(approved > LARGE_LOAN)) |>
    mutate(large_share = large_loans / sum(large_loans))
}
