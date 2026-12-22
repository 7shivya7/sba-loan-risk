# Small business loan risk

An interactive dashboard in R on 848,000 loans backed by the U.S. Small Business Administration (SBA): which ones failed, what they cost, and what a lender could have seen coming.

![Top of the dashboard: small loans fail more often, large loans lose more money](docs/preview.png)

![The filters, set to Florida loans approved from 2006 to 2008: 57% failed](docs/explorer.png)

**To open it,** download [`output/dashboard.html`](output/dashboard.html) and open it in a browser. You can filter the loans by year, size, industry and state, and try the model on a loan of your own.

## What I found

- **Small loans fail more often, but large loans lose more money.** Loans over $350K are 16% of loans and 42% of the $11.2 billion written off.
- **The best predictor was one I couldn't trust.** The loan term seems to have been changed after loans got into trouble. With it, the model scores an AUC of 0.94. Without it, 0.60. I left it out.
- **The model missed the crash.** Trained on 2000-2005 loans, it expected 20% of 2006-2008 loans to fail. In fact 39% did. A score can help rank loans, but it can't set the budget for losses.
- **Loan size beats the risk score for finding losses.** If a lender could review one in five of the 2006-2008 loans, picking the highest risk scores would cover 9% of the dollars lost. Picking the largest loans would cover 57%. Size times a random forest score gets to 63%.

## How it works

```
data/sba_loans.csv.gz
   └─ R/clean.R      drop unusable rows, decode the coded columns
       ├─ R/metrics.R    failure rates and dollars by any grouping, counts for the filters, AUC
       ├─ R/model.R      logistic regression and random forest, tested on later years,
       │                 and what each would catch in dollars
       └─ R/pipeline.R   build every table, then check they agree with each other
           └─ dashboard.Rmd + R/charts.R   the page and its plotly charts
               └─ assets/            styles, plus JavaScript for the filters and the model form
```

`R/config.R` holds the choices that shape the results, such as the years I study and the loan size bands.

A few decisions worth knowing about:

- **The test set is later in time, not random.** A lender scores next year's loans with last year's data, so the model is tested the same way.
- **Two models, two jobs.** The form on the page uses logistic regression because I can say what each input does. The random forest ranks a bit better (AUC 0.64 against 0.60), so it's the one I'd build on for finding losses.
- **The filters run in the browser.** R prepares about 18,000 rows of counts and a short script adds them up, so the page works as a single file with no server.
- **Odd codes become "unknown".** Some yes/no columns contain values like `T` or `0` that the data guide doesn't explain, so I didn't guess.

## Run it

You need R 4.2 or newer and pandoc (it comes with RStudio).

```r
install.packages(c("tidyverse", "scales", "ranger", "plotly", "rmarkdown", "knitr", "jsonlite", "base64enc", "testthat"))
```

```
Rscript run.R              # rebuilds the dashboard, under a minute
Rscript tests/testthat.R   # runs the tests
```

## Limits

Only finished loans are in the data, so long loans from 2006-2008 that were still being paid are missing and the peak is probably overstated. The patterns show what goes along with failing, not what causes it.

## Data

[Should This Loan be Approved or Denied?](https://www.kaggle.com/datasets/mirbektoktogaraev/should-this-loan-be-approved-or-denied) on Kaggle, 899,164 loans. I left out business names, cities and zip codes because I don't use them. Original source: Li, Mickel and Taylor, [Journal of Statistics Education, 2018](https://doi.org/10.1080/10691898.2018.1434342). The article is open access under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The font is [Schibsted Grotesk](https://fonts.google.com/specimen/Schibsted+Grotesk), under the SIL Open Font License.
