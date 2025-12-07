# ==============================================================================
# EMAIL REPORT AGENT - Automated Email Reports
# ==============================================================================

library(gmailr)

#' Send Email Report
#' @param to Recipient email
#' @param subject Email subject
#' @param body Email body (HTML)
#' @param attachments File paths to attach
send_email_report <- function(to, 
                              subject,
                              body,
                              attachments = NULL) {
  
  cat("📧 Preparing email report...\n")
  cat("  To:", to, "\n")
  cat("  Subject:", subject, "\n")
  
  tryCatch({
    # Create email
    email <- gm_mime() %>%
      gm_to(to) %>%
      gm_from(Sys.getenv("GMAIL_ADDRESS")) %>%
      gm_subject(subject) %>%
      gm_html_body(body)
    
    # Add attachments
    if (!is.null(attachments)) {
      for (file in attachments) {
        if (file.exists(file)) {
          email <- email %>% gm_attach_file(file)
          cat("  Attached:", file, "\n")
        }
      }
    }
    
    # Send
    gm_send_message(email)
    
    cat("✅ Email sent successfully!\n")
    return(list(success = TRUE))
    
  }, error = function(e) {
    cat("❌ Failed to send email:", e$message, "\n")
    return(list(success = FALSE, error = e$message))
  })
}

#' Send Daily Summary Email
send_daily_summary <- function(to) {
  
  cat("📊 Generating daily summary...\n")
  
  # Get database stats
  db <- dbConnect(SQLite(), "data/databases/edu_insight.db")
  
  # Count records
  stats <- list()
  stats$assessments <- dbGetQuery(db, "SELECT COUNT(*) as n FROM assessments")$n
  stats$students <- 150  # Placeholder
  stats$schools <- 22
  
  dbDisconnect(db)
  
  # Create HTML body
  body <- sprintf('
<html>
<head>
    <style>
        body { font-family: Arial; }
        .header { background: linear-gradient(135deg, #667eea, #764ba2); 
                 color: white; padding: 20px; border-radius: 10px; }
        .stat { background: #f5f7fa; padding: 15px; margin: 10px 0; border-radius: 8px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>📊 EDU-INSIGHT AI - Günlük Xülasə</h1>
        <p>%s</p>
    </div>
    
    <div class="stat">
        <strong>Qiymətləndirmələr:</strong> %d
    </div>
    
    <div class="stat">
        <strong>Tələbələr:</strong> %d
    </div>
    
    <div class="stat">
        <strong>Məktəblər:</strong> %d
    </div>
    
    <p>Bu xülasə avtomatik olaraq EDU-INSIGHT AI tərəfindən göndərilib.</p>
</body>
</html>
', 
    format(Sys.Date(), "%d.%m.%Y"),
    stats$assessments,
    stats$students,
    stats$schools
  )
  
  # Send email
  send_email_report(
    to = to,
    subject = paste("EDU-INSIGHT AI - Günlük Xülasə", format(Sys.Date(), "%d.%m.%Y")),
    body = body
  )
}
