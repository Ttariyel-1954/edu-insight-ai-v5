# =====================================================
# EMAIL MODULE — OFFLINE-SAFE PLACEHOLDER
# =====================================================

# Gmail / Mail.ru / Email stats offline-safe

get_gmail_messages <- function(...) {
  cat("📧 get_gmail_messages() called, offline-safe placeholder\n")
  return(data.frame())
}

get_mailru_messages <- function(...) {
  cat("📧 get_mailru_messages() called, offline-safe placeholder\n")
  return(data.frame())
}

get_email_stats <- function(...) {
  cat("📧 get_email_stats() called, offline-safe placeholder\n")
  return(data.frame())
}

send_email <- function(...) {
  cat("📧 send_email() called, offline-safe placeholder\n")
  return("Email sending disabled")
}

email_assistant <- function(task_text) {
  cat("📧 email_assistant() called, offline-safe placeholder\n")
  return("Email assistant disabled")
}

cat("📧 Email module loaded (offline-safe). Gmail/Mail.ru optional.\n")
