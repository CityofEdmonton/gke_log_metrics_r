test_that("Metrics logic works", {
  m <- Metrics$new()
  
  m$increment("test_counter", 1)
  expect_equal(m$counters[["test_counter"]], 1)
  m$increment("test_counter", 3)
  expect_equal(m$counters[["test_counter"]], 4)
  
  m$set_gauge("test_gauge", 2.5)
  expect_equal(m$gauges[["test_gauge"]], 2.5)
  
  m$record_histogram("test_hist", 1.2)
  m$record_histogram("test_hist", 2.3)
  expect_equal(length(m$histograms[["test_hist"]]), 2)
  
  out <- m$to_prometheus()
  expect_match(out, "# HELP test_counter Counter metric")
  expect_match(out, "test_counter 4")
  expect_match(out, "test_gauge 2.5")
  expect_match(out, "test_hist_sum 3.5")
  expect_match(out, "test_hist_count 2")
})
