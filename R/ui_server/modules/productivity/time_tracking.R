# ==============================================================================
# PRODUCTIVITY & TIME TRACKING MODULE
# ==============================================================================

library(DBI)
library(RSQLite)
library(lubridate)
library(dplyr)

#' Start time tracking
start_activity <- function(activity, category = "work", project = NULL,
                          db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO time_tracking (activity, category, project, start_time) 
     VALUES (?, ?, ?, ?)",
    params = list(activity, category, project, Sys.time())
  )
  
  dbDisconnect(con)
  
  message(sprintf("⏱️ Started: %s", activity))
}

#' Stop time tracking
stop_activity <- function(activity_id = NULL, 
                         db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  # If no ID provided, get most recent uncompleted
  if (is.null(activity_id)) {
    recent <- dbGetQuery(con, "
      SELECT id, start_time FROM time_tracking 
      WHERE end_time IS NULL 
      ORDER BY start_time DESC 
      LIMIT 1
    ")
    
    if (nrow(recent) == 0) {
      dbDisconnect(con)
      stop("No active activity found")
    }
    
    activity_id <- recent$id
    start_time <- as.POSIXct(recent$start_time)
  } else {
    start_time <- as.POSIXct(dbGetQuery(con, 
      sprintf("SELECT start_time FROM time_tracking WHERE id = %d", activity_id))$start_time)
  }
  
  end_time <- Sys.time()
  duration <- as.numeric(difftime(end_time, start_time, units = "mins"))
  
  dbExecute(con,
    "UPDATE time_tracking SET end_time = ?, duration = ? WHERE id = ?",
    params = list(end_time, duration, activity_id)
  )
  
  dbDisconnect(con)
  
  message(sprintf("⏹️ Stopped. Duration: %.1f minutes", duration))
}

#' Get today's time summary
get_todays_time_summary <- function(db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- "
    SELECT 
      category,
      COUNT(*) as sessions,
      SUM(duration) as total_minutes
    FROM time_tracking
    WHERE DATE(start_time) = DATE('now')
      AND duration IS NOT NULL
    GROUP BY category
  "
  
  summary <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  if (nrow(summary) > 0) {
    summary$total_hours <- round(summary$total_minutes / 60, 2)
  }
  
  return(summary)
}

#' Get weekly productivity stats
get_weekly_productivity <- function(db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- "
    SELECT 
      DATE(start_time) as date,
      category,
      SUM(duration) as total_minutes
    FROM time_tracking
    WHERE start_time >= DATE('now', '-7 days')
      AND duration IS NOT NULL
    GROUP BY DATE(start_time), category
    ORDER BY date DESC
  "
  
  stats <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  if (nrow(stats) > 0) {
    stats$total_hours <- round(stats$total_minutes / 60, 2)
  }
  
  return(stats)
}

# ─────────────────────────────────────────────────────────────────────────────
# HABIT TRACKING
# ─────────────────────────────────────────────────────────────────────────────

#' Create habit
create_habit <- function(habit_name, target_frequency = "daily", target_count = 1,
                        db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO habits (habit_name, target_frequency, target_count) 
     VALUES (?, ?, ?)",
    params = list(habit_name, target_frequency, target_count)
  )
  
  dbDisconnect(con)
  message(sprintf("✅ Habit created: %s", habit_name))
}

#' Log habit completion
log_habit <- function(habit_id, notes = "",
                     db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO habit_logs (habit_id, completed_at, notes) 
     VALUES (?, ?, ?)",
    params = list(habit_id, Sys.time(), notes)
  )
  
  dbDisconnect(con)
  message("✅ Habit logged!")
}

#' Get habit streak
get_habit_streak <- function(habit_id, db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  # Get habit details
  habit <- dbGetQuery(con, sprintf("SELECT * FROM habits WHERE id = %d", habit_id))
  
  if (nrow(habit) == 0) {
    dbDisconnect(con)
    stop("Habit not found")
  }
  
  # Get logs
  logs <- dbGetQuery(con, sprintf("
    SELECT DATE(completed_at) as date, COUNT(*) as count
    FROM habit_logs
    WHERE habit_id = %d
    GROUP BY DATE(completed_at)
    ORDER BY date DESC
  ", habit_id))
  
  dbDisconnect(con)
  
  # Calculate streak
  if (nrow(logs) == 0) {
    return(list(habit_name = habit$habit_name, current_streak = 0, total_days = 0))
  }
  
  # Check consecutive days
  current_streak <- 0
  for (i in 1:nrow(logs)) {
    expected_date <- Sys.Date() - (i - 1)
    if (logs$date[i] == as.character(expected_date)) {
      current_streak <- current_streak + 1
    } else {
      break
    }
  }
  
  list(
    habit_name = habit$habit_name,
    current_streak = current_streak,
    total_days = nrow(logs),
    completion_rate = round((nrow(logs) / as.numeric(Sys.Date() - as.Date(habit$created_at))) * 100, 1)
  )
}

