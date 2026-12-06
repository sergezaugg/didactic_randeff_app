# ---------------------------
# Description : tests
# Author : Serge Zaugg
# testthat::test_dir("tests")
# ---------------------------

#--------------------------
# prepare test session
library(shiny)
library(bslib)
library(dplyr)
library(purrr)
library(tibble)
library(ggplot2)
library(metafor)
source("../src/utils_sim.R")

val_alpha <- 0.05
val_true_effect <- 0.5
val_true_sd <- 1.0
val_n_per_group <- 30
val_m_studies <- 200
par_a <- list(x=0 ,n=val_n_per_group ,b0=0, sd_res0 = val_true_sd)
par_b <- list(x=1 ,n=val_n_per_group ,b0=0+val_true_effect, sd_res0 = val_true_sd)

df_all <- combine_dfs_lin(par_a, par_b)
model_result <- fit_and_prep_mod_summary(data = df_all, i = 0)

#--------------------------
# perform tests 

test_that("Generate a dataset", {
  
  expect_equal(
    object = dim(df_all)[1], 
    expected = val_n_per_group*2)
  
})


test_that("Run lm() fitting", {
  expect_equal(
    object = dim(model_result), 
    expected = c(2,7))
  
  expect_equal(
    object = names(model_result), 
    expected = c("iter", "term", "estimate", "se_value", "conf_lo", "conf_up", "p_value")
    )
  
})








