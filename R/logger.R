#' @title Logger API
#' @description Normal logs + JSON metric logs + Prometheus integration
#' @import R6 jsonlite
#' @export
Logger <- R6::R6Class(
  "Logger",
  public = list(
    cfg = NULL,
    
    #' @description Initialize logger with Config
    #' @param cfg Config object
    initialize = function(cfg) {
      self$cfg <- cfg
    },
    
    #' @description Normal application log
    #' @param message Log message
    #' @param info Named list of info (optional)
    #' @param level Log level string (e.g. "info", "warning")
    #' @param extra Named list of extra context (optional)
    #' @param app_name Optional app name
    #' @param app_type Optional app type
    log = function(message, info = NULL, level = "info", extra = NULL, app_name = NULL, app_type = NULL) {
      # Basic mirror of Python's level checking behavior
      cfg_level <- self$cfg$LOG_LEVEL
      
      # Numeric log levels mapping to help filter
      levels_map <- list(DEBUG=10, INFO=20, WARNING=30, ERROR=40, CRITICAL=50)
      
      lvl_num <- levels_map[[toupper(level)]]
      if (is.null(lvl_num)) lvl_num <- 20
      cfg_lvl_num <- levels_map[[toupper(cfg_level)]]
      if (is.null(cfg_lvl_num)) cfg_lvl_num <- 20
      
      if (lvl_num >= cfg_lvl_num) {
        msg <- paste(Sys.time(), "-", toupper(level), "-", message)
        
        info_str <- if (!is.null(info)) deparse(info) else "NULL"
        
        if (!is.null(extra)) {
          extra_str <- deparse(extra)
          cat(sprintf("%s | extra=%s | info=%s\n", msg, paste(extra_str, collapse=" "), paste(info_str, collapse=" ")))
        } else {
          cat(sprintf("%s | info=%s\n", msg, paste(info_str, collapse=" ")))
        }
      }
      invisible(self)
    },
    
    #' @description Emit a log-based metric as JSON to STDOUT
    json_metric = function(name, value = 1.0, info = NULL, app_name = NULL, app_type = NULL, extra = NULL, message = NULL) {
      if (!isTRUE(self$cfg$METRICS_ENABLED)) return(invisible(self))
      
      entry <- list()
      entry$info <- if (is.null(info)) list() else info
      entry$app_name <- if (is.null(app_name)) self$cfg$APP_NAME else app_name
      entry$app_type <- if (is.null(app_type)) self$cfg$APP_TYPE else app_type
      entry$owner <- self$cfg$OWNER
      entry$metric_name <- as.character(name)
      entry$metric_value <- as.numeric(value)
      entry$event_type <- "metric"
      entry$timestamp <- format(Sys.time(), "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")
      
      if (!is.null(message)) entry$message <- as.character(message)
      
      if (!is.null(extra) && is.list(extra)) {
        for (k in names(extra)) {
          if (nchar(k) > 0 && !(k %in% names(entry))) {
            entry[[k]] <- extra[[k]]
          }
        }
      }
      
      cat(jsonlite::toJSON(entry, auto_unbox = TRUE), "\n", sep = "")
      invisible(self)
    },
    
    #' @description Update internal Prometheus-style metrics
    prometheus_metric = function(name, value = 1.0, labels = NULL) {
      metrics$increment(name, as.integer(value))
      invisible(self)
    },
    
    #' @description Unified metric API
    metric = function(name, value = 1.0, labels = NULL, message = NULL, info = NULL, extra = NULL, app_name = NULL, app_type = NULL) {
      if (isTRUE(self$cfg$PROMETHEUS_ENABLED)) {
        self$prometheus_metric(name, value, labels = labels)
      }
      
      if (isTRUE(self$cfg$METRICS_ENABLED)) {
        extra2 <- extra
        if (is.null(extra2)) extra2 <- list()
        if (!is.null(labels)) {
          if (is.null(extra2$labels)) extra2$labels <- labels
        }
        
        effective_app_name <- if (is.null(app_name)) self$cfg$APP_NAME else app_name
        effective_app_type <- if (is.null(app_type)) self$cfg$APP_TYPE else app_type
        
        self$json_metric(name, value, info = info, extra = extra2, app_name = effective_app_name, app_type = effective_app_type, message = message)
      }
      invisible(self)
    },
    
    #' @description Return Prometheus-style metrics dump
    metrics_to_prometheus = function() {
      return(metrics$to_prometheus())
    }
  )
)

#' @title Initialize and get logger
#' @description Validates config and returns an initialized Logger
#' @param cfg Config object
#' @export
get_logger <- function(cfg) {
  cfg$validate()
  Logger$new(cfg)
}
