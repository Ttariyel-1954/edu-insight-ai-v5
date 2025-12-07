# ==============================================================================
# Telegram Integration Module - Minimal Version
# ==============================================================================

setup_telegram_bot <- function() {
  bot_token <- Sys.getenv("TELEGRAM_BOT_TOKEN")
  if (bot_token == "") {
    message("TELEGRAM_BOT_TOKEN not found in .Renviron")
    return(FALSE)
  }
  return(TRUE)
}

get_telegram_updates <- function() {
  return(data.frame(
    chat_id = character(),
    text = character(),
    date = character(),
    stringsAsFactors = FALSE
  ))
}

send_telegram_message <- function(text, chat_id = NULL) {
  if (is.null(chat_id)) {
    chat_id <- Sys.getenv("TELEGRAM_CHAT_ID")
  }
  
  bot_token <- Sys.getenv("TELEGRAM_BOT_TOKEN")
  
  if (bot_token == "" || chat_id == "") {
    message("Telegram: Missing credentials")
    return(FALSE)
  }
  
  tryCatch({
    library(httr)
    url <- paste0("https://api.telegram.org/bot", bot_token, "/sendMessage")
    response <- POST(url, body = list(chat_id = chat_id, text = text), encode = "json")
    return(status_code(response) == 200)
  }, error = function(e) {
    warning("Telegram error: ", e$message)
    return(FALSE)
  })
}

send_daily_summary_telegram <- function() {
  summary_text <- paste0(
    "📊 EDU-INSIGHT AI - Günlük Xülasə\n",
    "📅 ", format(Sys.Date(), "%d.%m.%Y"), "\n\n",
    "✅ Sistem aktiv\n",
    "🤖 Dashboard işləyir"
  )
  
  send_telegram_message(summary_text)
}
