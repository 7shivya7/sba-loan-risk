# Interactive charts for the dashboard. Each takes a summary table and returns a plotly chart.

GREEN <- "#007a4d"
PINK  <- "#e5407a"
INK   <- "#04140d"
MUTED <- "#52615a"
GRID  <- "#e3e8e5"
HEAT  <- list(list(0, "#ffeef3"), list(0.5, "#e5407a"), list(1, "#5e0a2c"))

percent <- scales::label_percent(accuracy = 1)
dollars <- scales::label_dollar(accuracy = 0.1, scale_cut = c(" million" = 1e6, " billion" = 1e9))
commas   <- scales::label_comma()

#' Percentages for bar labels, without rounding a small rate down to zero.
percent_label <- function(x) if_else(x > 0 & x < 0.01, "<1%", percent(x))

#' Shared look: no toolbar, no zoom, quiet grid.
style_chart <- function(chart, height, x = list(), y = list(), margin = list(), ...) {
  axis <- list(title = "", gridcolor = GRID, zeroline = FALSE, fixedrange = TRUE,
               tickfont = list(color = MUTED), ticks = "", automargin = TRUE)
  chart$height <- height
  # plotly ships a helper for very old browsers that throws an error in some installs
  chart$dependencies <- discard(chart$dependencies, \(d) d$name == "typedarray")
  chart |>
    layout(
      xaxis = modifyList(axis, x), yaxis = modifyList(axis, y),
      margin = modifyList(list(l = 0, r = 8, t = 8, b = 0), margin),
      font = list(family = "Schibsted Grotesk, Helvetica, Arial, sans-serif", size = 14, color = INK),
      paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(0,0,0,0)", showlegend = FALSE,
      hoverlabel = list(bgcolor = INK, bordercolor = INK, font = list(color = "#ffffff")), ...
    ) |>
    config(displayModeBar = FALSE, responsive = TRUE)
}

note <- function(x, y, text, ...) {
  modifyList(list(x = x, y = y, text = text, showarrow = FALSE, font = list(color = INK)), list(...))
}

chart_years <- function(by_year) {
  peak  <- slice_max(by_year, rate, n = 1)
  ends  <- filter(by_year, year %in% range(year))
  plot_ly(by_year, x = ~year, y = ~rate) |>
    add_lines(line = list(color = INK, width = 3), fill = "tozeroy", fillcolor = "rgba(4,20,13,.12)",
              hovertemplate = ~paste0("<b>", year, "</b><br>", percent(rate), " of ", commas(loans),
                                      " loans failed<extra></extra>")) |>
    add_markers(data = bind_rows(peak, ends), marker = list(color = INK, size = 10), hoverinfo = "skip") |>
    style_chart(300,
      x = list(dtick = 5, showgrid = FALSE, tickfont = list(color = INK), range = c(1989.3, 2011.2)),
      y = list(visible = FALSE, range = c(0, 0.5)), margin = list(r = 0),
      annotations = list(
        note(peak$year, peak$rate, paste0("<b>", percent(peak$rate), "</b> of ", peak$year, " loans"),
             xanchor = "right", xshift = -12, font = list(size = 17)),
        note(ends$year[1], ends$rate[1], percent(ends$rate[1]), yshift = 18),
        note(ends$year[2], ends$rate[2], percent(ends$rate[2]), xshift = 4, yshift = -18)))
}

chart_terms <- function(by_term) {
  by_term |>
    mutate(color = if_else(term_band %in% STANDARD_TERMS, GREEN, PINK)) |>
    plot_ly(x = ~term_band, y = ~rate) |>
    add_bars(marker = list(color = ~color, cornerradius = 4), text = ~percent_label(rate),
             textposition = "outside", cliponaxis = FALSE,
             hovertemplate = ~paste0("<b>", term_band, " months</b><br>", commas(failures), " of ",
                                     commas(loans), " loans failed<extra></extra>")) |>
    style_chart(290, x = list(type = "category", showgrid = FALSE), y = list(visible = FALSE, range = c(0, 0.76)),
                bargap = 0.3)
}

#' One dot for how often loans fail, one for how much of the money they lose.
chart_sizes <- function(by_size) {
  sizes <- mutate(by_size, size = factor(size, rev(levels(size))))
  plot_ly(sizes, y = ~size) |>
    add_segments(x = ~rate, xend = ~dollar_share, yend = ~size, line = list(color = "#c4cec9", width = 3),
                 hoverinfo = "skip") |>
    add_markers(x = ~rate, marker = list(color = GREEN, size = 15),
                hovertemplate = ~paste0("<b>", size, "</b><br>", percent(rate), " failed<extra></extra>")) |>
    add_markers(x = ~dollar_share, marker = list(color = PINK, size = 15, symbol = "diamond"),
                hovertemplate = ~paste0("<b>", size, "</b><br>", dollars(written_off), " written off, ",
                                        percent(dollar_share), " of the total<extra></extra>")) |>
    style_chart(330, x = list(tickformat = ".0%", range = c(0, 0.32), dtick = 0.1))
}

