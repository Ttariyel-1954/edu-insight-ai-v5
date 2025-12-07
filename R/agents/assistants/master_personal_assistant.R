# ==============================================================================
# MASTER PERSONAL ASSISTANT - Your AI Daily Helper
# ==============================================================================

# Load all assistant agents
source("R/agents/assistants/personal_assistant.R", encoding = "UTF-8")
source("R/agents/assistants/email_assistant.R", encoding = "UTF-8")
source("R/agents/assistants/calendar_assistant.R", encoding = "UTF-8")
source("R/agents/assistants/meeting_assistant.R", encoding = "UTF-8")
source("R/agents/assistants/research_assistant.R", encoding = "UTF-8")
source("R/agents/assistants/memory_assistant.R", encoding = "UTF-8")

#' Master Personal Assistant
#' @param task Task type
#' @param ... Additional parameters
personal_assistant <- function(task = "help", ...) {
  
  cat("\n")
  cat("╔═══════════════════════════════════════════════════════════════╗\n")
  cat("║          🤖 PERSONAL AI ASSISTANT v1.0                    ║\n")
  cat("╚═══════════════════════════════════════════════════════════════╝\n\n")
  
  result <- switch(task,
    # Daily Planning
    "plan" = generate_daily_plan(...),
    "prioritize" = prioritize_tasks(...),
    "suggest" = suggest_next_task(...),
    
    # Email
    "email_summary" = summarize_email(...),
    "email_reply" = generate_email_reply(...),
    "email_process" = process_inbox(...),
    
    # Calendar
    "calendar_add" = add_calendar_event(...),
    "calendar_extract" = extract_event_from_text(...),
    "calendar_schedule" = auto_schedule_events(...),
    
    # Meeting
    "meeting_agenda" = generate_meeting_agenda(...),
    "meeting_minutes" = generate_meeting_minutes(...),
    "meeting_time" = suggest_meeting_time(...),
    
    # Research
    "research_article" = generate_research_article(...),
    "research_review" = generate_literature_review(...),
    "research_proposal" = generate_research_proposal(...),
    
    # Memory
    "remember" = remember_info(...),
    "recall" = recall_info(...),
    "context" = retrieve_context(...),
    
    # Help
    "help" = show_assistant_help(),
    
    # Default
    cat("❓ Unknown task. Use: personal_assistant('help')\n")
  )
  
  return(invisible(result))
}

#' Show Help
show_assistant_help <- function() {
  cat("
🤖 PERSONAL AI ASSISTANT - Available Commands

📅 DAILY PLANNING:
  personal_assistant('plan')                    # Gündəlik iş planı
  personal_assistant('prioritize', tasks)       # Tapşırıqları prioritetləşdir
  personal_assistant('suggest', context)        # Növbəti tapşırıq təklif et

📧 EMAIL MANAGEMENT:
  personal_assistant('email_summary', text)     # Email xülasəsi
  personal_assistant('email_reply', text)       # Cavab yarat
  personal_assistant('email_process', emails)   # Inbox işlə

📆 CALENDAR:
  personal_assistant('calendar_add', ...)       # Tədbir əlavə et
  personal_assistant('calendar_extract', text)  # Mətndən tədbir çıxart
  personal_assistant('calendar_schedule', events) # Avtomatik schedule

📋 MEETING:
  personal_assistant('meeting_agenda', ...)     # İclas gündəmi
  personal_assistant('meeting_minutes', ...)    # Protokol yarat
  personal_assistant('meeting_time', ...)       # Optimal vaxt təklif et

📚 RESEARCH:
  personal_assistant('research_article', topic) # Məqalə yaz
  personal_assistant('research_review', topic)  # Literature review
  personal_assistant('research_proposal', ...)  # Research proposal

🧠 MEMORY:
  personal_assistant('remember', info)          # Məlumat yadda saxla
  personal_assistant('recall', keyword)         # Xatırla
  personal_assistant('context')                 # Keçmiş kontekst

💡 EXAMPLES:
  # Daily plan
  personal_assistant('plan', date = Sys.Date())
  
  # Email
  personal_assistant('email_summary', 'Email mətnini bura yapışdır')
  
  # Meeting
  personal_assistant('meeting_agenda', 
                    meeting_title = 'Q1 Review',
                    participants = c('Ali', 'Vəli'),
                    topics = c('Results', 'Plans'),
                    duration = 60)
  
  # Research
  personal_assistant('research_article', 
                    topic = 'AI in Education',
                    length = 'medium')

")
}

cat("✅ Master Personal Assistant loaded!\n")
cat("💡 Type: personal_assistant('help') for commands\n\n")
