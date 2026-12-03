test_that("worked example of the 2022 standard gives 12% of predicted", {
  ch <- bdr_change(2.0, 2.4, 3.32)
  expect_equal(ch$change_l, 0.4)
  expect_equal(round(ch$pct_predicted, 1), 12.0)
  expect_equal(ch$pct_baseline, 20)
  expect_true(bdr_positive(2.0, 2.4, 3.32, "ers2022"))
})

test_that("2005 criterion needs both 12% and 200 mL, boundaries included", {
  expect_true(bdr_positive(1.0, 1.2, criterion = "ats2005")) # 20%, 200 mL exactly
  expect_false(bdr_positive(1.0, 1.15, criterion = "ats2005")) # 15%, 150 mL
  expect_true(bdr_positive(1.0, 1.15, criterion = "ats2005", min_change_l = 0))
  expect_true(bdr_positive(2.5, 2.8, criterion = "ats2005")) # exactly 12%, 300 mL
  expect_false(bdr_positive(2.5, 2.79, criterion = "ats2005")) # 11.6%
})

test_that("2022 criterion is strictly greater than 10% of predicted", {
  expect_false(bdr_positive(2.0, 2.3, 3.0, "ers2022")) # exactly 10%
  expect_true(bdr_positive(2.0, 2.31, 3.0, "ers2022"))
  expect_error(bdr_positive(2, 2.4, criterion = "ers2022"), "predicted")
})

test_that("missing values propagate and bad inputs are rejected", {
  expect_equal(bdr_positive(c(1, NA), c(1.3, 1.3), c(2, 2), "ers2022"), c(TRUE, NA))
  expect_error(bdr_change(1500, 1800), "mL")
  expect_error(bdr_change(c(1, 2), 1.5), "same length")
  expect_error(bdr_change(-1, 1), "positive")
})

test_that("classification of a cohort, with and without FVC", {
  d <- data.frame(fev1_pre = c(2.0, 1.0, 2.0, 2.0), fev1_post = c(2.4, 1.15, 2.1, 1.9),
                  fev1_pred = c(3.32, 1.2, 2.0, 2.0),
                  fvc_pre = c(2.5, 1.3, 2.4, 2.4), fvc_post = c(2.6, 1.4, 2.8, 2.3),
                  fvc_pred = c(3.8, 1.5, 2.6, 2.6))
  r <- bdr_classify(d)
  expect_equal(as.character(r$bdr_category), c("positive both", "2022 only", "negative both", "negative both"))
  expect_equal(r$decrease, c(FALSE, FALSE, FALSE, TRUE))
  r2 <- bdr_classify(d, fvc_pre = "fvc_pre", fvc_post = "fvc_post", fvc_pred = "fvc_pred")
  expect_equal(as.character(r2$bdr_category)[3], "positive both") # FVC +400 mL, +16.7%, 15.4% pred
  expect_error(bdr_classify(d, fvc_pre = "fvc_pre"), "all three")
  expect_error(bdr_classify(d, fev1_pre = "nope"), "nope")
})

test_that("FEV1 positive is enough even if FVC is missing", {
  d <- data.frame(fev1_pre = 2, fev1_post = 2.5, fev1_pred = 2.5,
                  fvc_pre = NA_real_, fvc_post = NA_real_, fvc_pred = NA_real_)
  r <- bdr_classify(d, fvc_pre = "fvc_pre", fvc_post = "fvc_post", fvc_pred = "fvc_pred")
  expect_true(r$bdr_2005)
  expect_true(r$bdr_2022)
})

test_that("simulated data set is usable", {
  r <- bdr_classify(bdr_sim, fvc_pre = "fvc_pre", fvc_post = "fvc_post", fvc_pred = "fvc_pred")
  expect_equal(nrow(r), 500)
  expect_true(all(levels(r$bdr_category) %in% unique(as.character(r$bdr_category))))
})
