# Small business loan risk

An interactive dashboard in R on 848,000 loans backed by the U.S. Small Business Administration (SBA): which ones failed, what they cost, and what a lender could have seen coming.

![Top of the dashboard: small loans fail more often, large loans lose more money](docs/preview.png)

![The filters, set to Florida loans approved from 2006 to 2008: 57% failed](docs/explorer.png)

**To open it,** download [`output/dashboard.html`](output/dashboard.html) and open it in a browser. You can filter the loans by year, size, industry and state, and try the model on a loan of your own.

**Anyone can rebuild it.** The code and the data are both in this repository, so nothing depends on me or my computer. The loan records come from a U.S. government agency and are already public. There's no sign-up, request or approval to get them. If you use or refer to this code, please [credit and cite me](#credit-and-citation).

## What I found

- **Small loans fail more often, but large loans lose more money.** Loans over $350K are 16% of loans and 42% of the $11.2 billion written off. For each $100 paid out, small loans (up to $50K) still lose more: $15.47 against $5.13.
- **The best predictor was one I couldn't trust.** The loan term seems to have been changed after loans got into trouble. With it, the model scores an AUC of 0.94. Without it, 0.60. I left it out.
- **The model missed the crash.** Trained on 2000-2005 loans, it expected 20% of 2006-2008 loans to fail. In fact 39% did. A score can help rank loans, but it can't set the budget for losses.
- **Loan size beats the risk score for finding losses.** If a lender could review one in five of the 2006-2008 loans, picking the highest risk scores would cover 9% of the dollars lost. Picking the largest loans would cover 57%. Size times a random forest score gets to 63%.

## Built with

| | |
|---|---|
| **Type of project** | Exploratory analysis, predictive modeling (classification) and an interactive BI dashboard |
| **Languages** | R for all the analysis, JavaScript for the filters and the form, HTML and CSS for the page |
| **Data preparation** | tidyverse 2.0 (dplyr, tidyr, readr, stringr, forcats, purrr) |
| **Models** | Logistic regression (`glm` in base R), random forest (ranger 0.16) |
| **Charts and page** | plotly 4.10, R Markdown 2.25, knitr, scales, jsonlite, base64enc, pandoc 3.1 |
| **Testing** | testthat 3.2 |
| **Platform** | R 4.3.3 on Linux. Code is hosted on GitHub. The dashboard is one HTML file that opens in any modern browser, with no server |
| **Data** | One compressed CSV, 899,164 rows |

## How it works

```
data/sba_loans.csv.gz
   └─ R/clean.R      drop unusable rows, decode the coded columns
       ├─ R/metrics.R    failure rates and dollars by any grouping, counts for the filters, AUC
       ├─ R/model.R      logistic regression and random forest, tested on later years,
       │                 and what each would catch in dollars
       └─ R/pipeline.R   build every table, then check they agree with each other
           ├─ R/evidence.R           save the numbers quoted in this README
           └─ dashboard.Rmd + R/charts.R   the page and its plotly charts
               └─ assets/            styles, plus JavaScript for the filters and the model form
```

`R/config.R` holds the choices that shape the results, such as the years I study and the loan size bands. `R/format.R` decides how numbers are written.

A few decisions worth knowing about:

- **The test set is later in time, not random.** A lender scores next year's loans with last year's data, so the model is tested the same way.
- **Two models, two jobs.** The form on the page uses logistic regression because I can say what each input does. The random forest ranks a bit better (AUC 0.64 against 0.60), so it's the one I'd build on for finding losses.
- **The filters run in the browser.** R prepares about 18,000 rows of counts and a short script adds them up, so the page works as a single file with no server.
- **Odd codes become "unknown".** Some yes/no columns contain values like `T` or `0` that the data guide doesn't explain, so I didn't guess.

## Run it

You need R 4.2 or newer and pandoc (it comes with RStudio). Download or clone this repository, open R in its folder and install the packages:

```r
install.packages(c("tidyverse", "scales", "ranger", "plotly", "rmarkdown", "knitr", "jsonlite", "base64enc", "testthat"))
```

Then, from a terminal in the same folder:

```
Rscript run.R              # rebuilds the dashboard, about a minute
Rscript tests/testthat.R   # runs the tests
```

