# Agreement between two binary classifications

Cohen's kappa with its large-sample 95% confidence interval (Fleiss,
Cohen and Everitt 1969 standard error), McNemar's exact test on the
discordant pairs, and the reclassification table. Pairs with a missing
value are dropped.

## Usage

``` r
bdr_agreement(a, b, labels = c("2005", "2022"), conf_level = 0.95)
```

## Arguments

- a, b:

  Logical vectors (e.g. `bdr_2005` and `bdr_2022`).

- labels:

  Names of the two classifications, used in the table.

- conf_level:

  Confidence level for kappa.

## Value

An object of class `bdr_agreement`: a list with `table`, `n`, `observed`
(proportion agreement), `kappa`, `kappa_ci`, `mcnemar_p`, `only_a`,
`only_b` (counts positive under one classification only).

## Examples

``` r
res <- bdr_classify(bdr_sim)
bdr_agreement(res$bdr_2005, res$bdr_2022)
#> Agreement between 2005 and 2022 (n = 500 )
#> 
#>        2022
#> 2005    FALSE TRUE
#>   FALSE   333   38
#>   TRUE     14  115
#> 
#> Observed agreement: 89.6%
#> Cohen's kappa: 0.744 (95% CI 0.679 to 0.809)
#> Positive only under 2005: 14; only under 2022: 38; McNemar exact p = 0.0012
```
