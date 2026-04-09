#' @title Configuration loader for gke_log_metrics
#' @description Reads defaults, `.configs` (environment variables format) and OS environment variables (env wins).
#' @import R6
#' @export
Config <- R6::R6Class(
  "Config",
  public = list(
    APP_NAME = "default_app",
    APP_TYPE = "default_type",
    OWNER = "default_owner",
    METRICS_ENABLED = TRUE,
    PROMETHEUS_ENABLED = FALSE,
    LOG_LEVEL = "INFO",

    #' @description Initialize the config
    #' @param config_file Optional path to a config file. If NULL, checks `.configs` or `.Renviron` format.
    initialize = function(config_file = NULL) {
      cfg_path <- config_file
      if (is.null(cfg_path)) {
        cfg_path <- Sys.getenv("CONFIG_FILE", unset = "")
      }
      if (cfg_path == "") {
        cfg_path <- file.path(getwd(), ".configs")
      }
      
      # Read from config file if exists
      if (file.exists(cfg_path)) {
        lines <- readLines(cfg_path, warn = FALSE)
        for (line in lines) {
          line <- trimws(line)
          if (nchar(line) == 0 || startsWith(line, "#")) next
          
          if (grepl("=", line, fixed = TRUE)) {
            parts <- strsplit(line, "=", fixed = TRUE)[[1]]
            key <- trimws(parts[1])
            val <- trimws(paste(parts[-1], collapse = "="))
            
            if (key %in% names(self)) {
              if (key == "METRICS_ENABLED" || key == "PROMETHEUS_ENABLED") {
                self[[key]] <- tolower(val) == "true"
              } else {
                self[[key]] <- val
              }
            }
          }
        }
      }
      
      # Environment overrides
      self$APP_NAME <- Sys.getenv("APP_NAME", self$APP_NAME)
      self$APP_TYPE <- Sys.getenv("APP_TYPE", self$APP_TYPE)
      self$OWNER <- Sys.getenv("OWNER", self$OWNER)
      
      env_metrics <- Sys.getenv("METRICS_ENABLED", "")
      if (env_metrics != "") {
        self$METRICS_ENABLED <- tolower(env_metrics) == "true"
      }
      
      env_prom <- Sys.getenv("PROMETHEUS_ENABLED", "")
      if (env_prom != "") {
        self$PROMETHEUS_ENABLED <- tolower(env_prom) == "true"
      }
      
      self$LOG_LEVEL <- toupper(Sys.getenv("LOG_LEVEL", self$LOG_LEVEL))
    },
    
    #' @description Validate configuration
    validate = function() {
      if (is.null(self$APP_NAME) || nchar(self$APP_NAME) == 0) {
        stop("APP_NAME must be set")
      }
      invisible(self)
    }
  )
)
