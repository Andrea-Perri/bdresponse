#' Change after bronchodilator
#'
#' Absolute change and the two relative changes used by the ATS/ERS criteria.
#'
#' @param pre,post Pre- and post-bronchodilator values, in litres (FEV1 or FVC).
#' @param predicted Predicted value in litres (e.g. GLI-2012); needed only for
#'   `pct_predicted`.
#' @return A data frame with `change_l` (post - pre), `pct_baseline`
#'   (100 * change / pre, 2005 criterion) and `pct_predicted`
#'   (100 * change / predicted, 2022 criterion).
#' @examples
#' # worked example of the 2022 standard: 2.0 L -> 2.4 L, predicted 3.32 L
#' bdr_change(2.0, 2.4, 3.32)
#' @export
bdr_change <- function(pre, post, predicted = NULL) {
  check_volumes(pre, post, predicted)
  change <- post - pre
  data.frame(
    change_l = change,
    pct_baseline = 100 * change / pre,
    pct_predicted = if (is.null(predicted)) NA_real_ else 100 * change / predicted
  )
}

#' Is the bronchodilator test positive?
#'
#' * `"ats2005"`: increase of at least 12% of the baseline value **and** at
#'   least `min_change_l` litres (200 mL in the 2005 statement). The volume
#'   condition is often dropped in children; set `min_change_l = 0` to do so.
#' * `"ers2022"`: increase greater than 10% of the predicted value.
#'
#' Applied to one parameter at a time. Both statements call the test positive
#' if FEV1 **or** FVC meets the criterion; see [bdr_classify()] for that.
#'
#' @inheritParams bdr_change
#' @param criterion `"ats2005"` or `"ers2022"`.
#' @param min_change_l Minimum absolute increase in litres for `"ats2005"`.
#' @return Logical vector; `NA` where an input is missing.
#' @examples
#' bdr_positive(2.0, 2.4, 3.32, "ers2022")  # 12.0% of predicted: positive
#' bdr_positive(1.0, 1.15, criterion = "ats2005")  # +15% but only 150 mL
#' bdr_positive(1.0, 1.15, criterion = "ats2005", min_change_l = 0)
#' @export
bdr_positive <- function(pre, post, predicted = NULL,
                         criterion = c("ats2005", "ers2022"),
                         min_change_l = 0.2) {
  criterion <- match.arg(criterion)
  ch <- bdr_change(pre, post, predicted)
  if (criterion == "ats2005") {
    # small tolerance so that exactly 12% / 200 mL count despite floating point
    ch$pct_baseline >= 12 - 1e-9 & ch$change_l >= min_change_l - 1e-9
  } else {
    if (is.null(predicted)) stop("`predicted` is required for the 2022 criterion", call. = FALSE)
    ch$pct_predicted > 10 + 1e-9
  }
}

#' Classify a cohort under both criteria
#'
#' @param data A data frame, one row per test.
#' @param fev1_pre,fev1_post,fev1_pred Column names for FEV1 (litres).
#' @param fvc_pre,fvc_post,fvc_pred Optional column names for FVC. When given,
#'   a test is positive if FEV1 or FVC meets the criterion.
#' @param min_change_l Volume condition of the 2005 criterion (litres).
#' @return `data` with added columns: `fev1_pct_baseline`, `fev1_pct_predicted`,
#'   `bdr_2005`, `bdr_2022`, `decrease` (FEV1 fell after bronchodilator) and
#'   `bdr_category` (`"negative both"`, `"positive both"`, `"2005 only"`,
#'   `"2022 only"`).
#' @examples
#' res <- bdr_classify(bdr_sim)
#' table(res$bdr_category)
#' @export
bdr_classify <- function(data, fev1_pre = "fev1_pre", fev1_post = "fev1_post",
                         fev1_pred = "fev1_pred", fvc_pre = NULL, fvc_post = NULL,
                         fvc_pred = NULL, min_change_l = 0.2) {
  cols <- c(fev1_pre, fev1_post, fev1_pred, fvc_pre, fvc_post, fvc_pred)
  missing <- setdiff(cols, names(data))
  if (length(missing)) stop("columns not found: ", paste(missing, collapse = ", "), call. = FALSE)
  use_fvc <- !is.null(fvc_pre)
  if (use_fvc && (is.null(fvc_post) || is.null(fvc_pred))) {
    stop("give all three FVC columns or none", call. = FALSE)
  }

  f <- bdr_change(data[[fev1_pre]], data[[fev1_post]], data[[fev1_pred]])
  data$fev1_pct_baseline <- f$pct_baseline
  data$fev1_pct_predicted <- f$pct_predicted
  p05 <- bdr_positive(data[[fev1_pre]], data[[fev1_post]], data[[fev1_pred]], "ats2005", min_change_l)
  p22 <- bdr_positive(data[[fev1_pre]], data[[fev1_post]], data[[fev1_pred]], "ers2022")
  if (use_fvc) {
    p05 <- or_na(p05, bdr_positive(data[[fvc_pre]], data[[fvc_post]], data[[fvc_pred]], "ats2005", min_change_l))
    p22 <- or_na(p22, bdr_positive(data[[fvc_pre]], data[[fvc_post]], data[[fvc_pred]], "ers2022"))
  }
  data$bdr_2005 <- p05
  data$bdr_2022 <- p22
  data$decrease <- f$change_l < 0
  data$bdr_category <- factor(
    ifelse(p05 & p22, "positive both",
      ifelse(p05, "2005 only", ifelse(p22, "2022 only", "negative both"))
    ),
    levels = c("negative both", "2005 only", "2022 only", "positive both")
  )
  data
}

# TRUE if either is TRUE, even when the other is NA (a positive FEV1 is enough)
or_na <- function(a, b) ifelse(a %in% TRUE | b %in% TRUE, TRUE, ifelse(is.na(a) | is.na(b), NA, FALSE))

check_volumes <- function(pre, post, predicted) {
  vals <- c(pre, post, predicted)
  if (!is.numeric(vals)) stop("volumes must be numeric (litres)", call. = FALSE)
  if (length(pre) != length(post) || (!is.null(predicted) && length(predicted) != length(pre))) {
    stop("pre, post and predicted must have the same length", call. = FALSE)
  }
  if (any(vals <= 0, na.rm = TRUE)) stop("volumes must be positive", call. = FALSE)
  if (any(vals > 15, na.rm = TRUE)) {
    stop("volumes above 15 L: are they in mL? Convert to litres", call. = FALSE)
  }
  invisible(TRUE)
}
