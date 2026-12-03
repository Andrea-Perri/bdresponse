# Classify a cohort under both criteria

Classify a cohort under both criteria

## Usage

``` r
bdr_classify(
  data,
  fev1_pre = "fev1_pre",
  fev1_post = "fev1_post",
  fev1_pred = "fev1_pred",
  fvc_pre = NULL,
  fvc_post = NULL,
  fvc_pred = NULL,
  min_change_l = 0.2
)
```

## Arguments

- data:

  A data frame, one row per test.

- fev1_pre, fev1_post, fev1_pred:

  Column names for FEV1 (litres).

- fvc_pre, fvc_post, fvc_pred:

  Optional column names for FVC. When given, a test is positive if FEV1
  or FVC meets the criterion.

- min_change_l:

  Volume condition of the 2005 criterion (litres).

## Value

`data` with added columns: `fev1_pct_baseline`, `fev1_pct_predicted`,
`bdr_2005`, `bdr_2022`, `decrease` (FEV1 fell after bronchodilator) and
`bdr_category` (`"negative both"`, `"positive both"`, `"2005 only"`,
`"2022 only"`).

## Examples

``` r
res <- bdr_classify(bdr_sim)
table(res$bdr_category)
#> 
#> negative both     2005 only     2022 only positive both 
#>           333            14            38           115 
```
