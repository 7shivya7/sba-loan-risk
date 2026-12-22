test_that("every number in the README's results table matches the last run", {
  root    <- normalizePath(file.path("..", ".."))
  results <- read_csv(file.path(root, "output", "key_results.csv"), col_types = "ccc")
  readme  <- read_lines(file.path(root, "README.md"))
  rows    <- paste0("| ", results$result, " | ", results$value, " |")
  expect_true(all(map_lgl(rows, \(row) any(startsWith(readme, row)))))
})
