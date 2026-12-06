# ---------------------------
# Description : startup smoke test
# Author : Serge Zaugg
# shinytest2
# testthat
# testthat::test_dir("tests")
# testthat::test_file("tests/test-app-startup.R")
# ---------------------------

testthat::test_that("Shiny app starts successfully", {
  
  app <- shinytest2::AppDriver$new(
    app_dir = testthat::test_path(".."),
    name = "startup",
    load_timeout = 30000
  )
  
  on.exit(app$stop(), add = TRUE)
  
  expect_s3_class(app, "AppDriver")
})
