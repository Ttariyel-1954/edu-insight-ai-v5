# ==============================================================================
# CALENDAR ASSISTANT AGENT - Smart Calendar Management
# ==============================================================================

#' Add Event to Calendar
#' @param title Event title
#' @param description Event description
#' @param date Event date
#' @param time Event time
add_calendar_event <- function(title, description = "", date, time = "10:00") {
  
  cat("📅 Adding event to calendar...\n")
  
  db <- get_db_connection()
  
  # Parse datetime
  datetime_str <- paste(date, time)
  
  # Insert
  query <- sprintf("
    INSERT INTO calendar_events (title, description, event_date, event_time, created_at)
    VALUES ('%s', '%s', '%s', '%s', '%s')
  ",
    title,
    description,
    date,
    time,
    Sys.time()
  )
  
  tryCatch({
    dbExecute(db, query)
    cat("✅ Event added!\n")
    cat("📌", title, "-", datetime_str, "\n")
  }, error = function(e) {
    cat("❌ Error:", e$message, "\n")
  })
  
  dbDisconnect(db)
  
  return(list(
    success = TRUE,
    title = title,
    datetime = datetime_str
  ))
}

#' Smart Event Extraction from Text
#' @param text Natural language text
extract_event_from_text <- function(text) {
  
  cat("🔍 Extracting event from text...\n")
  
  prompt <- sprintf('
Bu mətndən tədbir məlumatını çıxart:

"%s"

JSON formatında cavab ver:
{
  "title": "tədbir adı",
  "description": "təsvir",
  "date": "YYYY-MM-DD",
  "time": "HH:MM",
  "location": "yer (varsa)",
  "participants": ["iştirakçı1", "iştirakçı2"]
}

Əgər tarix qeyd olunmayıbsa, bugündən 1 gün sonra götür.
', text)
  
  response <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən event extraction ekspertisin. Yalnız JSON cavab ver.",
    temperature = 0.3,
    max_tokens = 500
  )
  
  # Parse JSON
  event <- tryCatch({
    jsonlite::fromJSON(response)
  }, error = function(e) {
    list(
      title = "Yeni tədbir",
      date = as.character(Sys.Date() + 1),
      time = "10:00"
    )
  })
  
  cat("✅ Event extracted!\n")
  cat("📌", event$title, "\n")
  
  return(event)
}

#' Auto-schedule Events
#' @param events List of events to schedule
auto_schedule_events <- function(events) {
  
  cat("🤖 Auto-scheduling events...\n")
  
  for (event in events) {
    # Extract if text
    if (is.character(event)) {
      event <- extract_event_from_text(event)
    }
    
    # Add to calendar
    add_calendar_event(
      title = event$title,
      description = event$description %||% "",
      date = event$date,
      time = event$time %||% "10:00"
    )
  }
  
  cat("✅ All events scheduled!\n")
}

cat("✅ Calendar Assistant Agent loaded!\n")
