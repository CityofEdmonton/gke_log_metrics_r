test_that("Config parses properly", {
  # Default config
  sys_app_name <- Sys.getenv("APP_NAME")
  Sys.unsetenv("APP_NAME")
  cfg <- Config$new(config_file = "non_existent_file.txt")
  
  expect_equal(cfg$APP_NAME, "default_app")
  expect_equal(cfg$APP_TYPE, "default_type")
  expect_true(cfg$METRICS_ENABLED)
  expect_false(cfg$PROMETHEUS_ENABLED)
  
  if (nzchar(sys_app_name)) {
    Sys.setenv(APP_NAME = sys_app_name)
  }
})

test_that("Config validation works", {
  cfg <- Config$new()
  expect_silent(cfg$validate())
  
  cfg$APP_NAME <- ""
  expect_error(cfg$validate(), "APP_NAME must be set")
})
