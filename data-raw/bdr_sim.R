# Simulated paediatric bronchodilator tests used in examples and tests.
# Run from the package root: Rscript data-raw/bdr_sim.R
set.seed(2025)
n <- 500
age <- round(runif(n, 6, 17.9), 1)
sex <- sample(c("F", "M"), n, replace = TRUE)
height <- 115 + 6 * (age - 6) + ifelse(sex == "M", 3, 0) + rnorm(n, 0, 6)
fev1_pred <- round(1.8 * (height / 140)^2.7 * ifelse(sex == "M", 1.05, 1), 2) # rough power law, not GLI
fvc_pred <- round(fev1_pred * 1.15, 2)
obstruction <- pmin(pmax(rnorm(n, 0.88, 0.14), 0.4), 1.2) # baseline as fraction of predicted
fev1_pre <- round(fev1_pred * obstruction, 2)
fvc_pre <- round(fvc_pred * pmin(obstruction + 0.06, 1.25), 2)
# larger responses in more obstructed children, a few decreases
resp <- pmax(rnorm(n, 0.06 + 0.25 * (1 - obstruction), 0.06), -0.05)
fev1_post <- round(fev1_pre * (1 + resp), 2)
fvc_post <- round(fvc_pre * (1 + resp / 2 + rnorm(n, 0, 0.02)), 2)
bdr_sim <- data.frame(
  id = sprintf("S%03d", seq_len(n)), age, sex,
  fev1_pre, fev1_post, fev1_pred, fvc_pre, fvc_post, fvc_pred
)
save(bdr_sim, file = "data/bdr_sim.rda", compress = "xz")
