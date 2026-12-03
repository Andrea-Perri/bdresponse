test_that("kappa matches a hand-computed example", {
  # 2x2: 40 both negative, 10 only a, 5 only b, 45 both positive
  a <- c(rep(FALSE, 40), rep(TRUE, 10), rep(FALSE, 5), rep(TRUE, 45))
  b <- c(rep(FALSE, 40), rep(FALSE, 10), rep(TRUE, 5), rep(TRUE, 45))
  res <- bdr_agreement(a, b)
  po <- 0.85
  pe <- 0.45 * 0.50 + 0.55 * 0.50
  expect_equal(res$observed, po)
  expect_equal(res$kappa, (po - pe) / (1 - pe))
  expect_equal(c(res$only_a, res$only_b), c(10, 5))
  expect_equal(res$mcnemar_p, stats::binom.test(10, 15)$p.value)
  expect_true(res$kappa_ci[1] < res$kappa && res$kappa < res$kappa_ci[2])
})

test_that("kappa standard error matches the Fleiss-Cohen-Everitt value", {
  # Fleiss (1981) example values recomputed independently
  tab <- matrix(c(88, 14, 10, 40), 2) / 152
  r <- rowSums(tab); k <- colSums(tab); po <- sum(diag(tab)); pe <- sum(r * k)
  kap <- (po - pe) / (1 - pe)
  v <- 0
  for (i in 1:2) for (j in 1:2) {
    v <- v + if (i == j) tab[i, i] * (1 - (r[i] + k[i]) * (1 - kap))^2 else
      (1 - kap)^2 * tab[i, j] * (k[i] + r[j])^2
  }
  se <- sqrt((v - (kap - pe * (1 - kap))^2) / (152 * (1 - pe)^2))
  a <- rep(c(FALSE, TRUE, FALSE, TRUE), c(88, 14, 10, 40))
  b <- rep(c(FALSE, FALSE, TRUE, TRUE), c(88, 14, 10, 40))
  res <- bdr_agreement(a, b)
  expect_equal(res$kappa, kap)
  expect_equal(diff(res$kappa_ci) / 2, stats::qnorm(0.975) * unname(se))
})

test_that("missing pairs are dropped and printing works", {
  res <- bdr_agreement(c(TRUE, FALSE, NA, TRUE), c(TRUE, FALSE, TRUE, NA))
  expect_equal(res$n, 2)
  expect_equal(res$kappa, 1)
  expect_equal(res$mcnemar_p, 1)
  expect_output(print(res), "Cohen's kappa: 1.000")
  expect_error(bdr_agreement(TRUE, c(TRUE, FALSE)), "same length")
})
