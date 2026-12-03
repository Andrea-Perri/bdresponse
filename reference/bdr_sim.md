# Simulated bronchodilator tests in children

500 simulated spirometry tests (ages 6-17) for examples and tests.
Predicted values come from a simple height-based formula, not from
GLI-2012. Not real patients.

## Usage

``` r
bdr_sim
```

## Format

A data frame with 500 rows and 9 columns:

- id:

  Test identifier.

- age:

  Age in years.

- sex:

  `"F"` or `"M"`.

- fev1_pre, fev1_post, fev1_pred:

  FEV1 before and after bronchodilator, and predicted (L).

- fvc_pre, fvc_post, fvc_pred:

  The same for FVC (L).

## Source

`data-raw/bdr_sim.R`
