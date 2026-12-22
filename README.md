# Small business loan risk

An interactive dashboard in R on 848,000 loans backed by the U.S. Small Business Administration (SBA): which ones failed, what they cost, and what a lender could have seen coming.

![The dashboard: small loans fail more often, large loans lose more money](docs/preview.png)

**To open it,** download [`output/dashboard.html`](output/dashboard.html) and open it in a browser. The charts respond to hover, and there is a small form to try the model on a loan of your own.

## What I found

- **Small loans fail more often, but large loans lose more money.** Loans over $350K are 16% of loans and 42% of the $11.2 billion written off.
- **The best predictor was one I couldn't trust.** The loan term seems to have been changed after loans got into trouble. With it, the model scores an AUC of 0.94. Without it, 0.60. I left it out.
- **The model missed the crash.** Trained on 2000-2005 loans, it expected 20% of 2006-2008 loans to fail. In fact 39% did. It can help decide what to review first, but not how much to set aside.

## How it works

```
data/sba_loans.csv.gz
   └─ R/clean.R      drop unusable rows, decode the coded columns
       ├─ R/metrics.R    failure rates and dollars by any grouping, AUC
       ├─ R/model.R      logistic regression and random forest, tested on later years
       └─ R/pipeline.R   build every table, then check they agree with each other
           └─ dashboard.Rmd + R/charts.R   the page and its plotly charts
```

`R/config.R` holds the choices that shape the results, such as the years I study and the loan size bands.

A few decisions worth knowing about:

- **The test set is later in time, not random.** A lender scores next year's loans with last year's data, so the model is tested the same way.
- **Logistic regression over random forest.** The forest scored 0.64 against 0.60. I kept the simpler model because I can say what each input does.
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
