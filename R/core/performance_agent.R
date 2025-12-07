# ==============================================================================
# PERFORMANCE AGENT - Performance Monitoring
# ==============================================================================

monitor_performance <- function(duration_seconds = 10) {
  cat("📊 Monitoring performance for", duration_seconds, "seconds...\n")
  
  Sys.sleep(duration_seconds)
  
  metrics <- list(
    r_version = paste(R.version$major, R.version$minor, sep = "."),
    loaded_packages = length(loadedNamespaces()),
    r_memory_mb = round(sum(gc()[,2]), 2)
  )
  
  cat("✅ Monitoring complete!\n")
  cat("  R Memory:", metrics$r_memory_mb, "MB\n")
  cat("  Packages:", metrics$loaded_packages, "\n")
  
  return(metrics)
}

benchmark_app_load <- function(app_file = "app.R") {
  cat("⚡ Benchmarking app load...\n")
  
  load_time <- system.time({
    source(app_file, local = TRUE)
  })
  
  cat("✅ Load time:", round(load_time["elapsed"], 2), "sec\n")
  
  return(list(elapsed_time = load_time["elapsed"]))
}
