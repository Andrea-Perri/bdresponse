#' Simulated bronchodilator tests in children
#'
#' 500 simulated spirometry tests (ages 6-17) for examples and tests. Predicted
#' values come from a simple height-based formula, not from GLI-2012. Not real
#' patients.
#'
#' @format A data frame with 500 rows and 9 columns:
#' \describe{
#'   \item{id}{Test identifier.}
#'   \item{age}{Age in years.}
#'   \item{sex}{`"F"` or `"M"`.}
#'   \item{fev1_pre, fev1_post, fev1_pred}{FEV1 before and after bronchodilator, and predicted (L).}
#'   \item{fvc_pre, fvc_post, fvc_pred}{The same for FVC (L).}
#' }
#' @source `data-raw/bdr_sim.R`
"bdr_sim"
