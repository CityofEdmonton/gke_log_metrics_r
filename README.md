# gkelogmetrics

An R package that mimics the Python `gke_log_metrics` library, providing an integrated logger with normal logs, JSON metric logs, and Prometheus metrics.

## Features
- **Centralized logger**: Emits normal application logs based on log level.
- **Log-based metrics**: Emits structured JSON events specifically for metrics gathering (e.g. log-based metrics in GKE).
- **Internal Prometheus Exporter**: In-memory statistics accessible through Prometheus format text for scraping.
- **Environment & config-based**: Highly configurable via `.configs` file, OS environment variables, and defaults.

## Installation

Since the package is not on CRAN, you can install it from source:

```R
# using devtools or remotes
remotes::install_local("path/to/gke_log_metrics_r")

# Or within RStudio, open the gke_log_metrics_r project and click "Install and Restart"
```

## Configuration

The `Config` class will automatically load settings from:
1. OS Environment Variables
2. Variables passed as a `.configs` file or in your `.Renviron`

### Valid Variables
- `APP_NAME`: Your application's name. (Default: "default_app")
- `APP_TYPE`: Type of application. (Default: "default_type")
- `OWNER`: Owner ID or alias. (Default: "default_owner")
- `METRICS_ENABLED`: To suppress or emit JSON metric STDOUT logs. (Default: "true")
- `PROMETHEUS_ENABLED`: To collect or suppress Prometheus incrementing. (Default: "false")
- `LOG_LEVEL`: One of DEBUG, INFO, WARNING, ERROR, CRITICAL. (Default: "INFO")

## Usage & Examples

### 1. Basic Initialisation
```R
library(gkelogmetrics)

# Initialize standard config (loads overrides from environment & .configs file if exists)
cfg <- Config$new()

# Create logger
logger <- get_logger(cfg)
```

### 2. Standard Logging
Standard log output obeys the `LOG_LEVEL` environment variable. Messages under the threshold will be silenced.

```R
# Level is set to INFO by default, so this will print:
logger$log("User successfully signed in", info=list(user_id=1235), level="INFO")

# This will be silenced out:
logger$log("Checking buffer health", level="DEBUG")

# Adding extra data context
logger$log("Failed to parse request data", level="ERROR", extra=list(status=500))
```

### 3. Log-Based JSON Metrics
Outputting metrics structurally over STDOUT. Requires `METRICS_ENABLED=TRUE`.

```R
cfg$METRICS_ENABLED <- TRUE  # ensure this is on
logger <- get_logger(cfg)

# Emit a raw metric over JSON
# Emits STDOUT in JSON format such as: {"info": {"batch": "A"}, "metric_name": "task_processed", "metric_value": 1, ... }
logger$json_metric("task_processed", value=1.0, info=list(batch="A"))
```

### 4. Prometheus Metrics Collection
If `PROMETHEUS_ENABLED=TRUE`, metrics data will be collected in memory globally under the exported `metrics` class instance.

```R
cfg$PROMETHEUS_ENABLED <- TRUE
logger <- get_logger(cfg)

# The 'metric' API unified wrapper - increments Prometheus AND emits a JSON metric
logger$metric("page_views", value=10, labels=list(route="/home"))

# You can also manually interface with Prometheus metrics alone
metrics$increment("errors_raised", value=1)
metrics$set_gauge("memory_usage_mb", value=256)
metrics$record_histogram("response_time_ms", value=102)

# Output Prometheus metrics plain-text suitable for scraping
cat(logger$metrics_to_prometheus())
```

## Testing

Unit testing happens using `testthat`. To run all unit tests simply load devtools package while at the root of the repo:

```R
Rscript -e "library(testthat); test_local()"

```
