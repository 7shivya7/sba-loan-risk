# How numbers are written, on the page and in the README.

percent <- scales::label_percent(accuracy = 1)
dollars <- scales::label_dollar(accuracy = 0.1, scale_cut = c(" million" = 1e6, " billion" = 1e9))
cents   <- scales::label_dollar(accuracy = 0.01)
commas  <- scales::label_comma()
score   <- scales::label_number(accuracy = 0.01)
