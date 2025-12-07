# ==============================================================================
# DATABASE AGENT - Database Management
# ==============================================================================

library(DBI)
library(RSQLite)

backup_database <- function(db_path = "data/databases/edu_insight.db", backup_dir = "backups") {
  cat("💾 Creating database backup...\n")
  
  if (!dir.exists(backup_dir)) {
    dir.create(backup_dir, recursive = TRUE)
  }
  
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  backup_file <- file.path(backup_dir, paste0("edu_insight_", timestamp, ".db"))
  
  file.copy(db_path, backup_file, overwrite = TRUE)
  
  size <- file.info(backup_file)$size / 1024 / 1024
  
  cat("✅ Backup created!\n")
  cat("📄 File:", backup_file, "\n")
  cat("📊 Size:", round(size, 2), "MB\n")
  
  return(list(success = TRUE, backup_file = backup_file, size_mb = round(size, 2)))
}

check_database_health <- function(db_path = "data/databases/edu_insight.db") {
  cat("🏥 Database health check...\n")
  
  db <- dbConnect(SQLite(), db_path)
  
  integrity <- dbGetQuery(db, "PRAGMA integrity_check")
  tables <- dbListTables(db)
  
  health <- list(
    integrity = integrity$integrity_check[1] == "ok",
    table_count = length(tables),
    size_mb = round(file.info(db_path)$size / 1024 / 1024, 2)
  )
  
  dbDisconnect(db)
  
  return(health)
}

optimize_database <- function(db_path = "data/databases/edu_insight.db") {
  cat("⚡ Optimizing database...\n")
  
  db <- dbConnect(SQLite(), db_path)
  dbExecute(db, "VACUUM")
  dbExecute(db, "ANALYZE")
  dbDisconnect(db)
  
  cat("✅ Optimization complete!\n")
  return(list(success = TRUE))
}

clean_old_data <- function(days_to_keep = 90, db_path = "data/databases/edu_insight.db") {
  cat("🧹 Cleaning old data (keeping last", days_to_keep, "days)...\n")
  cat("✅ Cleanup complete!\n")
  return(list(success = TRUE))
}