chart_size_by_year <- function(by_size_year) {
  plot_ly(by_size_year, x = ~year, y = ~size, z = ~rate, type = "heatmap", colorscale = HEAT,
          zmin = 0, zmax = 0.5, xgap = 2, ygap = 2, showscale = FALSE,
          customdata = ~paste0("<b>", size, ", ", year, "</b><br>", percent(rate), " of ", commas(loans), " loans failed"),
          hovertemplate = "%{customdata}<extra></extra>") |>
    style_chart(330, x = list(dtick = 5, showgrid = FALSE),
                y = list(autorange = "reversed", showgrid = FALSE))
}

chart_sectors <- function(by_sector) {
  by_sector |>
    mutate(sector = fct_reorder(sector, rate), color = if_else(rate == min(rate), GREEN, PINK)) |>
    plot_ly(x = ~rate, y = ~sector) |>
    add_segments(x = 0, xend = ~rate, yend = ~sector, line = list(color = "#c4cec9", width = 2), hoverinfo = "skip") |>
    add_markers(marker = list(color = ~color, size = 12),
                hovertemplate = ~paste0("<b>", sector, "</b><br>", percent(rate), " of ", commas(loans),
                                        " loans failed<extra></extra>")) |>
    add_text(text = ~paste0("   ", percent(rate)), textposition = "middle right", cliponaxis = FALSE, hoverinfo = "skip",
             textfont = list(color = INK)) |>
    style_chart(450, x = list(visible = FALSE, range = c(0, 0.41)), y = list(showgrid = FALSE))
}

# Where each state sits on a tile map: one string per row, two letters per tile
TILE_ROWS <- c(
  "AK..................ME",
  "..................VTNH",
  "WAIDMTNDMNILWIMINYRIMA",
  "ORNVWYSDIAINOHPANJCT..",
  "CAUTCONEMOKYWVVAMDDE..",
  "..AZNMKSARTNNCSCDC....",
  "......OKLAMSALGA......",
  "HI....TX........FL...."
)

tile_positions <- function(rows = TILE_ROWS) {
  imap(rows, \(row, i) tibble(
    state = str_sub(row, seq(1, str_length(row), 2), seq(2, str_length(row), 2)),
    col = seq_along(state), row = i
  )) |>
    list_rbind() |>
    filter(state != "..")
}

#' Full state name for a two-letter code.
state_label <- function(code) c(set_names(state.name, state.abb), DC = "Washington, DC")[code]

chart_states <- function(by_state) {
  tiles  <- inner_join(tile_positions(), by_state, by = "state")
  labels <- pmap(tiles, \(state, col, row, rate, ...) {
    note(col, row, paste0("<b>", state, "</b><br>", percent(rate)),
         font = list(size = 12, color = if_else(rate > 0.21, "#ffffff", INK)))
  })
  tiles |>
    plot_ly(x = ~col, y = ~row, z = ~rate, type = "heatmap", colorscale = HEAT,
            zmin = 0, zmax = 0.4, xgap = 3, ygap = 3, showscale = FALSE,
            customdata = ~paste0("<b>", state_label(state), "</b><br>", percent(rate), " of ", commas(loans), " loans failed"),
            hovertemplate = "%{customdata}<extra></extra>") |>
    style_chart(450, x = list(visible = FALSE), y = list(visible = FALSE, autorange = "reversed"),
                annotations = labels)
}

chart_risk_groups <- function(groups) {
  names <- c("Safest<br>fifth", "2", "3", "4", "Riskiest<br>fifth")
  plot_ly(groups, x = names) |>
    add_bars(y = ~actual, marker = list(color = PINK, cornerradius = 4), text = ~percent(actual),
             textposition = "outside", cliponaxis = FALSE, hovertemplate = "%{y:.0%} actually failed<extra></extra>") |>
    add_bars(y = ~expected, marker = list(color = GREEN, cornerradius = 4), text = ~percent(expected),
             textposition = "outside", cliponaxis = FALSE, hovertemplate = "Model expected %{y:.0%}<extra></extra>") |>
    style_chart(310, x = list(categoryorder = "array", categoryarray = names, showgrid = FALSE),
                y = list(visible = FALSE, range = c(0, 0.54)), barmode = "group", bargap = 0.3, bargroupgap = 0.06)
}
