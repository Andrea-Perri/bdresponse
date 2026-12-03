# Change after bronchodilator

Absolute change and the two relative changes used by the ATS/ERS
criteria.

## Usage

``` r
bdr_change(pre, post, predicted = NULL)
```

## Arguments

- pre, post:

  Pre- and post-bronchodilator values, in litres (FEV1 or FVC).

- predicted:

  Predicted value in litres (e.g. GLI-2012); needed only for
  `pct_predicted`.

## Value

A data frame with `change_l` (post - pre), `pct_baseline` (100 \* change
/ pre, 2005 criterion) and `pct_predicted` (100 \* change / predicted,
2022 criterion).

## Examples

``` r
# worked example of the 2022 standard: 2.0 L -> 2.4 L, predicted 3.32 L
bdr_change(2.0, 2.4, 3.32)
#>   change_l pct_baseline pct_predicted
#> 1      0.4           20      12.04819
```
