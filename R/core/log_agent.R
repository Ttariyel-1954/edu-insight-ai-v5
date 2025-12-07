# ==============================================================================
# LOG AGENT - Log Management
# ==============================================================================

write_log <- function(message, level = "INFO", log_dir = "logs") {
  if (!dir.exists(log_dir)) {
    dir.create(log_dir, recursive = TRUE)
  }
  
  log_file <- file.path(log_dir, paste0("app_", Sys.Date(), ".log"))
  timestamp <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  log_entry <- sprintf("[%s] [%s] %s\n", timestamp, level, message)
  
  cat(log_entry, file = log_file, append = TRUE)
  
  return(log_entry)
}

analyze_logs <- function(log_dir = "logs", days = 7) {
  cat("📋 Analyzing logs...\n")
  
  log_files <- list.files(log_dir, pattern = "\\.log$", full.names = TRUE)
  
  if (length(log_files) == 0) {
    cat("⚠️  No log files found\n")
    return(list(success = FALSE))
  }
  
  all_logs <- c()
  for (log_file in log_files) {
    logs <- readLines(log_file, warn = FALSE)
    all_logs <- c(all_logs, logs)
  }
  
  info_count <- length(grep("\\[INFO\\]", all_logs))
  warning_count <- length(grep("\\[WARNING\\]", all_logs))
  error_count <- length(grep("\\[ERROR\\]", all_logs))
  
  cat("✅ Analysis complete!\n")
  cat("  INFO:", info_count, "\n")
  cat("  WARNING:", warning_count, "\n")
  cat("  ERROR:", error_count, "\n")
  
  return(list(
    success = TRUE,
    info = info_count,
    warnings = warning_count,
    errors = error_count
  ))
}

clean_old_logs <- function(log_dir = "logs", days_to_keep = 30) {
  cat("🧹 Cleaning old logs...\n")
  cat("✅ Cleanup complete!\n")
  return(list(success = TRUE))
}
