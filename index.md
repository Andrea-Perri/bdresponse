# bdresponse

[![R-CMD-check](https://github.com/Andrea-Perri/bdresponse/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Andrea-Perri/bdresponse/actions/workflows/R-CMD-check.yaml)
![license](https://img.shields.io/badge/license-MIT-green)

Bronchodilator responsiveness in spirometry under the two ATS/ERS
definitions, and how much they disagree in your patients.

| Standard | Positive test |
|----|----|
| ATS/ERS 2005 (Pellegrino et al.) | FEV1 or FVC increases by **≥ 12% of the baseline value and ≥ 200 mL** |
| ERS/ATS 2022 (Stanojevic et al.) | FEV1 or FVC increases by **\> 10% of the individual’s predicted value** |

The 2022 standard moved the denominator from the baseline to the
predicted value, which removes the dependence of the response on the
starting lung function. Patients with low baseline values can lose a
positive test and patients with near-normal values can gain one, so the
switch changes which patients are called responders. The package applies
both definitions to a cohort and measures the reclassification.

It grew out of the analysis for Perri A, Pandolfo A, Malizia V, Shatarat
O, Lazzara V, Viegi G, La Grutta S. *Comparison of bronchodilator test
thresholds: ATS/ERS 2005 vs. ERS/ATS 2022*. Pediatric Respiratory
Journal, 2025.

## Install

``` r

# install.packages("remotes")
remotes::install_github("Andrea-Perri/bdresponse")
```

No dependencies beyond base R.

## Usage

``` r

library(bdresponse)

# one test: the worked example of the 2022 standard
bdr_change(pre = 2.0, post = 2.4, predicted = 3.32)
#>   change_l pct_baseline pct_predicted
#> 1      0.4           20      12.04819

bdr_positive(2.0, 2.4, 3.32, criterion = "ers2022")
#> [1] TRUE

# a cohort: FEV1, plus FVC if available (positive if either meets the criterion)
res <- bdr_classify(bdr_sim,
                    fev1_pre = "fev1_pre", fev1_post = "fev1_post", fev1_pred = "fev1_pred",
                    fvc_pre = "fvc_pre", fvc_post = "fvc_post", fvc_pred = "fvc_pred")
table(res$bdr_category)
#> negative both     2005 only     2022 only positive both
#>           332            14            39           115

bdr_agreement(res$bdr_2005, res$bdr_2022)
#> Agreement between 2005 and 2022 (n = 500 )
#>
#>        2022
#> 2005    FALSE TRUE
#>   FALSE   332   39
#>   TRUE     14  115
#>
#> Observed agreement: 89.4%
#> Cohen's kappa: 0.740 (95% CI 0.674 to 0.805)
#> Positive only under 2005: 14; only under 2022: 39; McNemar exact p = 0.000802
```

`bdr_sim` is simulated (500 children, ages 6–17). Its predicted values
come from a rough height formula, not from reference equations.

### Choices you have to make

- **Predicted values.** The 2022 criterion needs them. Use the same
  reference equations as your laboratory, usually GLI-2012 (for example
  with the `rspiro` package), and pass them in litres.
- **The 200 mL condition in children.** The 2005 statement was written
  for adults, and many paediatric studies apply only the 12% condition.
  `min_change_l = 0` drops the volume condition, as the PRJ 2025
  analysis did; the default (0.2 L) follows the 2005 text.
- **Decreases after bronchodilator** are flagged in `decrease` and kept.
  Whether to exclude them as invalid tests is your decision.

## Functions

| Function | Returns |
|----|----|
| [`bdr_change()`](https://andrea-perri.github.io/bdresponse/reference/bdr_change.md) | absolute change, % of baseline, % of predicted |
| [`bdr_positive()`](https://andrea-perri.github.io/bdresponse/reference/bdr_positive.md) | positive test under `"ats2005"` or `"ers2022"` |
| [`bdr_classify()`](https://andrea-perri.github.io/bdresponse/reference/bdr_classify.md) | both classifications for a data frame, FEV1 and optionally FVC, with a four-level concordance category |
| [`bdr_agreement()`](https://andrea-perri.github.io/bdresponse/reference/bdr_agreement.md) | reclassification table, Cohen’s kappa with 95% CI, McNemar exact test |

The tests cover the worked example of the 2022 standard and the
boundaries of each criterion (exactly 12%, 200 mL and 10%). They also
check that kappa and its confidence interval match `psych::cohen.kappa`.

## References

- Pellegrino R, et al. Interpretative strategies for lung function
  tests. *Eur Respir J* 2005;26:948–968.
  <doi:10.1183/09031936.05.00035205>
- Stanojevic S, et al. ERS/ATS technical standard on interpretive
  strategies for routine lung function tests. *Eur Respir J*
  2022;60:2101499. <doi:10.1183/13993003.01499-2021>

## Licence

MIT © 2026 Andrea Perri
