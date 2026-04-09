test_that("Logger output format is valid", {
  cfg <- Config$new("nonexistent.conf")
  cfg$METRICS_ENABLED <- TRUE
  
  log <- get_logger(cfg)
  
  # Standard log check - capture.output for stdout tracking
  out_log <- capture.output({
    log$log("Test message", info=list(a=1), level="info")
  })
  expect_true(any(grepl("INFO.*Test message.*info=.*list\\(a = 1\\)", out_log)))
  
  # JSON metric checking
  out_json <- capture.output({
    log$metric("my_metric", value=1, message="Hello json")
  })
  
  parsed <- jsonlite::fromJSON(out_json[1])
  expect_equal(parsed$metric_name, "my_metric")
  expect_equal(parsed$metric_value, 1)
  expect_equal(parsed$app_name, "default_app")
  expect_equal(parsed$message, "Hello json")
})
