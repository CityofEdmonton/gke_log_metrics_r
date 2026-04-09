#' @title Simple in-process metrics collector and Prometheus exporter
#' @import R6
#' @export
Metrics <- R6::R6Class(
  "Metrics",
  public = list(
    counters = list(),
    gauges = list(),
    histograms = list(),
    
    #' @description Increment a counter
    #' @param name Name of the counter
    #' @param value Amount to increment (integer)
    increment = function(name, value = 1) {
      value <- as.integer(value)
      if (is.null(self$counters[[name]])) {
        self$counters[[name]] <- value
      } else {
        self$counters[[name]] <- self$counters[[name]] + value
      }
      invisible(self)
    },
    
    #' @description Set a gauge
    #' @param name Name of the gauge
    #' @param value Gauge value (numeric)
    set_gauge = function(name, value) {
      self$gauges[[name]] <- as.numeric(value)
      invisible(self)
    },
    
    #' @description Record value in a histogram
    #' @param name Name of the histogram
    #' @param value Value to record
    record_histogram = function(name, value) {
      if (is.null(self$histograms[[name]])) {
        self$histograms[[name]] <- numeric()
      }
      self$histograms[[name]] <- c(self$histograms[[name]], as.numeric(value))
      invisible(self)
    },
    
    #' @description Export collected metrics to Prometheus text format
    #' @return Character string containing Prometheus metrics
    to_prometheus = function() {
      lines <- character()
      
      for (name in names(self$counters)) {
        lines <- c(lines, paste0("# HELP ", name, " Counter metric"))
        lines <- c(lines, paste0("# TYPE ", name, " counter"))
        lines <- c(lines, paste(name, self$counters[[name]]))
      }
      
      for (name in names(self$gauges)) {
        lines <- c(lines, paste0("# HELP ", name, " Gauge metric"))
        lines <- c(lines, paste0("# TYPE ", name, " gauge"))
        lines <- c(lines, paste(name, self$gauges[[name]]))
      }
      
      for (name in names(self$histograms)) {
        vals <- self$histograms[[name]]
        if (length(vals) > 0) {
          lines <- c(lines, paste0("# HELP ", name, " Histogram metric"))
          lines <- c(lines, paste0("# TYPE ", name, " histogram"))
          lines <- c(lines, paste0(name, "_count ", length(vals)))
          lines <- c(lines, paste0(name, "_sum ", sum(vals)))
        }
      }
      
      paste(lines, collapse = "\n")
    }
  )
)

#' Global instance mimicking Python's `metrics = Metrics()`
#' @export
metrics <- Metrics$new()
