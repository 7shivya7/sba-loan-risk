test_that("the README's results table matches the last run", {
  root    <- normalizePath(file.path("..", ".."))
  results <- read_csv(file.path(root, "output", "key_results.csv"), col_types = "ccc")
  readme  <- read_lines(file.path(root, "README.md")) |> str_match("^\\| (.+?) \\| (.+?) \\| `")
  quoted  <- deframe(tibble(readme[, 2], readme[, 3]))[results$result]

  # the random forest's AUC can move by 0.01 between versions of ranger
  forest <- results$result == "AUC without it, random forest"
  expect_equal(unname(quoted[!forest]), results$value[!forest])
  expect_lt(abs(parse_number(quoted[forest]) - parse_number(results$value[forest])), 0.015)
})
