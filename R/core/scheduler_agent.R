# ==============================================================================
# SCHEDULER AGENT - Task Scheduling
# ==============================================================================

list_scheduled_tasks <- function() {
  cat("📋 Scheduled tasks:\n\n")
  
  tasks <- list(
    list(name = "Daily Backup", schedule = "0 2 * * *", 
         description = "Hər gün saat 02:00-da database backup"),
    list(name = "Weekly Report", schedule = "0 9 * * 1",
         description = "Hər bazar ertəsi saat 09:00-da hesabat"),
    list(name = "Monthly Cleanup", schedule = "0 3 1 * *",
         description = "Hər ayın 1-də təmizləmə")
  )
  
  for (i in seq_along(tasks)) {
    task <- tasks[[i]]
    cat(sprintf("  %d. %s (%s)\n", i, task$name, task$schedule))
    cat(sprintf("     %s\n\n", task$description))
  }
  
  return(tasks)
}