It has been rebuilt on two setups: R 4.3 with the versions listed above, and R 4.6 with the newest packages, starting from a fresh download. Every number in the table below came out the same except one. The random forest's AUC was 0.64 on the first and 0.65 on the second, most likely because the newer version of ranger draws its random samples differently.

## Check the results

`run.R` starts from the data file in this repository and saves every number below to [`output/key_results.csv`](output/key_results.csv). A test fails if this table and that file disagree.

| Result | Value | Computed in |
|---|---|---|
| Finished loans studied | 847,980 | `R/clean.R` |
| Loans that failed | 17% | `failure_summary()` |
| Dollars written off | $11.2 billion | `failure_summary()` |
| Highest failure rate by year (2007 approvals) | 43% | `failure_summary()` |
| Loans over $350K, share of all loans | 16% | `add_shares()` |
| Loans over $350K, share of dollars written off | 42% | `add_shares()` |
| Loans up to $50K, share of all loans | 40% | `add_shares()` |
| Loans up to $50K, share of dollars written off | 18% | `add_shares()` |
| Written off per $100 paid out, loans over $350K | $5.13 | `failure_summary()` |
| Written off per $100 paid out, loans up to $50K | $15.47 | `failure_summary()` |
| Failed loans whose term isn't a whole number of years | 91% | `analyze_loans()` |
| Repaid loans whose term isn't a whole number of years | 14% | `analyze_loans()` |
| AUC with the loan term | 0.94 | `fit_models()` |
| AUC without it, logistic regression | 0.60 | `fit_models()` |
| AUC without it, random forest | 0.64 | `fit_models()` |
| 2006-2008 loans the model expected to fail | 20% | `fit_models()` |
| 2006-2008 loans that did fail | 39% | `fit_models()` |
| Losses covered by reviewing the top 20% by risk score | 9% | `review_strategies()` |
| Losses covered by reviewing the largest 20% | 57% | `review_strategies()` |
| Losses covered by random forest score x loan size, top 20% | 63% | `review_strategies()` |

**One point is my reading, not a proven fact:** that the loan term was changed after loans got into trouble. The pattern in the table supports it, but the article that published the data doesn't confirm it. Either way, I left the column out of the model.

This is a personal project. Nobody has independently reviewed or certified the results.

## Limits

- Only finished loans are in the data. Long loans from 2006-2008 that were still being paid are missing, so the peak is probably overstated.
- The model learned from how 2000-2005 loans ended, and some of those endings came after 2006. A lender at the time would have known less.
- Covering a loss in a review isn't the same as preventing it. The comparison shows where the losses were, not what a lender would have saved.
- The patterns show what goes along with failing, not what causes it.

## Data source

The data was published with Li, Mickel and Taylor, "Should This Loan be Approved or Denied?: A Large Dataset with Class Assignment Guidelines", [Journal of Statistics Education, 2018](https://doi.org/10.1080/10691898.2018.1434342). It comes from the U.S. Small Business Administration, and it's also [on Kaggle](https://www.kaggle.com/datasets/mirbektoktogaraev/should-this-loan-be-approved-or-denied). My file came from a [public copy on GitHub](https://github.com/ML-Competitions/ShouldThisLoanBeApproved) that links to the Kaggle page. Its 899,164 rows and 27 columns match what the article describes. I kept the 15 columns I use and left out business names, cities and zip codes.

## Can you reuse this?

- **The results: no, not for real decisions.** They describe SBA-backed loans approved from 1990 to 2010 that had already finished. They don't carry over to today's loans, other lenders or loans that were turned down, and the risk form isn't lending advice.
- **The data: check first.** The article is open access under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), so credit its authors. I couldn't confirm a separate license for the data file, so check with the source before you republish it.
- **The code: yes, with credit.** See below.
- **The font:** [Schibsted Grotesk](https://fonts.google.com/specimen/Schibsted+Grotesk) is under the [SIL Open Font License](assets/SchibstedGrotesk-OFL.txt).

## Credit and citation

If you use this code, build on it or refer to it, please credit me and link back to this repository. You can copy this:

> Kalra, Shivya (2026). *Small business loan risk* [R code and dashboard]. GitHub. https://github.com/7shivya7/sba-loan-risk

GitHub's "Cite this repository" button gives the same details. This covers my code and dashboard. The loan data isn't mine, so credit its authors as described under [Data source](#data-source).
