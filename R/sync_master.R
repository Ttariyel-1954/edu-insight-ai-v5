# ==============================================================================
# Master Sync Module
# ==============================================================================

master_sync_all <- function() {
  start_time <- Sys.time()
  errors <- list()
  
  message("=== MASTER SYNC STARTED ===")
  
  # 1. Calendar sync
  tryCatch({
    message("Syncing calendar...")
    source("R/modules/calendar/calendar_integration.R", local = TRUE)
    sync_calendar_to_db()
    sync_todoist_to_db()
  }, error = function(e) {
    errors$calendar <- e$message
    warning("Calendar sync error: ", e$message)
  })
  
  # 2. GitHub sync
  tryCatch({
    message("Syncing GitHub...")
    source("R/github_integration.R", local = TRUE)
    repos <- get_user_repos("Ttariyel-1954")
    message("GitHub: ", nrow(repos), " repos")
  }, error = function(e) {
    errors$github <- e$message
    warning("GitHub sync error: ", e$message)
  })
  
  # 3. Files sync
  tryCatch({
    message("Syncing files...")
    source("R/modules/files/file_monitor.R", local = TRUE)
    index_local_files()
  }, error = function(e) {
    errors$files <- e$message
    warning("Files sync error: ", e$message)
  })
  
  # 4. Telegram notification
  tryCatch({
    source("R/modules/communication/telegram_integration.R", local = TRUE)
    if (setup_telegram_bot()) {
      duration <- round(as.numeric(difftime(Sys.time(), start_time, units = "secs")), 1)
      msg <- paste0(
        "🔄 Master Sync Tamamlandı\n",
        "⏱ ", duration, " saniyə\n",
        "📊 ", length(errors), " xəta"
      )
      send_telegram_message(msg)
    }
  }, error = function(e) {
    warning("Telegram notification error: ", e$message)
  })
  
  end_time <- Sys.time()
  duration <- difftime(end_time, start_time, units = "secs")
  
  message("=== MASTER SYNC COMPLETED ===")
  message("Duration: ", round(duration, 1), " seconds")
  message("Errors: ", length(errors))
  
  return(list(
    success = length(errors) == 0,
    duration = duration,
    errors = errors,
    timestamp = Sys.time()
  ))
}
