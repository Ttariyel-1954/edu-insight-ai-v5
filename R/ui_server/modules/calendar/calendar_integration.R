# ==============================================================================
# CALENDAR INTEGRATION MODULE
# ==============================================================================

library(DBI)
library(RSQLite)

#' Get database connection
get_calendar_db <- function() {
  db_path <- "data/databases/edu_insight.db"
  if (!file.exists(db_path)) {
    dir.create(dirname(db_path), recursive = TRUE, showWarnings = FALSE)
  }
  dbConnect(RSQLite::SQLite(), db_path)
}

#' Initialize calendar tables
init_calendar_tables <- function() {
  db <- get_calendar_db()
  
  dbExecute(db, "
    CREATE TABLE IF NOT EXISTS calendar_events (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      description TEXT,
      event_date DATE NOT NULL,
      event_time TEXT,
      location TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  ")
  
  dbDisconnect(db)
}

#' Get calendar events
get_calendar_events <- function(from_date = Sys.Date(), to_date = Sys.Date() + 30) {
  init_calendar_tables()
  
  db <- get_calendar_db()
  
  query <- sprintf("
    SELECT * FROM calendar_events 
    WHERE event_date BETWEEN '%s' AND '%s'
    ORDER BY event_date, event_time
  ", from_date, to_date)
  
  events <- tryCatch({
    dbGetQuery(db, query)
  }, error = function(e) {
    data.frame(
      id = integer(),
      title = character(),
      event_date = as.Date(character()),
      event_time = character(),
      stringsAsFactors = FALSE
    )
  })
  
  dbDisconnect(db)
  return(events)
}

#' Add calendar event
add_calendar_event <- function(title, description = "", event_date, event_time = "10:00", location = "") {
  init_calendar_tables()
  
  db <- get_calendar_db()
  
  query <- sprintf("
    INSERT INTO calendar_events (title, description, event_date, event_time, location)
    VALUES ('%s', '%s', '%s', '%s', '%s')
  ",
    gsub("'", "''", title),
    gsub("'", "''", description),
    event_date,
    event_time,
    gsub("'", "''", location)
  )
  
  result <- tryCatch({
    dbExecute(db, query)
    cat("✅ Tədbir əlavə edildi:", title, "\n")
    TRUE
  }, error = function(e) {
    cat("❌ Xəta:", e$message, "\n")
    FALSE
  })
  
  dbDisconnect(db)
  return(result)
}

#' Delete calendar event
delete_calendar_event <- function(id) {
  db <- get_calendar_db()
  
  result <- tryCatch({
    dbExecute(db, sprintf("DELETE FROM calendar_events WHERE id = %d", id))
    TRUE
  }, error = function(e) {
    cat("❌ Xəta:", e$message, "\n")
    FALSE
  })
  
  dbDisconnect(db)
  return(result)
}

# Initialize on load
init_calendar_tables()

cat("✅ Calendar Integration Module loaded successfully\n")
