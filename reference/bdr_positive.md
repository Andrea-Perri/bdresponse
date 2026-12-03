# Is the bronchodilator test positive?

- `"ats2005"`: increase of at least 12% of the baseline value **and** at
  least `min_change_l` litres (200 mL in the 2005 statement). The volume
  condition is often dropped in children; set `min_change_l = 0` to do
  so.

- `"ers2022"`: increase greater than 10% of the predicted value.

## Usage

``` r
bdr_positive(
  pre,
  post,
  predicted = NULL,
  criterion = c("ats2005", "ers2022"),
  min_change_l = 0.2
)
```

## Arguments

- pre, post:

  Pre- and post-bronchodilator values, in litres (FEV1 or FVC).

- predicted:

  Predicted value in litres (e.g. GLI-2012); needed only for
  `pct_predicted`.

- criterion:

  `"ats2005"` or `"ers2022"`.

- min_change_l:

  Minimum absolute increase in litres for `"ats2005"`.

## Value

Logical vector; `NA` where an input is missing.

## Details

Applied to one parameter at a time. Both statements call the test
positive if FEV1 **or** FVC meets the criterion; see
[`bdr_classify()`](https://andrea-perri.github.io/bdresponse/reference/bdr_classify.md)
for that.

## Examples

``` r
bdr_positive(2.0, 2.4, 3.32, "ers2022")  # 12.0% of predicted: positive
#> [1] TRUE
bdr_positive(1.0, 1.15, criterion = "ats2005")  # +15% but only 150 mL
#> [1] FALSE
bdr_positive(1.0, 1.15, criterion = "ats2005", min_change_l = 0)
#> [1] TRUE
```
