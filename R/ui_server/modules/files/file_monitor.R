# ==============================================================================
# FILE SYSTEM MONITOR MODULE
# ==============================================================================

library(fs)
library(googledrive)
library(DBI)
library(RSQLite)
library(tools)

#' Index local files
index_local_files <- function(paths = c("~/Desktop", "~/Documents"),
                             db_path = "data/databases/edu_insight.db") {
  
  all_files <- list()
  
  for (path in paths) {
    
    if (!dir.exists(path)) next
    
    files <- dir_ls(path, recurse = TRUE, type = "file")
    
    if (length(files) == 0) next
    
    for (file in files) {
      
      file_info <- file.info(file)
      
      all_files[[length(all_files) + 1]] <- data.frame(
        file_name = basename(file),
        file_path = file,
        file_size = file_info$size,
        file_type = file_ext(file),
        last_modified = file_info$mtime,
        cloud_service = "local",
        stringsAsFactors = FALSE
      )
    }
  }
  
  if (length(all_files) == 0) {
    message("No files found")
    return(invisible(NULL))
  }
  
  files_df <- do.call(rbind, all_files)
  
  # Save to database
  con <- dbConnect(SQLite(), db_path)
  
  # Clear old local entries
  dbExecute(con, "DELETE FROM files_index WHERE cloud_service = 'local'")
  
  # Insert new
  dbWriteTable(con, "files_index", files_df, append = TRUE)
  
  dbDisconnect(con)
  
  message(sprintf("✅ %d local files indexed", nrow(files_df)))
}

#' Index Google Drive files
index_gdrive_files <- function(db_path = "data/databases/edu_insight.db") {
  
  # Authenticate
  drive_auth()
  
  # Get all files
  files <- drive_ls(recursive = TRUE)
  
  if (nrow(files) == 0) {
    message("No Google Drive files found")
    return(invisible(NULL))
  }
  
  files_df <- data.frame(
    file_name = files$name,
    file_path = paste0("gdrive://", files$id),
    file_size = as.numeric(files$drive_resource[[1]]$size),
    file_type = file_ext(files$name),
    last_modified = as.POSIXct(files$drive_resource[[1]]$modifiedTime),
    cloud_service = "gdrive",
    cloud_id = files$id,
    stringsAsFactors = FALSE
  )
  
  # Save to database
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con, "DELETE FROM files_index WHERE cloud_service = 'gdrive'")
  dbWriteTable(con, "files_index", files_df, append = TRUE)
  
  dbDisconnect(con)
  
  message(sprintf("✅ %d Google Drive files indexed", nrow(files_df)))
}

#' Search files
search_files <- function(keyword, db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- sprintf("
    SELECT * FROM files_index 
    WHERE file_name LIKE '%%%s%%'
    ORDER BY last_modified DESC
    LIMIT 100
  ", keyword)
  
  results <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  return(results)
}

#' Get recent files
get_recent_files <- function(days = 7, db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- sprintf("
    SELECT * FROM files_index 
    WHERE last_modified >= datetime('now', '-%d days')
    ORDER BY last_modified DESC
  ", days)
  
  results <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  return(results)
}

#' Get file statistics
get_file_stats <- function(db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  # Total files
  total <- dbGetQuery(con, "SELECT COUNT(*) as count FROM files_index")
  
  # By type
  by_type <- dbGetQuery(con, "
    SELECT file_type, COUNT(*) as count, SUM(file_size) as total_size
    FROM files_index
    GROUP BY file_type
    ORDER BY count DESC
  ")
  
  # By cloud service
  by_service <- dbGetQuery(con, "
    SELECT cloud_service, COUNT(*) as count
    FROM files_index
    GROUP BY cloud_service
  ")
  
  dbDisconnect(con)
  
  list(
    total_files = total$count,
    by_type = by_type,
    by_service = by_service
  )
}
