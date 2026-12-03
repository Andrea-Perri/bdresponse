#' Agreement between two binary classifications
#'
#' Cohen's kappa with its large-sample 95% confidence interval (Fleiss, Cohen
#' and Everitt 1969 standard error), McNemar's exact test on the discordant
#' pairs, and the reclassification table. Pairs with a missing value are
#' dropped.
#'
#' @param a,b Logical vectors (e.g. `bdr_2005` and `bdr_2022`).
#' @param labels Names of the two classifications, used in the table.
#' @param conf_level Confidence level for kappa.
#' @return An object of class `bdr_agreement`: a list with `table`, `n`,
#'   `observed` (proportion agreement), `kappa`, `kappa_ci`, `mcnemar_p`,
#'   `only_a`, `only_b` (counts positive under one classification only).
#' @examples
#' res <- bdr_classify(bdr_sim)
#' bdr_agreement(res$bdr_2005, res$bdr_2022)
#' @export
bdr_agreement <- function(a, b, labels = c("2005", "2022"), conf_level = 0.95) {
  if (length(a) != length(b)) stop("`a` and `b` must have the same length", call. = FALSE)
  ok <- !is.na(a) & !is.na(b)
  a <- as.logical(a[ok])
  b <- as.logical(b[ok])
  tab <- table(factor(a, c(FALSE, TRUE)), factor(b, c(FALSE, TRUE)), dnn = labels)
  n <- sum(tab)
  p <- tab / n
  po <- sum(diag(p))
  r <- rowSums(p)
  k <- colSums(p)
  pe <- sum(r * k)
  kappa <- (po - pe) / (1 - pe)
  # Fleiss, Cohen & Everitt (1969) asymptotic variance of kappa
  term1 <- sum(diag(p) * (1 - (r + k) * (1 - kappa))^2)
  term2 <- (1 - kappa)^2 * sum(p * outer(k, r, "+")^2 * (1 - diag(2)))
  term3 <- (kappa - pe * (1 - kappa))^2
  se <- sqrt(max(term1 + term2 - term3, 0) / (n * (1 - pe)^2))
  z <- stats::qnorm(1 - (1 - conf_level) / 2)
  only_a <- tab["TRUE", "FALSE"]
  only_b <- tab["FALSE", "TRUE"]
  disc <- only_a + only_b
  mcnemar_p <- if (disc == 0) 1 else stats::binom.test(only_a, disc)$p.value
  structure(
    list(table = tab, n = n, observed = po, kappa = kappa,
         kappa_ci = kappa + c(-1, 1) * z * se, mcnemar_p = mcnemar_p,
         only_a = unname(only_a), only_b = unname(only_b), labels = labels),
    class = "bdr_agreement"
  )
}

#' @export
print.bdr_agreement <- function(x, ...) {
  cat("Agreement between", x$labels[1], "and", x$labels[2], "(n =", x$n, ")\n\n")
  print(x$table)
  cat(sprintf("\nObserved agreement: %.1f%%\n", 100 * x$observed))
  cat(sprintf("Cohen's kappa: %.3f (95%% CI %.3f to %.3f)\n", x$kappa, x$kappa_ci[1], x$kappa_ci[2]))
  cat(sprintf("Positive only under %s: %d; only under %s: %d; McNemar exact p = %.3g\n",
              x$labels[1], x$only_a, x$labels[2], x$only_b, x$mcnemar_p))
  invisible(x)
}
