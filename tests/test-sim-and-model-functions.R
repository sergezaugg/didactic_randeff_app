# ---------------------------
# Description : Hierarchical model tests
# Author      : Serge Zaugg
# testthat::test_dir("tests")
# testthat::test_file("tests/test-sim-and-model-functions.R")
# ---------------------------

library(dplyr)
library(ggplot2)
library(lme4)
library(tibble)
source("../src/utils.R")

# ---------------------------
# Shared test parameters
# ---------------------------

test_par <- list(
  mu_a = 4,
  mu_b = 5,
  n_be_a = 20,
  n_be_b = 20,
  n_wi = 4,
  sd_be = 0.2,
  sd_wi = 0.8
)


# ---------------------------
# Helper functions
# ---------------------------

make_test_data <- function() {
  set.seed(123)
  generate_hierarchical_data(test_par)
}

make_test_lme <- function() {
  fit_random_effects_model(df = make_test_data())
}

make_test_lm <- function() {
  fit_simple_linear_model(df = make_test_data())
}

make_true_effect <- function() {
  test_par$mu_b - test_par$mu_a
}


# ==========================================================
# 1. DATA GENERATION
# ==========================================================

testthat::test_that("Data generation returns a data frame", {
  
  dat <- make_test_data()
  
  testthat::expect_s3_class(dat, "data.frame")
})


testthat::test_that("Data generation produces the expected number of observations", {
  
  dat <- make_test_data()
  
  expected_n <- (test_par$n_be_a + test_par$n_be_b) *
    test_par$n_wi
  
  testthat::expect_equal(nrow(dat), expected_n)
})


test_that("Generated data contain no missing values", {
  
  dat <- make_test_data()
  
  expect_false(anyNA(dat))
})


# ==========================================================
# 2. RANDOM EFFECTS MODEL (LME)
# ==========================================================

test_that("Random effects model returns a list", {
  
  lme_obj <- make_test_lme()
  
  expect_type(lme_obj, "list")
})


test_that("Random effects model returns fixed effects", {
  
  lme_obj <- make_test_lme()
  
  expect_s3_class(lme_obj$df_fixed, "data.frame")
  
  expect_true(all(c(
    "Term",
    "Estimate",
    "Std. Error",
    "ci_lower",
    "ci_upper"
  ) %in% names(lme_obj$df_fixed)))
})


test_that("Random effects model estimates the group effect", {
  
  lme_obj <- make_test_lme()
  
  effect <- lme_obj$df_fixed |>
    filter(Term == "groupB")
  
  expect_equal(nrow(effect), 1)
  
  expect_true(is.finite(effect$Estimate))
})


test_that("Random effects model returns valid confidence intervals", {
  
  lme_obj <- make_test_lme()
  
  effect <- lme_obj$df_fixed |>
    filter(Term == "groupB")
  
  expect_true(effect$ci_lower <= effect$Estimate)
  expect_true(effect$Estimate <= effect$ci_upper)
})


test_that("Random effects model returns valid variance components", {
  
  lme_obj <- make_test_lme()
  
  random <- lme_obj$df_random
  
  expect_s3_class(random, "data.frame")
  
  expect_true(all(c(
    "groups",
    "std_dev"
  ) %in% names(random)))
  
  expect_true(all(is.finite(random$std_dev)))
  expect_true(all(random$std_dev >= 0))
  
  expect_true("cluster" %in% random$groups)
  expect_true("Residual" %in% random$groups)
})


test_that("Random effects model returns a valid p-value", {
  
  lme_obj <- make_test_lme()
  
  expect_length(lme_obj$p_value, 1)
  
  expect_true(is.finite(lme_obj$p_value))
  expect_true(lme_obj$p_value >= 0)
  expect_true(lme_obj$p_value <= 1)
})


# ==========================================================
# 3. SIMPLE LINEAR MODEL (LM)
# ==========================================================

test_that("Simple linear model returns fixed effects", {
  
  lm_obj <- make_test_lm()
  
  expect_s3_class(lm_obj$df_fixed, "data.frame")
  
  expect_true("groupB" %in% lm_obj$df_fixed$Term)
})


test_that("Simple linear model returns valid confidence intervals", {
  
  lm_obj <- make_test_lm()
  
  effect <- lm_obj$df_fixed |>
    filter(Term == "groupB")
  
  expect_equal(nrow(effect), 1)
  
  expect_true(effect$ci_lower < effect$Estimate)
  expect_true(effect$Estimate < effect$ci_upper)
})


# ==========================================================
# 4. VISUALIZATION
# ==========================================================

test_that("Hierarchical data plot returns a ggplot object", {
  
  dat <- make_test_data()
  
  plot_obj <- plot_hierarchical_data(dat = dat)
  
  expect_s3_class(plot_obj, "ggplot")
})

test_that("Forest plot returns a ggplot object", {
  
  dat <- make_test_data()
  lm_obj <- fit_simple_linear_model(df = dat)
  lme_obj <- fit_random_effects_model(df = dat)
  
  p <- make_forest_plot(
    lm_obj = lm_obj,
    lme_obj = lme_obj,
    true_effect = make_true_effect
  )
  
  expect_s3_class(p, "ggplot")
})



