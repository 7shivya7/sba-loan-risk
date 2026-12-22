#' Read the loan file. Everything comes in as text because several columns hold stray codes.
read_loans <- function(path = DATA_FILE) {
  read_csv(path, col_types = cols(.default = "c"))
}

#' Label the reason a row can't be used, or NA if it can.
exclusion_reason <- function(status, year, years = STUDY_YEARS) {
  case_when(
    is.na(status)    ~ "No final outcome recorded",
    year < years[1]  ~ paste("Approved before", years[1]),
    year > years[2]  ~ paste("Approved after", years[2])
  )
}

#' Turn a coded column into readable values. Anything not in `codes` becomes "unknown".
decode <- function(x, codes) {
  coalesce(unname(codes[x]), "unknown")
}

#' Returns `loans` (one row per usable loan) and `excluded` (a count by reason).
clean_loans <- function(raw) {
  flagged <- raw |>
    mutate(
      year   = as.integer(str_sub(ApprovalFY, 1, 4)),   # one year is written "1976A"
      reason = exclusion_reason(MIS_Status, year)
    )

  loans <- flagged |>
    filter(is.na(reason)) |>
    transmute(
      id          = LoanNr_ChkDgt,
      state       = State,
      year,
      failed      = MIS_Status == "CHGOFF",
      approved    = parse_number(GrAppv),
      paid_out    = parse_number(DisbursementGross),
      written_off = parse_number(ChgOffPrinGr),
      guarantee   = parse_number(SBA_Appv) / approved,
      size        = cut(approved, SIZE_BREAKS, labels = SIZE_LABELS),
      term        = as.integer(Term),
      odd_term    = term %% 12 != 0,   # not a whole number of years
      employees   = as.integer(NoEmp),
      sector      = decode(str_sub(NAICS, 1, 2), SECTORS),
      business    = decode(NewExist, c("1" = "existing", "2" = "new")),
      credit_line = decode(RevLineCr, c("Y" = "yes", "N" = "no")),
      low_doc     = decode(LowDoc, c("Y" = "yes", "N" = "no")),
      franchise   = !FranchiseCode %in% c("0", "1")
    )

  excluded <- flagged |>
    filter(!is.na(reason)) |>
    count(reason, name = "loans", sort = TRUE)

  list(loans = loans, excluded = excluded)
}
