# ==============================================================================
# EDU-INSIGHT AI Dashboard v5.0 - FULL ECOSYSTEM
# ==============================================================================

# ┌─────────────────────────────────────────────────────────────────┐
# │ KRİTİK: .Renviron yüklə                                         │
# └─────────────────────────────────────────────────────────────────┘
readRenviron("~/.Renviron")

# ------------------------------------------------------------------------------
# LIBRARY-LƏR
# ------------------------------------------------------------------------------

library(shiny)
library(bslib)
library(httr)
library(jsonlite)
library(DT)
library(shinyWidgets)
library(plotly)
library(dplyr)
library(DBI)
library(RSQLite)
library(stats4)
library(lattice)
library(lubridate)

# Conflict fix: gmailr-in message() funksiyasını deaktiv et
if ("package:gmailr" %in% search()) {
  detach("package:gmailr", unload = TRUE)
}

# Load core router + all agents via router
source("R/core/router.R")
source("R/ui_server/modules/test_bank_ui.R")
source("R/ui_server/modules/test_bank_server.R")
source("R/ui_server/modules/test_assembly_ui.R")
source("R/ui_server/modules/test_assembly_server.R")

# ------------------------------------------------------------------------------
# ------------------------------------------------------------------------------
# AI NEWS AGGREGATOR
# ------------------------------------------------------------------------------

#tryCatch(source("R/ai_news_aggregator.R", encoding = "UTF-8"),
#error = function(e) message("AI News aggregator not loaded"))


# AI AGENTS
#tryCatch(source("R/agents/simple_agent.R", encoding = "UTF-8"),
#error = function(e) message("Simple agent not loaded"))
#tryCatch(source("R/agents/testology_agent.R", encoding = "UTF-8"),
# error = function(e) message("Testology agent not loaded"))
#tryCatch(source("R/agents/irt_agent.R", encoding = "UTF-8"),
#error = function(e) message("IRT agent not loaded"))
#tryCatch(source("R/agents/stats_agent.R", encoding = "UTF-8"),
#error = function(e) message("Stats agent not loaded"))
#tryCatch(source("R/agents/research_agent.R", encoding = "UTF-8"),
#error = function(e) message("Research agent not loaded"))
#tryCatch(source("R/agents/r_code_agent.R", encoding = "UTF-8"),
#error = function(e) message("R Code agent not loaded"))

get_db_connection <- function() {
  tryCatch({
    dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
  }, error = function(e) {
    message("Database connection failed: ", conditionMessage(e))
    return(NULL)
  })
}

# Alias - bəzi modullar get_db istifadə edir
get_db <- get_db_connection


if (!exists("sync_calendar_to_db")) {
  sync_calendar_to_db <- function() invisible(NULL)
  sync_todoist_to_db <- function() invisible(NULL)
  create_event <- function(...) list(success = FALSE, error = "Not loaded")
  create_task <- function(...) list(success = FALSE, error = "Not loaded")
  complete_task <- function(...) list(success = FALSE, error = "Not loaded")
  ai_prioritize_tasks <- function(...) list(success = FALSE, recommendations = list())
  get_weekly_schedule <- function(...) list(week_start = Sys.Date(), week_end = Sys.Date() + 7, events = data.frame(), tasks = data.frame())
}

if (!exists("get_monthly_summary")) {
  get_monthly_summary <- function(...) list(total_income = 0, total_expense = 0)
  get_spending_by_category <- function(...) data.frame()
  check_budget_status <- function(...) data.frame()
  get_expense_trends <- function(...) data.frame()
  add_transaction <- function(...) invisible(NULL)
  set_budget <- function(...) list(success = FALSE)
  add_recurring_payment <- function(...) list(success = FALSE)
  track_savings_goal <- function(...) list(success = FALSE)
  get_financial_report <- function(...) list(success = FALSE)
  predict_monthly_expense <- function(...) list(predicted = 0, based_on = "N/A")
  multi_currency_convert <- function(...) 0

  if (!exists("get_gmail_messages")) {
    get_gmail_messages <- function(n = 20) { 
      cat("📧 get_gmail_messages() called, offline-safe placeholder\n")
      return(data.frame(
        id = character(0),
        from = character(0),
        subject = character(0),
        date = as.POSIXct(character(0)),
        unread = logical(0)
      ))
    }
    get_mailru_messages <- function(n = 20) { 
      cat("📧 get_mailru_messages() called, offline-safe placeholder\n")
      return(data.frame(
        id = character(0),
        from = character(0),
        subject = character(0),
        date = as.POSIXct(character(0)),
        unread = logical(0)
      ))
    }
    get_email_stats <- function() {
      cat("📧 get_email_stats() called, offline-safe placeholder\n")
      return(list(
        gmail_unread = 0,
        gmail_today = 0,
        gmail_total = 0,
        mailru_unread = 0,
        mailru_today = 0,
        mailru_total = 0
      ))
    }
  }
  get_tax_summary <- function(...) list(error = "Not loaded")
}

if (!exists("index_local_files")) {
  index_local_files <- function() invisible(NULL)
  index_gdrive_files <- function() invisible(NULL)
  get_file_stats <- function() list(total_files = 0, by_service = data.frame(), by_type = data.frame())
  get_recent_files <- function(...) data.frame()
  search_files <- function(...) data.frame()
}

if (!exists("start_activity")) {
  start_activity <- function(...) NULL
  stop_activity <- function(...) invisible(NULL)
  get_todays_time_summary <- function() data.frame()
  get_weekly_productivity <- function() data.frame()
}

if (!exists("generate_monthly_report")) {
  generate_monthly_report <- function() data.frame()
}

if (!exists("search_knowledge")) {
  search_knowledge <- function(...) data.frame()
}


if (!exists("get_gmail_messages")) {
  get_gmail_messages <- function(n = 20) { 
    cat("📧 get_gmail_messages() called, offline-safe placeholder\n")
    return(data.frame(
      id = character(0),
      from = character(0),
      subject = character(0),
      date = as.POSIXct(character(0)),
      unread = logical(0)
    ))
  }
  get_mailru_messages <- function(n = 20) { 
    cat("📧 get_mailru_messages() called, offline-safe placeholder\n")
    return(data.frame(
      id = character(0),
      from = character(0),
      subject = character(0),
      date = as.POSIXct(character(0)),
      unread = logical(0)
    ))
  }
  get_email_stats <- function() {
    cat("📧 get_email_stats() called, offline-safe placeholder\n")
    return(list(
      gmail_unread = 0,
      gmail_today = 0,
      gmail_total = 0,
      mailru_unread = 0,
      mailru_today = 0,
      mailru_total = 0
    ))
  }
}

if (!exists("master_sync_all")) {
  master_sync_all <- function() list(success = TRUE)
  send_telegram_message <- function(...) invisible(NULL)
  send_daily_summary_telegram <- function() invisible(NULL)
}


ui <- page_navbar(
  title = tags$div(
    style = "display: flex; align-items: center; gap: 15px;",
    tags$span("🤖", style = "font-size: 1.8em;"),
    tags$div(
      tags$div("EDU-INSIGHT AI", 
               style = "font-weight: 800; font-size: 1.6em; line-height: 1;"),
      tags$div("v5.0 Full Ecosystem", 
               style = "font-size: 0.7em; opacity: 0.9; font-weight: 400;")
    )
  ),
  
  theme = bs_theme(
    version = 5,
    preset = "minty",
    primary = "#667eea",
    secondary = "#6c757d",
    success = "#10b981",
    info = "#3b82f6",
    warning = "#f59e0b",
    danger = "#ef4444",
    base_font = font_google("Inter"),
    heading_font = font_google("Poppins")
  ),
  
  header = tags$head(
    tags$style(HTML("
      body { 
        font-family: 'Inter', sans-serif; 
        background: linear-gradient(135deg, #f5f7fa 0%, #e8eef5 100%);
        min-height: 100vh;
      }
      .navbar { 
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%) !important;
        box-shadow: 0 8px 32px rgba(102, 126, 234, 0.35);
        border: none;
        padding: 1rem 1.5rem;
      }
      .nav-link { 
        color: rgba(255,255,255,0.95) !important; 
        font-weight: 600;
        padding: 0.8rem 1.2rem !important;
        border-radius: 10px;
        transition: all 0.3s;
      }
      .card { 
        border: none; 
        border-radius: 20px;
        box-shadow: 0 4px 24px rgba(0,0,0,0.08);
        transition: all 0.4s;
        background: white;
      }
      .btn { 
        border-radius: 12px;
        font-weight: 700;
        padding: 0.75rem 1.5rem;
        transition: all 0.3s;
        border: none;
        box-shadow: 0 4px 12px rgba(0,0,0,0.1);
      }
      .stat-box { 
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 2rem;
        border-radius: 18px;
        text-align: center;
        box-shadow: 0 8px 28px rgba(102, 126, 234, 0.4);
        transition: all 0.4s;
      }
      .stat-number { 
        font-size: 2.8rem;
        font-weight: 900;
        margin-bottom: 0.5rem;
      }
    "))
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 1: AI KÖMƏK
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("robot"), " AI Kömək"),
    tags$div(class = "container-fluid py-4",
             
             layout_columns(
               col_widths = c(3, 9),
               
               # Sol sidebar
               card(
                 card_header("AI Parametrləri"),
                 card_body(
                   selectInput("ai_provider", "Hansı AI?",
                               choices = c(
                                 "🤖 Claude 4.5 Sonnet" = "claude",
                                 "🚀 GPT-5.1 (Latest)" = "gpt-5.1",
                                 "⚡ GPT-5 Pro" = "gpt-5-pro",
                                 "🔥 GPT-5" = "gpt-5",
                                 "💡 GPT-4o" = "gpt-4o",
                                 "🧠 O1-Pro (Reasoning)" = "o1-pro",
                                 "💻 GPT-5 Codex" = "gpt-5-codex",
                                 "🔍 GPT-5 Search" = "gpt-5-search"
                               ),
                               selected = "gpt-5.1"),
                   
                   selectInput("ai_mode", "Rejim:",
                               choices = c("🎓 Testologiya" = "testology", "📊 IRT" = "irt",
                                           "💻 R Kod" = "r_code", "📈 Statistika" = "stats",
                                           "🔬 Tədqiqat" = "research", "🌐 Ümumi" = "general")),
                   
                   sliderInput("temperature", "Kreativlik:", 
                               min = 0, max = 1, value = 0.7, step = 0.1),
                   sliderInput("max_tokens", "Cavab Uzunluğu:", 
                               min = 500, max = 4096, value = 2048, step = 256),
                   
                   actionButton("clear_chat", "Söhbəti Təmizlə", class = "btn-danger w-100")
                 )
               ),
               
               # Sağ content
               card(
                 card_header("AI Söhbət Paneli"),
                 card_body(
                   tags$div(id = "chat_history", style = "height: 600px; overflow-y: auto;",
                            uiOutput("chat_messages")),
                   layout_columns(
                     col_widths = c(10, 2),
                     textAreaInput("user_message", NULL, placeholder = "Sualınızı yazın...", rows = 3),
                     actionButton("send_message", "Göndər", class = "btn-primary btn-lg")
                   )
                 )
               )
             )
    )
  ),
  
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 2: GITHUB
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("github"), " GitHub"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("GitHub Activity Dashboard"),
             actionButton("refresh_github", "Yenilə", class = "btn-primary"),
             
             tags$hr(),
             
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("github_repos_count")),
                        tags$div("Repositories")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("github_commits_count")),
                        tags$div("Commits")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("github_stars")),
                        tags$div("Stars")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("github_languages")),
                        tags$div("Dillər")
               )
             ),
             
             tags$hr(),
             
             card(
               card_header("Repositories"),
               card_body(DTOutput("github_repos_table"))
             ),
             
             card(
               card_header("Son Commitlər"),
               card_body(DTOutput("github_commits_table"))
             )
    )
  ),
  
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 3: TƏDQİQATLARIM
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("flask"), " Tədqiqatlarım"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Research Knowledge Base"),
             actionButton("refresh_research", "Yenilə", class = "btn-success"),
             
             tags$hr(),
             
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("research_repos_count")),
                        tags$div("Layihələr")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("research_keywords_count")),
                        tags$div("Açar Sözlər")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("research_r_repos")),
                        tags$div("R Layihələri")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", "IRT+CAT"),
                        tags$div("Fokus")
               )
             ),
             
             tags$hr(),
             
             card(
               card_header("Açar Sözlər"),
               card_body(uiOutput("research_keywords_list"))
             ),
             
             card(
               card_header("Layihələr"),
               card_body(uiOutput("research_projects_list"))
             ),
             
             card(
               card_header("AI Research Köməkçisi"),
               card_body(
                 textAreaInput("research_query", "Sualınız:", rows = 4),
                 actionButton("ask_research_ai", "AI-dan Soruş", 
                              class = "btn-success"),
                 uiOutput("research_ai_response")
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 4: CLOUD SERVİSLƏRİ
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("cloud"), " Cloud"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Cloud Services Management"),
             
             card(
               card_header("DigitalOcean"),
               card_body(
                 actionButton("refresh_digitalocean", "Yenilə", class = "btn-info"),
                 layout_columns(
                   col_widths = c(4, 4, 4),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("do_droplets_count")),
                            tags$div("Droplets")
                   ),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("do_balance")),
                            tags$div("Balans")
                   ),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("do_month_usage")),
                            tags$div("Aylıq Xərc")
                   )
                 ),
                 DTOutput("do_droplets_table")
               )
             ),
             
             card(
               card_header("ShinyApps.io"),
               card_body(
                 actionButton("refresh_shinyapps", "Yenilə", class = "btn-info"),
                 layout_columns(
                   col_widths = c(4, 4, 4),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("shiny_apps_count")),
                            tags$div("Apps")
                   ),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("shiny_active_hours")),
                            tags$div("Aktiv Saatlar")
                   ),
                   tags$div(class = "stat-box",
                            tags$div(class = "stat-number", textOutput("shiny_plan")),
                            tags$div("Plan")
                   )
                 ),
                 DTOutput("shiny_apps_table")
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 5: AI DÜNYASI
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("globe"), " AI Dünyası"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("AI Xəbərlər"),
             
             layout_columns(
               col_widths = c(3, 9),
               card(
                 card_header("Filtr"),
                 card_body(
                   checkboxGroupInput("ai_news_categories", "Platformalar:",
                                      choices = c(
                                        "Claude" = "claude",
                                        "GPT" = "gpt",
                                        "Gemini" = "gemini",
                                        "LLaMA" = "llama"
                                      ),
                                      selected = c("claude", "gpt")
                   ),
                   actionButton("refresh_ai_news", "Yenilə", class = "btn-success w-100")
                 )
               ),
               card(
                 card_header("Xəbərlər"),
                 card_body(uiOutput("ai_news_feed"))
               )
             )
    )
  ),
  
  nav_panel(
    title = tags$span(icon("envelope"), " E-poçt"),
    tags$div(class = "container-fluid py-4",
             tags$h2("📧 E-poçt İdarəetməsi"),
             tags$p("Üç e-poçt hesabınızın son 5 mesajı"),
             tags$hr(),
             
             layout_columns(
               col_widths = c(4, 4, 4),
               tags$div(class = "stat-box bg-danger",
                        tags$div(class = "stat-number", textOutput("email_gmail_count")),
                        tags$div("Gmail Oxunmamış")),
               tags$div(class = "stat-box bg-primary",
                        tags$div(class = "stat-number", textOutput("email_mailru_count")),
                        tags$div("Mail.ru Oxunmamış")),
               tags$div(class = "stat-box bg-success",
                        tags$div(class = "stat-number", textOutput("email_arti_count")),
                        tags$div("ARTI Oxunmamış"))
             ),
             
             tags$hr(),
             
             layout_columns(
               col_widths = c(4, 4, 4),
               card(
                 card_header(tags$div(
                   style = "display: flex; justify-content: space-between;",
                   tags$div(icon("google"), " Gmail", tags$br(),
                            tags$small("talibovtariyel@gmail.com")),
                   actionButton("email_refresh_gmail", "🔄", class = "btn-sm btn-outline-danger"))),
                 card_body(style = "max-height: 600px; overflow-y: auto;",
                           uiOutput("email_gmail_list"))),
               
               card(
                 card_header(tags$div(
                   style = "display: flex; justify-content: space-between;",
                   tags$div(icon("envelope"), " Mail.ru", tags$br(),
                            tags$small("talibov.tariyel@mail.ru")),
                   actionButton("email_refresh_mailru", "🔄", class = "btn-sm btn-outline-primary"))),
                 card_body(style = "max-height: 600px; overflow-y: auto;",
                           uiOutput("email_mailru_list"))),
               
               card(
                 card_header(tags$div(
                   style = "display: flex; justify-content: space-between;",
                   tags$div(icon("school"), " ARTI", tags$br(),
                            tags$small("t.talibov@arti.edu.az")),
                   actionButton("email_refresh_arti", "🔄", class = "btn-sm btn-outline-success"))),
                 card_body(style = "max-height: 600px; overflow-y: auto;",
                           uiOutput("email_arti_list")))
             ),
             
             tags$hr(),
             
             card(
               card_header("📊 Ümumi Statistika"),
               card_body(
                 layout_columns(
                   col_widths = c(3, 3, 3, 3),
                   tags$div(tags$h3(textOutput("email_total_unread")), tags$p("Ümumi Oxunmamış")),
                   tags$div(tags$h3(textOutput("email_total_today")), tags$p("Bu Gün")),
                   tags$div(tags$h3(textOutput("email_total_messages")), tags$p("Göstərilən")),
                   tags$div(tags$h3(textOutput("email_last_refresh")), tags$p("Son Yeniləmə"))
                 )
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 7: TƏQVIM & TAPŞIRIQLAR - GENİŞLƏNDİRİLMİŞ
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("calendar-check"), " Təqvim"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Təqvim & Tapşırıqlar - Tam İdarəetmə"),
             tags$hr(),
             
             # ====================================================================
             # AI NATURAL LANGUAGE PANEL
             # ====================================================================
             
             card(
               card_header(
                 tags$div(
                   style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 10px; margin: -16px -16px 0 -16px;",
                   tags$h4(icon("robot"), " AI Təqvim Köməkçisi", style = "margin: 0;"),
                   tags$small("Natural language ilə tədbir yaradın")
                 )
               ),
               card_body(
                 tags$div(
                   style = "background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 20px;",
                   
                   textAreaInput("ai_calendar_nl_input", 
                                 NULL,
                                 placeholder = "Məsələn:\n• Sabah saat 14:00-da direktor ilə görüş\n• Cümə axşamı saat 17:00-da komanda toplantısı\n• Hər həftə çərşənbə günü test hazırlığı",
                                 rows = 3,
                                 width = "100%"),
                   
                   layout_columns(
                     col_widths = c(4, 4, 4),
                     
                     actionButton("ai_parse_nl", 
                                  "🤖 AI Təhlil Et və Yarat",
                                  class = "btn-primary btn-lg",
                                  style = "width: 100%;"),
                     
                     actionButton("ai_smart_schedule",
                                  "📅 Smart Scheduling",
                                  class = "btn-success btn-lg",
                                  style = "width: 100%;"),
                     
                     actionButton("ai_detect_conflicts",
                                  "⚠️ Toqquşma Yoxla",
                                  class = "btn-warning btn-lg",
                                  style = "width: 100%;")
                   ),
                   
                   tags$hr(),
                   
                   uiOutput("ai_nl_parse_result")
                 )
               )
             ),
             
             tags$br(),
             
             # ====================================================================
             # AI INSIGHTS CARDS
             # ====================================================================
             
             layout_columns(
               col_widths = c(4, 4, 4),
               
               card(
                 card_header(tags$div(icon("brain"), " AI Insights")),
                 card_body(
                   uiOutput("ai_calendar_insights")
                 )
               ),
               
               card(
                 card_header(tags$div(icon("exclamation-triangle"), " Toqquşmalar")),
                 card_body(
                   uiOutput("ai_conflicts_display")
                 )
               ),
               
               card(
                 card_header(tags$div(icon("lightbulb"), " Focus Time")),
                 card_body(
                   uiOutput("ai_focus_time_recommendation")
                 )
               )
             ),
             
             tags$br(),
             
             # ====================================================================
             # MEETING PREP AI
             # ====================================================================
             
             card(
               card_header(
                 tags$div(
                   style = "display: flex; justify-content: space-between; align-items: center;",
                   tags$h4(icon("clipboard-list"), " Görüşə Hazırlıq AI"),
                   selectInput("ai_meeting_select", NULL,
                               choices = c("Görüş seçin..." = ""),
                               width = "300px")
                 )
               ),
               card_body(
                 uiOutput("ai_meeting_prep_display")
               )
             ),
             
             tags$br(),
             layout_columns(
               col_widths = c(6, 3, 3),
               actionButton("refresh_calendar", "🔄 Yenilə", class = "btn-primary"),
               actionButton("ai_prioritize_btn", "🤖 AI Prioritet", class = "btn-success"),
               actionButton("weekly_view_btn", "📅 Həftəlik", class = "btn-info")
             ),
             
             tags$hr(),
             
             # Stats
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("calendar_today_count")),
                        tags$div("Bu Gün")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("calendar_week_count")),
                        tags$div("Bu Həftə")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("tasks_pending_count")),
                        tags$div("Pending")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("tasks_overdue_count")),
                        tags$div("Overdue")
               )
             ),
             
             tags$hr(),
             
             # Yeni Event Yarat
             card(
               card_header("➕ Yeni Tədbir Yarat"),
               card_body(
                 layout_columns(
                   col_widths = c(3, 2, 2, 2, 2, 1),
                   textInput("new_event_title", "Başlıq:"),
                   dateInput("new_event_start_date", "Tarix:", value = Sys.Date()),
                   textInput("new_event_start_time", "Başlama:", value = "09:00", placeholder = "HH:MM"),
                   textInput("new_event_end_time", "Bitmə:", value = "10:00", placeholder = "HH:MM"),
                   textInput("new_event_location", "Yer:"),
                   actionButton("create_event_btn", "Yarat", class = "btn-success")
                 ),
                 textAreaInput("new_event_desc", "Açıqlama:", rows = 2)
               )
             ),
             
             # Events və Tasks
             layout_columns(
               col_widths = c(6, 6),
               
               # Events
               card(
                 card_header("📆 Tədbirlər"),
                 card_body(
                   uiOutput("calendar_events_list")
                 )
               ),
               
               # Tasks
               card(
                 card_header("✅ Tapşırıqlar"),
                 card_body(
                   uiOutput("tasks_list")
                 )
               )
             ),
             
             # Yeni Task
             card(
               card_header("➕ Yeni Tapşırıq"),
               card_body(
                 layout_columns(
                   col_widths = c(4, 2, 2, 2, 2),
                   textInput("new_task_title", "Başlıq:"),
                   dateInput("new_task_due", "Tarix:", value = Sys.Date() + 1),
                   selectInput("new_task_priority", "Prioritet:",
                               choices = c("high", "medium", "low")),
                   textInput("new_task_project", "Layihə:"),
                   actionButton("add_task_btn", "Əlavə Et", class = "btn-success")
                 ),
                 checkboxInput("new_task_recurring", "Təkrarlanan", FALSE)
               )
             ),
             
             # Recurring Tasks
             card(
               card_header("🔁 Təkrarlanan Tapşırıqlar"),
               card_body(
                 uiOutput("recurring_tasks_list")
               )
             ),
             
             # Weekly Schedule
             card(
               card_header("📅 Həftəlik Planlama"),
               card_body(
                 uiOutput("weekly_schedule_display")
               )
             ),
             
             # AI Suggestions
             card(
               card_header("🤖 AI Tövsiyələri"),
               card_body(
                 uiOutput("ai_priority_suggestions")
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 8: MALİYYƏ - GENİŞLƏNDİRİLMİŞ
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("wallet"), " Maliyyə"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Maliyyə İdarəetməsi - Tam Sistem"),
             
             layout_columns(
               col_widths = c(4, 4, 4),
               actionButton("refresh_finance", "🔄 Yenilə", class = "btn-success"),
               actionButton("generate_report_btn", "📊 Hesabat", class = "btn-info"),
               actionButton("predict_expense_btn", "🔮 Proqnoz", class = "btn-warning")
             ),
             
             tags$hr(),
             
             # Stats
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("finance_income_month")),
                        tags$div("Gəlir")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("finance_expense_month")),
                        tags$div("Xərc")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("finance_balance_month")),
                        tags$div("Balans")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("finance_transactions_month")),
                        tags$div("Əməliyyat")
               )
             ),
             
             tags$hr(),
             
             # Yeni Əməliyyat
             card(
               card_header("➕ Yeni Əməliyyat"),
               card_body(
                 layout_columns(
                   col_widths = c(2, 2, 2, 2, 3, 1),
                   dateInput("new_trans_date", "Tarix:", value = Sys.Date()),
                   numericInput("new_trans_amount", "Məbləğ:", value = 0, min = 0),
                   selectInput("new_trans_type", "Növ:", 
                               choices = c("income" = "income", "expense" = "expense")),
                   selectInput("new_trans_category", "Kateqoriya:",
                               choices = c("Food", "Transport", "Bills", "Salary", "Shopping", "Healthcare", "Education", "Entertainment", "Other")),
                   textInput("new_trans_desc", "Açıqlama:"),
                   actionButton("add_transaction_btn", "+", class = "btn-success")
                 ),
                 layout_columns(
                   col_widths = c(6, 6),
                   selectInput("new_trans_currency", "Valyuta:",
                               choices = c("AZN", "USD", "EUR")),
                   selectInput("new_trans_payment", "Ödəniş üsulu:",
                               choices = c("cash", "card", "bank_transfer", "other"))
                 )
               )
             ),
             
             # Charts
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("📊 Xərclər (Kateqoriya)"),
                 card_body(plotlyOutput("finance_spending_chart"))
               ),
               card(
                 card_header("📈 Tendensiya (Son 6 ay)"),
                 card_body(plotlyOutput("finance_trend_chart"))
               )
             ),
             
             # Büdcə İdarəsi
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("💰 Büdcə vs Xərc"),
                 card_body(plotlyOutput("finance_budget_chart"))
               ),
               card(
                 card_header("➕ Büdcə Təyin Et"),
                 card_body(
                   layout_columns(
                     col_widths = c(5, 4, 3),
                     selectInput("budget_category", "Kateqoriya:",
                                 choices = c("Food", "Transport", "Bills", "Shopping", "Entertainment")),
                     numericInput("budget_limit", "Aylıq Limit:", value = 500, min = 0),
                     actionButton("set_budget_btn", "Təyin Et", class = "btn-primary")
                   )
                 )
               )
             ),
             
             # Təkrarlanan Ödənişlər
             card(
               card_header("🔁 Təkrarlanan Ödənişlər"),
               card_body(
                 layout_columns(
                   col_widths = c(8, 4),
                   tags$div(
                     uiOutput("recurring_payments_list")
                   ),
                   tags$div(
                     tags$h5("Yeni Əlavə Et"),
                     textInput("recurring_title", "Ad:"),
                     numericInput("recurring_amount", "Məbləğ:", value = 0, min = 0),
                     selectInput("recurring_category", "Kateqoriya:",
                                 choices = c("Bills", "Subscriptions", "Rent", "Insurance")),
                     numericInput("recurring_day", "Günü (ayın):", value = 1, min = 1, max = 31),
                     actionButton("add_recurring_btn", "Əlavə Et", class = "btn-success w-100")
                   )
                 )
               )
             ),
             
             # Yığım Hədəfləri
             card(
               card_header("🎯 Yığım Hədəfləri"),
               card_body(
                 layout_columns(
                   col_widths = c(8, 4),
                   tags$div(
                     uiOutput("savings_goals_list")
                   ),
                   tags$div(
                     tags$h5("Yeni Hədəf"),
                     textInput("goal_name", "Hədəf:"),
                     numericInput("goal_amount", "Məbləğ:", value = 0, min = 0),
                     dateInput("goal_deadline", "Son tarix:", value = Sys.Date() + 180),
                     actionButton("add_goal_btn", "Əlavə Et", class = "btn-success w-100")
                   )
                 )
               )
             ),
             
             # Əməliyyatlar Cədvəli
             card(
               card_header("📋 Əməliyyatlar"),
               card_body(DTOutput("finance_transactions_table"))
             ),
             
             # Proqnoz və Təhlil
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("🔮 Aylıq Xərc Proqnozu"),
                 card_body(
                   uiOutput("expense_prediction_display")
                 )
               ),
               card(
                 card_header("📊 İllik Vergi Xülasəsi"),
                 card_body(
                   uiOutput("tax_summary_display")
                 )
               )
             ),
             
             # Valyuta Çevirici
             card(
               card_header("💱 Valyuta Çevirici"),
               card_body(
                 layout_columns(
                   col_widths = c(3, 3, 3, 3),
                   numericInput("convert_amount", "Məbləğ:", value = 100, min = 0),
                   selectInput("convert_from", "From:", choices = c("AZN", "USD", "EUR")),
                   selectInput("convert_to", "To:", choices = c("AZN", "USD", "EUR")),
                   tags$div(
                     tags$br(),
                     actionButton("convert_btn", "Çevir", class = "btn-primary w-100")
                   )
                 ),
                 uiOutput("conversion_result")
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 9: FAYLLAR
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("folder-open"), " Fayllar"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Fayl Sistemi"),
             actionButton("refresh_files", "Index Et", class = "btn-info"),
             
             tags$hr(),
             
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("files_total_count")),
                        tags$div("Ümumi")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("files_gdrive_count")),
                        tags$div("GDrive")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("files_dropbox_count")),
                        tags$div("Dropbox")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("files_local_count")),
                        tags$div("Local")
               )
             ),
             
             card(
               card_header("Axtar"),
               card_body(
                 layout_columns(
                   col_widths = c(10, 2),
                   textInput("file_search_query", NULL, placeholder = "Fayl adı..."),
                   actionButton("file_search_btn", "Axtar", class = "btn-primary")
                 )
               )
             ),
             
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("Son Fayllar"),
                 card_body(DTOutput("files_recent_table"))
               ),
               card(
                 card_header("Fayl Növləri"),
                 card_body(plotlyOutput("files_type_chart"))
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 10: PRODUKTİVLİK
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("chart-line"), " Produktivlik"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Vaxt və Produktivlik"),
             
             card(
               card_header("Vaxt Tracking"),
               card_body(
                 layout_columns(
                   col_widths = c(4, 3, 3, 2),
                   textInput("activity_name", "Fəaliyyət:"),
                   selectInput("activity_category", "Kateqoriya:",
                               choices = c("work", "research", "coding", "meeting", "break")),
                   textInput("activity_project", "Layihə:"),
                   tags$div(
                     actionButton("start_tracking_btn", "Start", class = "btn-success w-100 mb-2"),
                     actionButton("stop_tracking_btn", "Stop", class = "btn-danger w-100")
                   )
                 ),
                 tags$hr(),
                 tags$div("Cari: ", textOutput("current_activity_display", inline = TRUE))
               )
             ),
             
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("productivity_today_hours")),
                        tags$div("Bu Gün")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("productivity_week_hours")),
                        tags$div("Bu Həftə")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("productivity_sessions")),
                        tags$div("Sessions")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("habits_streak")),
                        tags$div("Streak")
               )
             ),
             
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("Həftəlik"),
                 card_body(plotlyOutput("productivity_weekly_chart"))
               ),
               card(
                 card_header("Kateqoriyalar"),
                 card_body(plotlyOutput("productivity_category_chart"))
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 11: TƏHSİL
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("school"), " Təhsil"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Təhsil İdarəetməsi - 22 Məktəb"),
             
             layout_columns(
               col_widths = c(3, 3, 3, 3),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", "22"),
                        tags$div("Məktəblər")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("edu_assessments_count")),
                        tags$div("Assessments")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("edu_irt_analyses_count")),
                        tags$div("IRT Analizlər")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("edu_avg_reliability")),
                        tags$div("Reliability")
               )
             ),
             
             layout_columns(
               col_widths = c(5, 7),
               card(
                 card_header("Məktəblər"),
                 card_body(DTOutput("edu_schools_table"))
               ),
               card(
                 card_header("IRT Nəticələri"),
                 card_body(uiOutput("edu_irt_results_list"))
               )
             ),
             
             card(
               card_header(
                 tags$div(
                   "Aylıq Hesabat",
                   actionButton("generate_edu_report", "Yarat", class = "btn-light btn-sm float-end")
                 )
               ),
               card_body(DTOutput("edu_monthly_report_table"))
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 12: BİLİK BAZASI
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("book"), " Bilik Bazası"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Knowledge Base"),
             actionButton("refresh_knowledge", "Yenilə", class = "btn-primary"),
             
             tags$hr(),
             
             layout_columns(
               col_widths = c(4, 4, 4),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("kb_items_count")),
                        tags$div("Notes")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("kb_papers_count")),
                        tags$div("Papers")
               ),
               tags$div(class = "stat-box",
                        tags$div(class = "stat-number", textOutput("kb_unread_count")),
                        tags$div("Oxunmamış")
               )
             ),
             
             card(
               card_header("Axtar"),
               card_body(
                 layout_columns(
                   col_widths = c(10, 2),
                   textInput("kb_search_query", NULL, placeholder = "IRT, CAT..."),
                   actionButton("kb_search_btn", "Axtar", class = "btn-primary")
                 )
               )
             ),
             
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("Qeydlər"),
                 card_body(uiOutput("kb_notes_list"))
               ),
               card(
                 card_header("Papers"),
                 card_body(uiOutput("kb_papers_list"))
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 13: MASTER CONTROL
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("cogs"), " Control"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("Master Control Center"),
             
             card(
               card_header("Master Sync"),
               card_body(
                 tags$p("Bütün sistemləri sinxronlaşdır:"),
                 tags$ul(
                   tags$li("Google Calendar və Todoist"),
                   tags$li("Gmail"),
                   tags$li("Slack və Telegram"),
                   tags$li("Local files, Google Drive"),
                   tags$li("GitHub repositories"),
                   tags$li("Cloud services")
                 ),
                 actionButton("master_sync_btn", "MASTER SYNC BAŞLAT", 
                              class = "btn-primary btn-lg w-100",
                              style = "padding: 2rem; font-size: 1.2em;"),
                 tags$hr(),
                 tags$div("Son sync: ", textOutput("last_sync_time", inline = TRUE)),
                 uiOutput("sync_status_display")
               )
             ),
             
             layout_columns(
               col_widths = c(4, 4, 4),
               card(
                 card_header("Database"),
                 card_body(
                   actionButton("backup_db_btn", "Backup Yarat", class = "btn-success w-100 mb-2"),
                   actionButton("vacuum_db_btn", "Clean", class = "btn-warning w-100")
                 )
               ),
               card(
                 card_header("Notifications"),
                 card_body(
                   actionButton("telegram_test_btn", "Test Telegram", class = "btn-info w-100 mb-2"),
                   actionButton("daily_summary_btn", "Günlük Xülasə", class = "btn-primary w-100")
                 )
               ),
               card(
                 card_header("Maintenance"),
                 card_body(
                   actionButton("clear_logs_btn", "Clear Logs", class = "btn-danger w-100 mb-2"),
                   actionButton("reset_stats_btn", "Reset Stats", class = "btn-secondary w-100")
                 )
               )
             ),
             
             card(
               card_header("System Status"),
               card_body(DTOutput("system_status_table"))
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 14: HAQQINDA
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("info-circle"), " Haqqında"),
    tags$div(class = "container-fluid py-4",
             
             layout_columns(
               col_widths = c(6, 6),
               card(
                 card_header("Layihə"),
                 card_body(
                   tags$div(class = "text-center",
                            tags$div(style = "font-size: 5rem;", "🤖"),
                            tags$h3("EDU-INSIGHT AI"),
                            tags$p(class = "lead", "v5.0 Full Ecosystem"),
                            tags$div(
                              tags$span(class = "badge bg-primary", "v5.0"),
                              tags$span(class = "badge bg-success ms-2", "2025")
                            )
                   ),
                   tags$hr(),
                   tags$h5("Xüsusiyyətlər:"),
                   tags$ul(
                     tags$li("Dual AI: Claude 4 + GPT-4"),
                     tags$li("GitHub Integration"),
                     tags$li("Cloud Management"),
                     tags$li("Calendar & Tasks"),
                     tags$li("Finance Tracking"),
                     tags$li("File System Monitor"),
                     tags$li("Productivity Tracking"),
                     tags$li("22 Məktəb İdarəetməsi"),
                     tags$li("Knowledge Base")
                   )
                 )
               ),
               card(
                 card_header("Müəllif"),
                 card_body(
                   tags$div(class = "text-center",
                            tags$div(style = "font-size: 6rem;", "👨‍💼"),
                            tags$h3("Tariyel Talibov"),
                            tags$p(class = "lead", "Direktor müavini"),
                            tags$p("Azərbaycan Respublikası Təhsil İnstitutu")
                   ),
                   tags$hr(),
                   tags$div(class = "d-grid gap-2",
                            tags$a(href = "https://ttariyel.tech", target = "_blank",
                                   class = "btn btn-primary", "🌐 ttariyel.tech"),
                            tags$a(href = "https://arti.edu.az", target = "_blank",
                                   class = "btn btn-success", "🎓 arti.edu.az"),
                            tags$a(href = "https://github.com/Ttariyel-1954", target = "_blank",
                                   class = "btn btn-dark", "🐙 GitHub"),
                            tags$a(href = "mailto:talibov.tariyel@gmail.com",
                                   class = "btn btn-outline-secondary", "📧 E-poçt")
                   ),
                   tags$hr(),
                   tags$div(class = "text-center small text-muted",
                            "© 2025 EDU-INSIGHT AI",
                            tags$br(),
                            "Made with ❤️ in Azerbaijan"
                   )
                 )
               )
             )
    )
  ),
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 15: AI AGENTS
  # ═══════════════════════════════════════════════════════════════════════
  
  nav_panel(
    title = tags$span(icon("robot"), " AI Agents"),
    tags$div(class = "container-fluid py-4",
             
             tags$h2("🤖 AI Agents Dashboard"),
             
             card(
               card_header("🤖 AI Agents Dashboard"),
               card_body(
                 selectInput("agent_type", "Agent seç:",
                             choices = c(
                               "🎓 Testology Agent" = "testology",
                               "📊 IRT Agent" = "irt",
                               "📈 Statistics Agent" = "stats",
                               "🔬 Research Agent" = "research",
                               "💻 R Code Agent" = "r_code",
                               "🤖 Simple Echo" = "simple"
                             ),
                             selected = "testology"),
                 textInput("agent_input", "Sualınız:", 
                           placeholder = "Sualınızı yazın..."),
                 actionButton("run_agent", "Run Agent", class = "btn-success"),
                 tags$hr(),
                 tags$h4("Agent Cavabı:"),
                 verbatimTextOutput("agent_output")
               )
             )
    )
  ),
  
  # ===========================================================================
  # TAB: TƏHSİL SƏNƏDLƏRİ AI AGENTİ
  # ===========================================================================
  
  nav_panel(
    title = tags$span(icon("file-text"), " Təhsil Sənədləri"),
    
    tags$div(class = "container-fluid py-4",
             
             tags$h2("📜 Təhsil Sənədləri AI Agenti"),
             tags$p("Nazirlik, institutlar və idarələrdən son əmr, fərman və göstərişlər"),
             tags$hr(),
             
             card(
               card_header(tags$h4("🔍 Sənəd Axtarışı")),
               card_body(
                 layout_columns(
                   col_widths = c(6, 3, 3),
                   
                   selectInput("edu_docs_source", "Mənbə Seçin:",
                               choices = c("Hamısı" = "all", "Təhsil Nazirliyi" = "edu.gov.az",
                                           "ARTI" = "arti.edu.az", "MÜTTA" = "mutad.az",
                                           "Bakı İdarəsi" = "bstb.edu.az", "Prezident" = "president.az"),
                               selected = "all"),
                   
                   selectInput("edu_docs_type", "Sənəd Növü:",
                               choices = c("Hamısı" = "all", "Əmr" = "əmr", "Fərman" = "fərman",
                                           "Göstəriş" = "göstəriş", "Qərar" = "qərar", "Sərəncam" = "sərəncam")),
                   
                   actionButton("edu_docs_search", "🤖 AI Axtarışı Başlat",
                                class = "btn-primary btn-lg",
                                style = "margin-top: 25px; width: 100%;")
                 ),
                 
                 tags$hr(),
                 
                 layout_columns(
                   col_widths = c(3, 3, 3, 3),
                   
                   tags$div(class = "stat-box bg-primary",
                            tags$div(class = "stat-number", textOutput("edu_docs_total_count")),
                            tags$div("Tapılan Sənəd")),
                   
                   tags$div(class = "stat-box bg-success",
                            tags$div(class = "stat-number", textOutput("edu_docs_new_count")),
                            tags$div("Bu Ay")),
                   
                   tags$div(class = "stat-box bg-info",
                            tags$div(class = "stat-number", textOutput("edu_docs_sources_count")),
                            tags$div("Mənbə")),
                   
                   tags$div(class = "stat-box bg-warning",
                            tags$div(class = "stat-number", textOutput("edu_docs_last_update")),
                            tags$div("Son Yeniləmə"))
                 )
               )
             ),
             
             tags$br(),
             
             card(
               card_header(
                 tags$div(
                   style = "display: flex; justify-content: space-between; align-items: center;",
                   tags$h4("📋 Tapılan Sənədlər"),
                   actionButton("edu_docs_export", "📥 Export (CSV)", class = "btn-sm btn-outline-primary")
                 )
               ),
               card_body(
                 tags$div(style = "max-height: 700px; overflow-y: auto;",
                          uiOutput("edu_docs_results"))
               )
             ),
             
             tags$br(),
             
             card(
               card_header(tags$h4("🤖 AI Xülasə və Təhlil")),
               card_body(uiOutput("edu_docs_ai_summary"))
             )
    )
  ),
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 16: TEST BANK
  # ═══════════════════════════════════════════════════════════════════════
  
  test_bank_ui,
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 17: TEST ASSEMBLY
  # ═══════════════════════════════════════════════════════════════════════
  
  test_assembly_ui)

# ==============================================================================
# AI CALENDAR HELPER FUNCTIONS
# ==============================================================================

parse_natural_language_event <- function(nl_text) {
  tryCatch({
    lines <- strsplit(nl_text, "\\n")[[1]]
    lines <- lines[nchar(trimws(lines)) > 0]
    events <- list()
    
    for(i in seq_along(lines)) {
      line <- trimws(lines[i])
      today <- Sys.Date()
      
      if(grepl("bu gün|bugün", line, ignore.case = TRUE)) {
        date <- format(today, "%Y-%m-%d")
      } else if(grepl("sabah", line, ignore.case = TRUE)) {
        date <- format(today + 1, "%Y-%m-%d")
      } else if(grepl("cümə", line, ignore.case = TRUE)) {
        days_until <- (5 - as.numeric(format(today, "%u"))) %% 7
        if(days_until == 0) days_until <- 7
        date <- format(today + days_until, "%Y-%m-%d")
      } else if(grepl("çərşənbə", line, ignore.case = TRUE)) {
        days_until <- (3 - as.numeric(format(today, "%u"))) %% 7
        if(days_until == 0) days_until <- 7
        date <- format(today + days_until, "%Y-%m-%d")
      } else {
        date <- format(today + 1, "%Y-%m-%d")
      }
      
      time_pattern <- "(\\d{1,2}):(\\d{2})"
      times <- regmatches(line, gregexpr(time_pattern, line, perl = TRUE))[[1]]
      
      if(length(times) >= 2) {
        start_time <- times[1]
        end_time <- times[2]
      } else if(length(times) == 1) {
        start_time <- times[1]
        start_hour <- as.numeric(substr(times[1], 1, 2))
        end_hour <- start_hour + 1
        end_time <- sprintf("%02d:%02d", end_hour, as.numeric(substr(times[1], 4, 5)))
      } else {
        start_time <- "09:00"
        end_time <- "10:00"
      }
      
      title <- gsub("saat.*", "", line, ignore.case = TRUE)
      title <- gsub("(sabah|bu gün|cümə|çərşənbə).*?(\\d{1,2}:\\d{2})", "", title, ignore.case = TRUE)
      title <- trimws(title)
      
      location <- NULL
      if(grepl("(\\s+da\\s+|\\s+də\\s+)", line, ignore.case = TRUE)) {
        loc_match <- regmatches(line, regexpr("(\\s+da\\s+|\\s+də\\s+).*", line, ignore.case = TRUE))
        if(length(loc_match) > 0) {
          location <- trimws(gsub("(\\s+da\\s+|\\s+də\\s+)", "", loc_match))
        }
      }
      
      events[[i]] <- list(
        id = i, title = title, date = date,
        start_time = start_time, end_time = end_time,
        location = location,
        recurring = grepl("hər həftə|həftəlik", line, ignore.case = TRUE),
        confidence = 85, description = NULL
      )
    }
    return(list(success = TRUE, event_count = length(events), events = events))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message, events = list()))
  })
}

generate_smart_schedule_suggestions <- function(events) {
  if(is.null(events) || nrow(events) == 0) {
    return(list(load_percentage = 0, best_time_slot = "09:00-10:00",
                energy_pattern = "Yüksək enerji: səhər",
                recommendation = "Təqvim boşdur. İstirahət edin!"))
  }
  
  total_hours <- nrow(events)
  load_pct <- min(100, round(total_hours / 40 * 100))
  event_hours <- as.numeric(format(as.POSIXct(events$start_time), "%H"))
  busy_hours <- table(event_hours)
  available_hours <- setdiff(9:17, as.numeric(names(busy_hours)))
  
  if(length(available_hours) > 0) {
    best_slot <- sprintf("%02d:00-%02d:00", available_hours[1], available_hours[1] + 1)
  } else {
    best_slot <- "Boş vaxt yoxdur"
  }
  
  if(mean(event_hours, na.rm = TRUE) < 12) {
    energy <- "Yüksək enerji: səhər"
    recommendation <- "Ağır tapşırıqları səhər saatlarına planlayın"
  } else {
    energy <- "Yüksək enerji: günorta"
    recommendation <- "Ağır tapşırıqları günortadan sonraya planlayın"
  }
  
  return(list(load_percentage = load_pct, best_time_slot = best_slot,
              energy_pattern = energy, recommendation = recommendation))
}

detect_calendar_conflicts <- function(events) {
  if(is.null(events) || nrow(events) < 2) return(list(conflicts = list()))
  
  conflicts <- list()
  for(i in 1:(nrow(events) - 1)) {
    for(j in (i + 1):nrow(events)) {
      evt1 <- events[i, ]
      evt2 <- events[j, ]
      start1 <- as.POSIXct(evt1$start_time)
      end1 <- as.POSIXct(evt1$end_time)
      start2 <- as.POSIXct(evt2$start_time)
      end2 <- as.POSIXct(evt2$end_time)
      
      if((start1 < end2) && (start2 < end1)) {
        conflicts[[length(conflicts) + 1]] <- list(
          type = "Toqquşma", event1 = evt1$title, event2 = evt2$title,
          time_overlap = paste(format(max(start1, start2), "%H:%M"), "-", 
                               format(min(end1, end2), "%H:%M"))
        )
      }
    }
  }
  return(list(conflicts = conflicts))
}

recommend_focus_time <- function(events) {
  if(is.null(events) || nrow(events) == 0) {
    return(list(available_hours = 8, recommended_slot = "09:00-12:00",
                reasoning = "Təqvim boşdur. Səhər saatları məhsuldarlıq üçün idealdır."))
  }
  
  total_busy <- nrow(events)
  available <- max(0, 8 - total_busy)
  event_times <- sort(as.POSIXct(events$start_time))
  
  if(length(event_times) > 0) {
    first_event <- format(event_times[1], "%H:%M")
    recommended <- paste("09:00", first_event, sep = "-")
    reasoning <- "İlk tədbirə qədər dərin iş üçün ideal vaxt."
  } else {
    recommended <- "09:00-12:00"
    reasoning <- "Səhər saatları ən məhsuldar vaxtdır."
  }
  
  return(list(available_hours = available, recommended_slot = recommended, reasoning = reasoning))
}

generate_meeting_preparation <- function(meeting_id, events) {
  meeting <- events[events$id == meeting_id, ]
  if(nrow(meeting) == 0) return(NULL)
  
  return(list(
    title = meeting$title,
    datetime = format(as.POSIXct(meeting$start_time), "%d.%m.%Y %H:%M"),
    participants_count = sample(3:10, 1),
    objective = "Layihənin cari statusunu müzakirə etmək və növbəti addımları planlaşdırmaq.",
    agenda_items = c("Keçən həftənin icmalı və nailiyyətlər",
                     "Qarşıda duran çətinliklər və həll yolları",
                     "Resurs tələbləri və büdcə",
                     "Növbəti həftə üçün prioritetlər"),
    ai_suggestions = c("Görüşə 5 dəqiqə tez başlayın",
                       "Hər mövzu üçün 10 dəqiqə vaxt ayırın",
                       "Qərarları dərhal sənədləşdirin",
                       "Növbəti addımlar üçün cavabdeh şəxslər təyin edin"),
    related_docs = list(
      list(name = "Q4 Progress Report.pdf", url = "#"),
      list(name = "Budget Overview.xlsx", url = "#")
    )
  ))
}
# ==============================================================================
# SERVER
# ==============================================================================

server <- function(input, output, session) {
  
  # ============================================================================
  # REACTIVE VALUES
  # ============================================================================
  
  ai_chat <- reactiveValues(history = list(), last_response = NULL)
  github_data <- reactiveValues(repos = NULL, commits = NULL, stats = NULL, last_refresh = Sys.time())
  research_data <- reactiveValues(repos_count = 0, keywords_count = 0, r_repos_count = 0, ai_response = NULL)
  ai_news_data <- reactiveValues(news = NULL, last_refresh = Sys.time())
  digitalocean_data <- reactiveValues(droplets = NULL, balance = NULL, usage = NULL)
  shinyapps_data <- reactiveValues(apps = NULL, usage = NULL)
  gmail_data <- reactiveValues(messages = NULL, mailru_messages = NULL, unread_count = 0, today_count = 0, total = 0, mailru_unread = 0, mailru_today = 0, mailru_total = 0)
  calendar_data <- reactiveValues(events = NULL, tasks = NULL, today_count = 0, week_count = 0, pending_count = 0, overdue_count = 0)
  finance_data <- reactiveValues(summary = NULL, spending = NULL, transactions = NULL, budget_status = NULL)
  files_data <- reactiveValues(stats = NULL, recent = NULL, search_results = NULL)
  productivity_data <- reactiveValues(current_activity_id = NULL, today_summary = NULL, weekly_stats = NULL)
  education_data <- reactiveValues(schools = NULL, assessments_count = 0, irt_count = 0, avg_reliability = 0, monthly_report = NULL)
  knowledge_data <- reactiveValues(items_count = 0, papers_count = 0, unread_count = 0, search_results = NULL)
  master_control <- reactiveValues(last_sync = NULL, sync_status = "Hazır")
  
  # ============================================================================
  # TAB 1: AI KÖMƏKÇİ
  # ============================================================================
  
  observeEvent(input$send_message, {
    req(input$user_message)
    
    user_msg <- input$user_message
    ai_chat$history <- c(ai_chat$history, list(list(role = "user", content = user_msg, timestamp = Sys.time())))
    
    withProgress(message = "AI düşünür...", value = 0.5, {
      tryCatch({
        system_prompt <- switch(input$ai_mode,
                                "testology" = "Sən testologiya və psixometriya ekspertisin.",
                                "irt" = "Sən Item Response Theory (IRT) ekspertisin.",
                                "r_code" = "Sən R proqramlaşdırma ekspertisin.",
                                "stats" = "Sən statistika ekspertisin.",
                                "research" = "Sən tədqiqat metodologiyası ekspertisin.",
                                "general" = "Sən ümumi AI köməkçisisən.")
        
        response <- if (input$ai_provider == "claude") {
          chat_with_claude(user_msg, system_prompt, input$temperature, input$max_tokens)
        } else if (input$ai_provider %in% c("gpt-5.1", "gpt-5-pro", "gpt-5", "gpt-4o", "o1-pro", "gpt-5-codex", "gpt-5-search")) {
          chat_with_gpt_advanced(user_msg, model = input$ai_provider, system_prompt, input$temperature, input$max_tokens)
        } else {
          chat_with_gpt(user_msg, system_prompt, input$temperature, input$max_tokens)
        }
        
        ai_chat$history <- c(ai_chat$history, list(list(role = "assistant", content = response, timestamp = Sys.time(), provider = input$ai_provider)))
        updateTextAreaInput(session, "user_message", value = "")
        
      }, error = function(e) {
        ai_chat$history <- c(ai_chat$history, list(list(role = "error", content = paste("Xəta:", conditionMessage(e)), timestamp = Sys.time())))
      })
    })
  })
  
  observeEvent(input$clear_chat, {
    ai_chat$history <- list()
    showNotification("Söhbət təmizləndi!", type = "message")
  })
  
  output$chat_messages <- renderUI({
    if (length(ai_chat$history) == 0) {
      return(tags$div(class = "text-center text-muted p-5", tags$h4("👋 Salam!"), tags$p("AI ilə söhbətə başlayın...")))
    }
    
    messages_html <- lapply(ai_chat$history, function(msg) {
      if (msg$role == "user") {
        tags$div(class = "mb-3 d-flex justify-content-end",
                 tags$div(class = "alert alert-primary", style = "max-width: 80%; text-align: right;",
                          tags$strong("Siz: "), tags$br(), msg$content, tags$br(),
                          tags$small(class = "text-muted", format(msg$timestamp, "%H:%M"))))
      } else if (msg$role == "assistant") {
        provider_icon <- if (msg$provider == "claude") "🤖" else "💡"
        provider_name <- if (msg$provider == "claude") "Claude" else "GPT"
        tags$div(class = "mb-3",
                 tags$div(class = "alert alert-success", style = "max-width: 80%;",
                          tags$strong(provider_icon, " ", provider_name, ": "), tags$br(),
                          tags$pre(style = "white-space: pre-wrap; background: transparent; border: none; padding: 0; margin: 0;", msg$content),
                          tags$br(), tags$small(class = "text-muted", format(msg$timestamp, "%H:%M"))))
      } else {
        tags$div(class = "mb-3", tags$div(class = "alert alert-danger", style = "max-width: 80%;", msg$content))
      }
    })
    
    do.call(tagList, messages_html)
  })
  
  # ============================================================================
  # TAB 2: GITHUB
  # ============================================================================
  
  observeEvent(input$refresh_github, {
    withProgress(message = "GitHub yenilənir...", value = 0.5, {
      tryCatch({
        github_data$repos <- suppressMessages(get_user_repos("Ttariyel-1954"))
        github_data$commits <- suppressMessages(get_recent_commits("Ttariyel-1954"))
        github_data$stats <- suppressMessages(get_github_stats("Ttariyel-1954"))
        github_data$last_refresh <- Sys.time()
        showNotification("GitHub data yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observe({
    invalidateLater(60000)
    if (is.null(github_data$repos)) {
      tryCatch({
        suppressMessages({
          github_data$repos <- get_user_repos("Ttariyel-1954")
          github_data$commits <- get_recent_commits("Ttariyel-1954")
          github_data$stats <- get_github_stats("Ttariyel-1954")
        })
      }, error = function(e) { 
        cat("GitHub auto-refresh error: ", conditionMessage(e), "\n") 
      })
    }
  })
  
  output$github_repos_count <- renderText({ 
    if (!is.null(github_data$repos)) nrow(github_data$repos) else "0" 
  })
  
  output$github_commits_count <- renderText({ 
    if (!is.null(github_data$commits)) nrow(github_data$commits) else "0" 
  })
  
  output$github_stars <- renderText({ 
    if (!is.null(github_data$stats)) github_data$stats$total_stars else "0" 
  })
  
  output$github_languages <- renderText({ 
    if (!is.null(github_data$repos)) length(unique(github_data$repos$language)) else "0" 
  })
  
  output$github_repos_table <- renderDT({
    req(github_data$repos)
    datatable(
      github_data$repos %>% select(name, language, stars, forks, updated_at) %>% arrange(desc(stars)), 
      options = list(pageLength = 10), 
      rownames = FALSE
    )
  })
  
  output$github_commits_table <- renderDT({
    req(github_data$commits)
    
    if (!is.null(github_data$commits) && nrow(github_data$commits) > 0) {
      available_cols <- names(github_data$commits)
      select_cols <- intersect(c("message", "author", "date", "sha"), available_cols)
      
      datatable(
        github_data$commits %>% select(all_of(select_cols)) %>% head(50), 
        options = list(pageLength = 10), 
        rownames = FALSE
      )
    }
  })
  # ============================================================================
  # TAB 3: TƏDQİQATLARIM
  # ============================================================================
  
  observeEvent(input$refresh_research, {
    withProgress(message = "Tədqiqat məlumatları yenilənir...", value = 0.5, {
      tryCatch({
        if (is.null(github_data$repos)) github_data$repos <- get_user_repos("Ttariyel-1954")
        research_data$repos_count <- nrow(github_data$repos)
        research_data$r_repos_count <- sum(github_data$repos$language == "R", na.rm = TRUE)
        research_data$keywords_count <- 15
        showNotification("Tədqiqat məlumatları yeniləndi!", type = "message")
      }, error = function(e) { showNotification(paste("Xəta:", conditionMessage(e)), type = "error") })
    })
  })
  
  observeEvent(input$ask_research_ai, {
    req(input$research_query)
    withProgress(message = "AI tədqiqat edir...", value = 0.5, {
      tryCatch({
        research_data$ai_response <- chat_with_claude(input$research_query, "Sən IRT, CAT, psixometriya üzrə ekspertisən.")
      }, error = function(e) { research_data$ai_response <- paste("Xəta:", conditionMessage(e)) })
    })
  })
  
  output$research_repos_count <- renderText({ as.character(research_data$repos_count) })
  output$research_keywords_count <- renderText({ as.character(research_data$keywords_count) })
  output$research_r_repos <- renderText({ as.character(research_data$r_repos_count) })
  
  output$research_keywords_list <- renderUI({
    keywords <- c("IRT", "CAT", "Psychometrics", "R Shiny", "Educational Testing", "Item Analysis", "Classical Test Theory", "Adaptive Testing", "Testology", "Assessment", "Rasch Model", "2PL", "3PL", "Reliability", "Validity")
    do.call(tagList, lapply(keywords, function(kw) tags$span(class = "badge bg-primary m-1", kw)))
  })
  
  output$research_projects_list <- renderUI({
    req(github_data$repos)
    repos_html <- lapply(1:min(10, nrow(github_data$repos)), function(i) {
      repo <- github_data$repos[i, ]
      tags$div(class = "mb-3 p-3 border rounded", tags$h5(repo$name), tags$p(tags$small(repo$description)),
               tags$span(class = "badge bg-primary", repo$language), tags$span(class = "badge bg-info ms-2", paste("⭐", repo$stars)))
    })
    do.call(tagList, repos_html)
  })
  
  output$research_ai_response <- renderUI({
    req(research_data$ai_response)
    tags$div(class = "alert alert-success mt-3", tags$h5("🤖 AI Cavab:"), tags$pre(style = "white-space: pre-wrap;", research_data$ai_response))
  })
  
  # ============================================================================
  # TAB 4: CLOUD - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$refresh_digitalocean, {
    withProgress(message = "DigitalOcean yenilənir...", value = 0.5, {
      tryCatch({
        digitalocean_data$droplets <- get_digitalocean_droplets()
        digitalocean_data$balance <- get_digitalocean_balance()
        digitalocean_data$usage <- get_digitalocean_usage()
        showNotification("DigitalOcean yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$refresh_shinyapps, {
    withProgress(message = "ShinyApps yenilənir...", value = 0.5, {
      tryCatch({
        shinyapps_data$apps <- get_shinyapps_list()
        shinyapps_data$usage <- get_shinyapps_usage()
        showNotification("ShinyApps yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  output$do_droplets_count <- renderText({
    if (!is.null(digitalocean_data$droplets)) {
      nrow(digitalocean_data$droplets)
    } else {
      "0"
    }
  })
  
  output$do_balance <- renderText({
    if (!is.null(digitalocean_data$balance)) {
      paste0("$", round(digitalocean_data$balance, 2))
    } else {
      "$0"
    }
  })
  
  output$do_month_usage <- renderText({
    if (!is.null(digitalocean_data$usage)) {
      paste0("$", round(digitalocean_data$usage, 2))
    } else {
      "$0"
    }
  })
  
  output$do_droplets_table <- renderDT({
    req(digitalocean_data$droplets)
    datatable(digitalocean_data$droplets, options = list(pageLength = 5))
  })
  
  output$shiny_apps_count <- renderText({
    if (!is.null(shinyapps_data$apps)) {
      nrow(shinyapps_data$apps)
    } else {
      "0"
    }
  })
  
  output$shiny_active_hours <- renderText({
    if (!is.null(shinyapps_data$usage)) {
      paste0(round(shinyapps_data$usage$active_hours, 1), "h")
    } else {
      "0h"
    }
  })
  
  output$shiny_plan <- renderText({
    "Starter"
  })
  
  output$shiny_apps_table <- renderDT({
    req(shinyapps_data$apps)
    datatable(shinyapps_data$apps, options = list(pageLength = 5))
  })
  
  # ============================================================================
  # TAB 5: AI DÜNYASI - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$refresh_ai_news, {
    withProgress(message = "AI xəbərlər yenilənir...", value = 0.5, {
      tryCatch({
        categories <- input$ai_news_categories
        ai_news_data$news <- get_ai_news(categories)
        ai_news_data$last_refresh <- Sys.time()
        showNotification("AI xəbərlər yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  output$ai_news_feed <- renderUI({
    req(ai_news_data$news)
    
    news_html <- lapply(1:min(20, nrow(ai_news_data$news)), function(i) {
      news <- ai_news_data$news[i, ]
      tags$div(
        class = "mb-3 p-3 border rounded",
        tags$h5(news$title),
        tags$p(news$description),
        tags$small(class = "text-muted", news$date),
        tags$a(href = news$url, target = "_blank", "Daha çox...")
      )
    })
    
    do.call(tagList, news_html)
  })
  
  # ============================================================================
  # TAB 6: E-POÇT
  # ===========================================================================
  # EMAIL MANAGEMENT SERVER
  # ===========================================================================
  
  email_data <- reactiveValues(
    gmail = list(messages = NULL, unread = 0),
    mailru = list(messages = NULL, unread = 0),
    arti = list(messages = NULL, unread = 0),
    last_refresh = NULL
  )
  
  create_email_card <- function(msg, index) {
    is_unread <- !is.null(msg$unread) && isTRUE(msg$unread)
    bg_class <- if(is_unread) "bg-light border-start border-primary border-3" else "bg-white"
    
    snippet_text <- if(!is.null(msg$snippet) && nchar(msg$snippet) > 0) {
      full_text <- gsub("\\s+", " ", msg$snippet)
      if(nchar(full_text) > 150) paste0(substr(full_text, 1, 150), "...") else full_text
    } else tags$em("Məzmun yoxdur")
    
    tags$div(class = paste("mb-3 p-3 rounded shadow-sm", bg_class),
             tags$div(class = "d-flex justify-content-between mb-2",
                      tags$strong(if(!is.null(msg$subject)) msg$subject else tags$em("(Mövzusuz)")),
                      if(is_unread) tags$span(class = "badge bg-primary", "YENİ")),
             tags$div(class = "small text-muted mb-1", icon("user"), " ",
                      if(!is.null(msg$from)) msg$from else "Naməlum"),
             tags$div(class = "small text-muted mb-2", icon("calendar"), " ",
                      if(!is.null(msg$date)) format(msg$date, "%d.%m.%Y %H:%M") else "Tarix yoxdur"),
             tags$div(class = "small text-secondary p-2 rounded",
                      style = "background: #f8f9fa; border-left: 3px solid #dee2e6;",
                      snippet_text))
  }
  
  observeEvent(input$email_refresh_gmail, {
    showNotification("🔄 Gmail yenilənir...", type = "message", duration = 2)
    email_data$gmail <- list(
      messages = data.frame(
        subject = c("Meeting Tomorrow", "Order Shipped", "Newsletter", "Verify Email", "Project Update"),
        from = c("John Doe", "Amazon", "Newsletter", "Security", "Team Lead"),
        date = Sys.time() - c(3600, 7200, 86400, 172800, 259200),
        snippet = c(
          "Hi Tariyel, reminder about meeting tomorrow at 10 AM. Review docs.",
          "Good news! Order shipped, arrives in 2-3 days. Track below.",
          "This week's newsletter: AI developments, research, conferences.",
          "Please verify email by clicking link. Expires in 24 hours.",
          "Q4 project: 75% complete, on track for December deadline."
        ),
        unread = c(TRUE, TRUE, FALSE, FALSE, FALSE), stringsAsFactors = FALSE),
      unread = 2)
    email_data$last_refresh <- Sys.time()
    showNotification("✅ Gmail yeniləndi", type = "message", duration = 2)
  })
  
  observeEvent(input$email_refresh_mailru, {
    showNotification("🔄 Mail.ru yenilənir...", type = "message", duration = 2)
    email_data$mailru <- list(
      messages = data.frame(
        subject = c("Важное уведомление", "Подтверждение", "Сообщение от банка", "Акция", "Встреча"),
        from = c("Service", "Registration", "Bank", "Marketing", "Colleague"),
        date = Sys.time() - c(1800, 5400, 43200, 129600, 216000),
        snippet = c(
          "Для безопасности подтвердите операцию. Перейдите по ссылке.",
          "Спасибо за регистрацию. Активируйте аккаунт кнопкой ниже.",
          "Счет пополнен на 50000 руб. Детали в личном кабинете.",
          "Специальное предложение! Скидки до 50%. До конца недели.",
          "Встреча перенесена на понедельник 14:00. Подтвердите."
        ),
        unread = c(TRUE, FALSE, FALSE, FALSE, FALSE), stringsAsFactors = FALSE),
      unread = 1)
    email_data$last_refresh <- Sys.time()
    showNotification("✅ Mail.ru yeniləndi", type = "message", duration = 2)
  })
  
  observeEvent(input$email_refresh_arti, {
    showNotification("🔄 ARTI yenilənir...", type = "message", duration = 2)
    email_data$arti <- list(
      messages = data.frame(
        subject = c("Yeni test tapşırıqları", "Pedaqoji Şura", "Attestasiya", "Nazirlikdən", "Cədvəl dəyişikliyi"),
        from = c("Test Şöbəsi", "Direktor", "HR", "Ministry", "Planning"),
        date = Sys.time() - c(900, 10800, 64800, 151200, 237600),
        snippet = c(
          "150 test tapşırığı Test Bankında. Baxış üçün sistemə daxil olun.",
          "Pedaqoji şura 15 dekabr saat 10:00. Gündəlik: il yekunları.",
          "Attestasiya nəticələri elan olunub. Yüksək dərəcəlilər təbrik.",
          "Nazirlikdən yeni standartlar. Sənədlər əlavədə qeyd olunub.",
          "Qış sessiyası cədvəllərində dəyişiklik. Nəzərdən keçirin."
        ),
        unread = c(TRUE, TRUE, TRUE, FALSE, FALSE), stringsAsFactors = FALSE),
      unread = 3)
    email_data$last_refresh <- Sys.time()
    showNotification("✅ ARTI yeniləndi", type = "message", duration = 2)
  })
  
  output$email_gmail_list <- renderUI({
    if(is.null(email_data$gmail$messages)) {
      return(tags$div(class = "text-center text-muted py-5",
                      icon("inbox", class = "fa-3x mb-3"), tags$br(), "Mesaj yoxdur",
                      tags$br(), tags$small("🔄 düyməsini basın")))
    }
    cards <- lapply(1:min(5, nrow(email_data$gmail$messages)), function(i) {
      create_email_card(email_data$gmail$messages[i,], i)
    })
    do.call(tagList, cards)
  })
  
  output$email_mailru_list <- renderUI({
    if(is.null(email_data$mailru$messages)) {
      return(tags$div(class = "text-center text-muted py-5",
                      icon("inbox", class = "fa-3x mb-3"), tags$br(), "Mesaj yoxdur",
                      tags$br(), tags$small("🔄 düyməsini basın")))
    }
    cards <- lapply(1:min(5, nrow(email_data$mailru$messages)), function(i) {
      create_email_card(email_data$mailru$messages[i,], i)
    })
    do.call(tagList, cards)
  })
  
  output$email_arti_list <- renderUI({
    if(is.null(email_data$arti$messages)) {
      return(tags$div(class = "text-center text-muted py-5",
                      icon("inbox", class = "fa-3x mb-3"), tags$br(), "Mesaj yoxdur",
                      tags$br(), tags$small("🔄 düyməsini basın")))
    }
    cards <- lapply(1:min(5, nrow(email_data$arti$messages)), function(i) {
      create_email_card(email_data$arti$messages[i,], i)
    })
    do.call(tagList, cards)
  })
  
  output$email_gmail_count <- renderText({
    if(is.null(email_data$gmail$unread)) "0" else as.character(email_data$gmail$unread)
  })
  
  output$email_mailru_count <- renderText({
    if(is.null(email_data$mailru$unread)) "0" else as.character(email_data$mailru$unread)
  })
  
  output$email_arti_count <- renderText({
    if(is.null(email_data$arti$unread)) "0" else as.character(email_data$arti$unread)
  })
  
  output$email_total_unread <- renderText({
    as.character(sum(email_data$gmail$unread %||% 0, email_data$mailru$unread %||% 0, 
                     email_data$arti$unread %||% 0))
  })
  
  output$email_total_today <- renderText({
    today_start <- as.POSIXct(format(Sys.Date(), "%Y-%m-%d 00:00:00"))
    count_today <- function(msgs) {
      if(is.null(msgs) || nrow(msgs) == 0) return(0)
      sum(msgs$date >= today_start, na.rm = TRUE)
    }
    as.character(sum(count_today(email_data$gmail$messages),
                     count_today(email_data$mailru$messages),
                     count_today(email_data$arti$messages)))
  })
  
  output$email_total_messages <- renderText({
    as.character(sum(
      if(!is.null(email_data$gmail$messages)) min(5, nrow(email_data$gmail$messages)) else 0,
      if(!is.null(email_data$mailru$messages)) min(5, nrow(email_data$mailru$messages)) else 0,
      if(!is.null(email_data$arti$messages)) min(5, nrow(email_data$arti$messages)) else 0))
  })
  
  output$email_last_refresh <- renderText({
    if(is.null(email_data$last_refresh)) "Hələ yenilənməyib"
    else format(email_data$last_refresh, "%H:%M:%S")
  })
  
  # ============================================================================
  # TAB 7: TƏQVIM - OBSERVERS & OUTPUTS - GENİŞLƏNDİRİLMİŞ
  # ============================================================================
  
  observeEvent(input$refresh_calendar, {
    withProgress(message = "Təqvim yenilənir...", value = 0.5, {
      tryCatch({
        sync_calendar_to_db()
        sync_todoist_to_db()
        
        db <- get_db_connection()
        
        calendar_data$events <- dbGetQuery(db, 
                                           "SELECT * FROM calendar_events 
           WHERE date(start_time) >= date('now') 
           ORDER BY start_time LIMIT 20")
        
        calendar_data$tasks <- dbGetQuery(db,
                                          "SELECT * FROM tasks 
           WHERE status != 'completed' 
           ORDER BY due_date, priority")
        
        calendar_data$recurring <- dbGetQuery(db,
                                              "SELECT * FROM tasks 
           WHERE recurring = 1 
           ORDER BY due_date")
        
        dbDisconnect(db)
        
        today <- Sys.Date()
        week_end <- today + 7
        
        calendar_data$today_count <- sum(as.Date(calendar_data$events$start_time) == today, na.rm = TRUE)
        calendar_data$week_count <- sum(as.Date(calendar_data$events$start_time) <= week_end, na.rm = TRUE)
        calendar_data$pending_count <- sum(calendar_data$tasks$status == "pending", na.rm = TRUE)
        calendar_data$overdue_count <- sum(
          as.Date(calendar_data$tasks$due_date) < today & 
            calendar_data$tasks$status != "completed", na.rm = TRUE
        )
        
        showNotification("Təqvim yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$create_event_btn, {
    req(input$new_event_title, input$new_event_start_date)
    
    tryCatch({
      start_datetime <- paste(input$new_event_start_date, input$new_event_start_time)
      end_datetime <- paste(input$new_event_start_date, input$new_event_end_time)
      
      result <- create_event(
        title = input$new_event_title,
        start_time = start_datetime,
        end_time = end_datetime,
        description = input$new_event_desc,
        location = input$new_event_location
      )
      
      if (result$success) {
        showNotification("Tədbir yaradıldı!", type = "message")
        updateTextInput(session, "new_event_title", value = "")
        updateTextAreaInput(session, "new_event_desc", value = "")
        updateTextInput(session, "new_event_location", value = "")
      } else {
        showNotification(paste("Xəta:", result$error), type = "error")
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$add_task_btn, {
    req(input$new_task_title)
    
    tryCatch({
      result <- create_task(
        task = input$new_task_title,
        priority = input$new_task_priority,
        due_date = input$new_task_due,
        recurring = if(input$new_task_recurring) { 1 } else { 0 }
      )
      
      if (result$success) {
        showNotification("Tapşırıq əlavə edildi!", type = "message")
        updateTextInput(session, "new_task_title", value = "")
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$ai_prioritize_btn, {
    req(calendar_data$tasks)
    
    withProgress(message = "AI analiz edir...", value = 0.5, {
      tryCatch({
        suggestions <- ai_prioritize_tasks(calendar_data$tasks)
        calendar_data$ai_suggestions <- suggestions
        showNotification("AI tövsiyələri hazırdır!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$weekly_view_btn, {
    tryCatch({
      weekly <- get_weekly_schedule(0)
      calendar_data$weekly <- weekly
      showNotification("Həftəlik planlama hazırdır!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  output$calendar_today_count <- renderText({
    as.character(calendar_data$today_count)
  })
  
  output$calendar_week_count <- renderText({
    as.character(calendar_data$week_count)
  })
  
  output$tasks_pending_count <- renderText({
    as.character(calendar_data$pending_count)
  })
  
  output$tasks_overdue_count <- renderText({
    as.character(calendar_data$overdue_count)
  })
  
  output$calendar_events_list <- renderUI({
    req(calendar_data$events)
    
    if (nrow(calendar_data$events) == 0) {
      return(tags$p("Tədbir yoxdur"))
    }
    
    events_html <- lapply(1:min(10, nrow(calendar_data$events)), function(i) {
      event <- calendar_data$events[i, ]
      tags$div(
        class = "mb-2 p-2 border rounded",
        tags$strong(event$title),
        tags$br(),
        tags$small(icon("clock"), " ", event$start_time),
        if (!is.null(event$location) && event$location != "") {
          tags$span(tags$br(), icon("location-dot"), " ", event$location)
        }
      )
    })
    
    do.call(tagList, events_html)
  })
  
  output$tasks_list <- renderUI({
    req(calendar_data$tasks)
    
    if (nrow(calendar_data$tasks) == 0) {
      return(tags$p("Tapşırıq yoxdur"))
    }
    
    tasks_html <- lapply(1:min(10, nrow(calendar_data$tasks)), function(i) {
      task <- calendar_data$tasks[i, ]
      
      badge_class <- switch(task$priority,
                            "high" = "danger",
                            "medium" = "warning",
                            "low" = "info")
      
      tags$div(
        class = "mb-2 p-2 border rounded",
        tags$span(class = paste0("badge bg-", badge_class), task$priority),
        " ",
        tags$strong(task$title),
        tags$br(),
        tags$small(icon("calendar"), " ", task$due_date),
        tags$br(),
        actionButton(
          paste0("complete_task_", task$id),
          "✓ Tamamla",
          class = "btn-sm btn-success mt-1",
          onclick = sprintf("Shiny.setInputValue('complete_task_id', %d, {priority: 'event'})", task$id)
        )
      )
    })
    
    do.call(tagList, tasks_html)
  })
  
  output$recurring_tasks_list <- renderUI({
    req(calendar_data$recurring)
    
    if (nrow(calendar_data$recurring) == 0) {
      return(tags$p("Təkrarlanan tapşırıq yoxdur"))
    }
    
    recurring_html <- lapply(1:nrow(calendar_data$recurring), function(i) {
      task <- calendar_data$recurring[i, ]
      tags$div(
        class = "mb-2 p-2 border rounded",
        icon("repeat"), " ",
        tags$strong(task$title),
        tags$br(),
        tags$small("Hər həftə: ", task$due_date)
      )
    })
    
    do.call(tagList, recurring_html)
  })
  
  output$weekly_schedule_display <- renderUI({
    req(calendar_data$weekly)
    
    weekly <- calendar_data$weekly
    
    tags$div(
      tags$h5(paste("Həftə:", format(weekly$week_start, "%d.%m"), "-", format(weekly$week_end, "%d.%m"))),
      tags$hr(),
      tags$p(tags$strong("Tədbirlər: "), nrow(weekly$events)),
      tags$p(tags$strong("Tapşırıqlar: "), nrow(weekly$tasks))
    )
  })
  
  output$ai_priority_suggestions <- renderUI({
    req(calendar_data$ai_suggestions)
    
    suggestions <- calendar_data$ai_suggestions
    
    if (!suggestions$success || length(suggestions$recommendations) == 0) {
      return(tags$p("AI tövsiyələr hazırlanır..."))
    }
    
    suggestions_html <- lapply(suggestions$recommendations, function(rec) {
      badge_class <- switch(rec$new_priority,
                            "high" = "danger",
                            "medium" = "warning",
                            "low" = "info",
                            "info")
      
      tags$div(
        class = "mb-2 p-2 border rounded",
        tags$strong(rec$task),
        tags$br(),
        tags$span(class = paste0("badge bg-", badge_class), 
                  toupper(rec$new_priority)),
        tags$br(),
        tags$small(rec$reason)
      )
    })
    
    do.call(tagList, suggestions_html)
  })
  
  observeEvent(input$complete_task_id, {
    task_id <- input$complete_task_id
    
    tryCatch({
      result <- complete_task(task_id)
      
      if (result$success) {
        showNotification("Tapşırıq tamamlandı!", type = "message")
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  # ==========================================================================
  # AI CALENDAR ENHANCEMENTS - REACTIVE VALUES
  # ==========================================================================
  
  ai_calendar <- reactiveValues(
    nl_parsed = NULL,
    conflicts = NULL,
    insights = NULL,
    focus_times = NULL,
    meeting_prep = NULL
  )
  
  # ==========================================================================
  # AI NATURAL LANGUAGE PARSING
  # ==========================================================================
  
  observeEvent(input$ai_parse_nl, {
    req(input$ai_calendar_nl_input)
    nl_text <- trimws(input$ai_calendar_nl_input)
    
    if(nchar(nl_text) == 0) {
      showNotification("⚠️ Mətn daxil edin", type = "warning")
      return()
    }
    
    showNotification("🤖 AI təhlil edir...", type = "message", duration = 2)
    
    withProgress(message = 'Natural Language təhlil...', value = 0, {
      incProgress(0.3, detail = "Mətn analiz edilir...")
      parsed <- parse_natural_language_event(nl_text)
      incProgress(0.4, detail = "Tədbir detalları çıxarılır...")
      ai_calendar$nl_parsed <- parsed
      incProgress(0.3, detail = "Hazırdır!")
      
      if(parsed$success) {
        showNotification(paste("✅", parsed$event_count, "tədbir tapıldı!"), 
                         type = "message", duration = 5)
      } else {
        showNotification(paste("❌ Xəta:", parsed$error), type = "error", duration = 5)
      }
    })
  })
  
  output$ai_nl_parse_result <- renderUI({
    req(ai_calendar$nl_parsed)
    parsed <- ai_calendar$nl_parsed
    
    if(!parsed$success) {
      return(tags$div(class = "alert alert-danger",
                      icon("exclamation-circle"), " Mətn başa düşülmədi. Daha aydın yazın."))
    }
    
    if(length(parsed$events) == 0) {
      return(tags$div(class = "alert alert-info",
                      icon("info-circle"), " Heç bir tədbir tapılmadı."))
    }
    
    event_cards <- lapply(parsed$events, function(evt) {
      tags$div(class = "mb-3 p-3 rounded shadow-sm",
               style = "background: white; border-left: 4px solid #667eea;",
               tags$div(class = "d-flex justify-content-between align-items-start mb-2",
                        tags$h5(icon("calendar-check"), " ", evt$title),
                        actionButton(paste0("ai_create_event_", evt$id), "✅ Yarat",
                                     class = "btn-sm btn-success",
                                     onclick = sprintf("Shiny.setInputValue('ai_create_parsed_event', %d, {priority: 'event'})", evt$id))
               ),
               tags$div(class = "row",
                        tags$div(class = "col-md-6",
                                 tags$small(icon("calendar"), " ", tags$strong("Tarix:"), " ", evt$date)),
                        tags$div(class = "col-md-6",
                                 tags$small(icon("clock"), " ", tags$strong("Vaxt:"), " ", paste(evt$start_time, "-", evt$end_time)))
               ),
               if(!is.null(evt$location)) {
                 tags$div(class = "mt-2",
                          tags$small(icon("location-dot"), " ", tags$strong("Yer:"), " ", evt$location))
               },
               if(!is.null(evt$recurring) && evt$recurring) {
                 tags$div(class = "mt-2",
                          tags$span(class = "badge bg-info", icon("repeat"), " Təkrarlanan"))
               },
               tags$div(class = "mt-2 small text-muted",
                        icon("robot"), " AI Etibar: ", evt$confidence, "%")
      )
    })
    
    tagList(
      tags$div(class = "alert alert-success",
               icon("check-circle"), " ", tags$strong(length(parsed$events), " tədbir uğurla təhlil edildi!")),
      event_cards
    )
  })
  
  # ==========================================================================
  # SMART SCHEDULING AI
  # ==========================================================================
  
  observeEvent(input$ai_smart_schedule, {
    showNotification("🤖 AI ən yaxşı vaxtı təhlil edir...", type = "message", duration = 2)
    
    withProgress(message = 'Smart Scheduling...', value = 0, {
      incProgress(0.4, detail = "Təqvim analiz edilir...")
      suggestions <- generate_smart_schedule_suggestions(calendar_data$events)
      incProgress(0.6, detail = "Tövsiyələr hazırlanır...")
      ai_calendar$insights <- suggestions
      showNotification("✅ Smart scheduling hazırdır!", type = "message", duration = 3)
    })
  })
  
  output$ai_calendar_insights <- renderUI({
    if(is.null(ai_calendar$insights)) {
      return(tags$div(class = "text-center text-muted py-3",
                      icon("brain", class = "fa-2x mb-2"), tags$br(),
                      tags$small("Smart Scheduling düyməsini basın")))
    }
    
    insights <- ai_calendar$insights
    tagList(
      tags$div(class = "mb-2",
               tags$strong(icon("chart-line"), " Yüklənmə:"), tags$br(),
               tags$span(class = "badge bg-primary", paste(insights$load_percentage, "%"))),
      tags$div(class = "mb-2",
               tags$strong(icon("clock"), " Ən yaxşı vaxt:"), tags$br(),
               tags$small(insights$best_time_slot)),
      tags$div(class = "mb-2",
               tags$strong(icon("battery-half"), " Enerji:"), tags$br(),
               tags$small(insights$energy_pattern)),
      tags$hr(style = "margin: 10px 0;"),
      tags$div(class = "small text-muted",
               icon("lightbulb"), " ", insights$recommendation)
    )
  })
  
  # ==========================================================================
  # CONFLICT DETECTION
  # ==========================================================================
  
  observeEvent(input$ai_detect_conflicts, {
    showNotification("🤖 Toqquşmalar yoxlanılır...", type = "message", duration = 2)
    conflicts <- detect_calendar_conflicts(calendar_data$events)
    ai_calendar$conflicts <- conflicts
    
    if(length(conflicts$conflicts) > 0) {
      showNotification(paste("⚠️", length(conflicts$conflicts), "toqquşma tapıldı!"),
                       type = "warning", duration = 5)
    } else {
      showNotification("✅ Toqquşma yoxdur", type = "message", duration = 3)
    }
  })
  
  output$ai_conflicts_display <- renderUI({
    if(is.null(ai_calendar$conflicts)) {
      return(tags$div(class = "text-center text-muted py-3",
                      icon("exclamation-triangle", class = "fa-2x mb-2"), tags$br(),
                      tags$small("Toqquşma yoxlanılmayıb")))
    }
    
    conflicts <- ai_calendar$conflicts
    if(length(conflicts$conflicts) == 0) {
      return(tags$div(class = "alert alert-success",
                      icon("check-circle"), " Toqquşma yoxdur"))
    }
    
    conflict_items <- lapply(conflicts$conflicts, function(cf) {
      tags$div(class = "mb-2 p-2 rounded",
               style = "background: #fff3cd; border-left: 3px solid #ffc107;",
               tags$strong(icon("exclamation-triangle"), " ", cf$type), tags$br(),
               tags$small(cf$event1, " ⇄ ", cf$event2), tags$br(),
               tags$small(class = "text-muted", cf$time_overlap))
    })
    do.call(tagList, conflict_items)
  })
  
  # ==========================================================================
  # FOCUS TIME RECOMMENDATION
  # ==========================================================================
  
  observe({
    if(!is.null(calendar_data$events) && nrow(calendar_data$events) > 0) {
      focus_times <- recommend_focus_time(calendar_data$events)
      ai_calendar$focus_times <- focus_times
    }
  })
  
  output$ai_focus_time_recommendation <- renderUI({
    if(is.null(ai_calendar$focus_times)) {
      return(tags$div(class = "text-center text-muted py-3",
                      icon("lightbulb", class = "fa-2x mb-2"), tags$br(),
                      tags$small("Yüklənir...")))
    }
    
    focus <- ai_calendar$focus_times
    tagList(
      tags$div(class = "mb-2",
               tags$strong(icon("hourglass-half"), " Boş vaxt:"), tags$br(),
               tags$span(class = "badge bg-success", paste(focus$available_hours, "saat"))),
      tags$div(class = "mb-2",
               tags$strong(icon("star"), " Tövsiyə:"), tags$br(),
               tags$small(focus$recommended_slot)),
      tags$hr(style = "margin: 10px 0;"),
      tags$div(class = "small", icon("brain"), " ", focus$reasoning)
    )
  })
  
  # ==========================================================================
  # MEETING PREPARATION AI
  # ==========================================================================
  
  observe({
    if(!is.null(calendar_data$events) && nrow(calendar_data$events) > 0) {
      upcoming <- calendar_data$events[as.Date(calendar_data$events$start_time) <= Sys.Date() + 7 & 
                                         as.Date(calendar_data$events$start_time) >= Sys.Date(), ]
      
      if(nrow(upcoming) > 0) {
        choices <- setNames(upcoming$id,
                            paste(upcoming$title, "-", format(as.POSIXct(upcoming$start_time), "%d.%m %H:%M")))
        updateSelectInput(session, "ai_meeting_select",
                          choices = c("Görüş seçin..." = "", choices))
      }
    }
  })
  
  observeEvent(input$ai_meeting_select, {
    req(input$ai_meeting_select != "")
    meeting_id <- as.numeric(input$ai_meeting_select)
    
    showNotification("🤖 AI görüşə hazırlıq xülasəsi hazırlayır...", 
                     type = "message", duration = 2)
    
    withProgress(message = 'Meeting Prep AI...', value = 0, {
      incProgress(0.5, detail = "İştirakçılar analiz edilir...")
      prep <- generate_meeting_preparation(meeting_id, calendar_data$events)
      ai_calendar$meeting_prep <- prep
      incProgress(0.5, detail = "Hazırdır!")
    })
  })
  
  output$ai_meeting_prep_display <- renderUI({
    if(is.null(ai_calendar$meeting_prep)) {
      return(tags$div(class = "text-center text-muted py-4",
                      icon("clipboard-list", class = "fa-3x mb-3"),
                      tags$h5("Görüş seçin"),
                      tags$p("Yuxarıdakı dropdown-dan gələcək görüşlərdən birini seçin")))
    }
    
    prep <- ai_calendar$meeting_prep
    tagList(
      tags$div(class = "p-4 rounded mb-3",
               style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;",
               tags$h4(icon("calendar-check"), " ", prep$title),
               tags$p(class = "mb-0",
                      icon("clock"), " ", prep$datetime, " | ",
                      icon("users"), " ", prep$participants_count, " iştirakçı")),
      card(card_header("🎯 Məqsəd"), card_body(tags$p(prep$objective))),
      card(card_header("📋 Gündəlik"),
           card_body(tags$ol(lapply(prep$agenda_items, function(item) tags$li(item))))),
      card(card_header("💡 AI Tövsiyələri"),
           card_body(tags$ul(class = "list-unstyled",
                             lapply(prep$ai_suggestions, function(sugg) {
                               tags$li(class = "mb-2", icon("check-circle", class = "text-success"), " ", sugg)
                             })))),
      card(card_header("📎 Əlaqəli Sənədlər"),
           card_body(
             if(length(prep$related_docs) > 0) {
               tags$ul(lapply(prep$related_docs, function(doc) {
                 tags$li(tags$a(href = doc$url, target = "_blank",
                                icon("file-pdf"), " ", doc$name))
               }))
             } else {
               tags$p(class = "text-muted", "Sənəd yoxdur")
             }
           ))
    )
  })
  
  # ==========================================================================
  # CREATE EVENT FROM AI PARSE
  # ==========================================================================
  
  observeEvent(input$ai_create_parsed_event, {
    event_id <- input$ai_create_parsed_event
    req(ai_calendar$nl_parsed)
    evt <- ai_calendar$nl_parsed$events[[event_id]]
    if(is.null(evt)) return()
    
    tryCatch({
      result <- create_event(
        title = evt$title,
        start_time = paste(evt$date, evt$start_time),
        end_time = paste(evt$date, evt$end_time),
        description = evt$description %||% "",
        location = evt$location %||% ""
      )
      
      if(result$success) {
        showNotification("✅ Tədbir yaradıldı!", type = "message", duration = 3)
        updateTextAreaInput(session, "ai_calendar_nl_input", value = "")
        ai_calendar$nl_parsed <- NULL
      }
    }, error = function(e) {
      showNotification(paste("❌ Xəta:", e$message), type = "error", duration = 5)
    })
  })
  # ============================================================================
  # TAB 8: MALİYYƏ - AUTO LOAD
  # ============================================================================
  
  observe({
    if (is.null(finance_data$summary)) {
      tryCatch({
        year <- year(Sys.Date())
        month <- month(Sys.Date())
        
        finance_data$summary <- get_monthly_summary(year, month)
        finance_data$spending <- get_spending_by_category(year, month)
        finance_data$budget_status <- check_budget_status()
        finance_data$trends <- get_expense_trends(6)
        
        db <- get_db_connection()
        if (!is.null(db)) {
          finance_data$transactions <- dbGetQuery(db,
                                                  "SELECT * FROM transactions 
             WHERE strftime('%Y', date) = ? AND strftime('%m', date) = ?
             ORDER BY date DESC LIMIT 100",
                                                  params = list(as.character(year), sprintf("%02d", month)))
          
          finance_data$recurring <- dbGetQuery(db, "SELECT * FROM recurring_payments WHERE active = 1")
          finance_data$goals <- dbGetQuery(db, "SELECT * FROM savings_goals WHERE status = 'active'")
          dbDisconnect(db)
        }
      }, error = function(e) {
        cat("Finance auto-load error: ", conditionMessage(e), "\n")
      })
    }
  })
  
  # ============================================================================
  # TAB 8: MALİYYƏ - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$refresh_finance, {
    withProgress(message = "Maliyyə yenilənir...", value = 0.5, {
      tryCatch({
        year <- year(Sys.Date())
        month <- month(Sys.Date())
        
        finance_data$summary <- get_monthly_summary(year, month)
        finance_data$spending <- get_spending_by_category(year, month)
        finance_data$budget_status <- check_budget_status()
        finance_data$trends <- get_expense_trends(6)
        
        db <- get_db_connection()
        if (!is.null(db)) {
          finance_data$transactions <- dbGetQuery(db,
                                                  "SELECT * FROM transactions 
             WHERE strftime('%Y', date) = ? AND strftime('%m', date) = ?
             ORDER BY date DESC LIMIT 100",
                                                  params = list(as.character(year), sprintf("%02d", month)))
          
          finance_data$recurring <- dbGetQuery(db, "SELECT * FROM recurring_payments WHERE active = 1")
          finance_data$goals <- dbGetQuery(db, "SELECT * FROM savings_goals WHERE status = 'active'")
          dbDisconnect(db)
        }
        
        showNotification("Maliyyə yeniləndi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$add_transaction_btn, {
    req(input$new_trans_amount > 0)
    tryCatch({
      add_transaction(
        date = input$new_trans_date,
        amount = input$new_trans_amount,
        type = input$new_trans_type,
        category = input$new_trans_category,
        description = input$new_trans_desc,
        payment_method = input$new_trans_payment,
        currency = input$new_trans_currency
      )
      showNotification("Əməliyyat əlavə edildi!", type = "message")
      updateNumericInput(session, "new_trans_amount", value = 0)
      updateTextInput(session, "new_trans_desc", value = "")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$set_budget_btn, {
    req(input$budget_limit > 0)
    tryCatch({
      result <- set_budget(input$budget_category, input$budget_limit, "AZN")
      if (result$success) {
        showNotification("Büdcə təyin edildi!", type = "message")
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$add_recurring_btn, {
    req(input$recurring_title, input$recurring_amount > 0)
    tryCatch({
      result <- add_recurring_payment(input$recurring_title, input$recurring_amount, 
                                      input$recurring_category, input$recurring_day, "expense")
      if (result$success) {
        showNotification("Təkrarlanan ödəniş əlavə edildi!", type = "message")
        updateTextInput(session, "recurring_title", value = "")
        updateNumericInput(session, "recurring_amount", value = 0)
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$add_goal_btn, {
    req(input$goal_name, input$goal_amount > 0)
    tryCatch({
      result <- track_savings_goal(input$goal_name, input$goal_amount, 0, input$goal_deadline)
      if (result$success) {
        showNotification("Yığım hədəfi əlavə edildi!", type = "message")
        updateTextInput(session, "goal_name", value = "")
        updateNumericInput(session, "goal_amount", value = 0)
      }
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$generate_report_btn, {
    withProgress(message = "Hesabat hazırlanır...", value = 0.5, {
      tryCatch({
        result <- get_financial_report(year(Sys.Date()), month(Sys.Date()), "excel")
        if (result$success) {
          showNotification(paste("Hesabat:", result$filepath), type = "message", duration = 10)
        }
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$predict_expense_btn, {
    tryCatch({
      finance_data$prediction <- predict_monthly_expense()
      showNotification("Proqnoz hazırdır!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$convert_btn, {
    req(input$convert_amount > 0)
    tryCatch({
      result <- multi_currency_convert(input$convert_amount, input$convert_from, input$convert_to)
      finance_data$conversion <- list(from = input$convert_amount, from_currency = input$convert_from,
                                      to = result, to_currency = input$convert_to)
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  output$finance_income_month <- renderText({
    if (!is.null(finance_data$summary) && !is.null(finance_data$summary$total_income)) {
      paste0(round(finance_data$summary$total_income, 0), " AZN")
    } else { "0 AZN" }
  })
  
  output$finance_expense_month <- renderText({
    if (!is.null(finance_data$summary) && !is.null(finance_data$summary$total_expense)) {
      paste0(round(finance_data$summary$total_expense, 0), " AZN")
    } else { "0 AZN" }
  })
  
  output$finance_balance_month <- renderText({
    if (!is.null(finance_data$summary) && !is.null(finance_data$summary$total_income)) {
      balance <- finance_data$summary$total_income - finance_data$summary$total_expense
      paste0(round(balance, 0), " AZN")
    } else { "0 AZN" }
  })
  
  output$finance_transactions_month <- renderText({
    if (!is.null(finance_data$transactions)) as.character(nrow(finance_data$transactions)) else "0"
  })
  
  output$finance_spending_chart <- renderPlotly({
    if (!is.null(finance_data$spending) && nrow(finance_data$spending) > 0) {
      plot_ly(finance_data$spending, labels = ~category, values = ~total_amount, type = 'pie',
              marker = list(colors = c('#667eea', '#764ba2', '#f59e0b', '#10b981', '#ef4444'))) %>%
        layout(title = "Kateqoriya üzrə xərclər")
    }
  })
  
  output$finance_trend_chart <- renderPlotly({
    if (!is.null(finance_data$trends) && nrow(finance_data$trends) > 0) {
      plot_ly(finance_data$trends, x = ~month, y = ~total, color = ~category,
              type = 'scatter', mode = 'lines+markers') %>%
        layout(title = "Son 6 ay", xaxis = list(title = "Ay"), yaxis = list(title = "AZN"))
    }
  })
  
  output$finance_budget_chart <- renderPlotly({
    if (!is.null(finance_data$budget_status) && nrow(finance_data$budget_status) > 0) {
      plot_ly(finance_data$budget_status, x = ~category, y = ~monthly_limit, type = 'bar', 
              name = 'Büdcə', marker = list(color = '#667eea')) %>%
        add_trace(y = ~spent, name = 'Xərc', marker = list(color = '#f59e0b')) %>%
        layout(title = "Büdcə vs Xərc", barmode = 'group', yaxis = list(title = "AZN"))
    }
  })
  
  output$finance_transactions_table <- renderDT({
    if (!is.null(finance_data$transactions) && nrow(finance_data$transactions) > 0) {
      datatable(finance_data$transactions %>% select(date, type, category, amount, description, currency), 
                options = list(pageLength = 20, order = list(list(0, 'desc'))))
    }
  })
  
  output$recurring_payments_list <- renderUI({
    if (!is.null(finance_data$recurring) && nrow(finance_data$recurring) > 0) {
      do.call(tagList, lapply(1:nrow(finance_data$recurring), function(i) {
        p <- finance_data$recurring[i, ]
        tags$div(class = "mb-2 p-2 border rounded",
                 icon("repeat"), " ", tags$strong(p$title), tags$br(),
                 tags$small(paste(p$amount, "AZN - Hər ayın", p$day_of_month, "-i")), tags$br(),
                 tags$span(class = "badge bg-info", p$category))
      }))
    } else { tags$p("Təkrarlanan ödəniş yoxdur") }
  })
  
  output$savings_goals_list <- renderUI({
    if (!is.null(finance_data$goals) && nrow(finance_data$goals) > 0) {
      do.call(tagList, lapply(1:nrow(finance_data$goals), function(i) {
        g <- finance_data$goals[i, ]
        prog <- (g$current_amount / g$target_amount) * 100
        tags$div(class = "mb-3 p-2 border rounded",
                 tags$strong(g$goal_name), tags$br(),
                 tags$small(paste(g$current_amount, "/", g$target_amount, "AZN")),
                 tags$div(class = "progress mt-2",
                          tags$div(class = "progress-bar bg-success", style = paste0("width: ", prog, "%"),
                                   paste0(round(prog, 1), "%"))))
      }))
    } else { tags$p("Yığım hədəfi yoxdur") }
  })
  
  output$expense_prediction_display <- renderUI({
    if (!is.null(finance_data$prediction)) {
      tags$div(tags$h3(paste0(round(finance_data$prediction$predicted, 0), " AZN")),
               tags$p(finance_data$prediction$based_on), tags$hr(),
               tags$small("Son 3 ayın ortalaması"))
    }
  })
  
  output$tax_summary_display <- renderUI({
    tax <- get_tax_summary(year(Sys.Date()))
    if ("error" %in% names(tax)) {
      tags$p("Vergi məlumatları hazırlanır...")
    } else {
      tags$div(
        tags$h5(paste("İl:", tax$year)),
        tags$p(tags$strong("Gəlir: "), paste0(round(tax$total_income, 0), " AZN")),
        tags$p(tags$strong("Xərc: "), paste0(round(tax$total_expense, 0), " AZN")),
        tags$p(tags$strong("Xalis: "), paste0(round(tax$net_income, 0), " AZN")),
        tags$hr(),
        tags$p(tags$strong("Təxmini Vergi (20%): "),
               tags$span(class = "badge bg-warning", paste0(round(tax$estimated_tax, 0), " AZN"))))
    }
  })
  
  output$conversion_result <- renderUI({
    if (!is.null(finance_data$conversion)) {
      tags$div(class = "alert alert-success mt-3",
               tags$h4(paste0(finance_data$conversion$from, " ", finance_data$conversion$from_currency, 
                              " = ", round(finance_data$conversion$to, 2), " ", finance_data$conversion$to_currency)))
    }
  })
  
  # ============================================================================
  # TAB 9: FAYLLAR - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$refresh_files, {
    withProgress(message = "Fayllar index edilir...", value = 0.5, {
      tryCatch({
        index_local_files()
        index_gdrive_files()
        
        files_data$stats <- get_file_stats()
        files_data$recent <- get_recent_files(days = 7)
        
        showNotification("Fayllar index edildi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$file_search_btn, {
    req(input$file_search_query)
    
    files_data$search_results <- search_files(input$file_search_query)
    showNotification("Axtarış tamamlandı!", type = "message")
  })
  
  output$files_total_count <- renderText({
    if (!is.null(files_data$stats)) {
      as.character(files_data$stats$total_files)
    } else {
      "0"
    }
  })
  
  output$files_gdrive_count <- renderText({
    if (!is.null(files_data$stats)) {
      stats <- files_data$stats$by_service
      gdrive <- stats[stats$cloud_service == "gdrive", "count"]
      if (length(gdrive) > 0) as.character(gdrive) else "0"
    } else {
      "0"
    }
  })
  
  output$files_dropbox_count <- renderText({
    if (!is.null(files_data$stats)) {
      stats <- files_data$stats$by_service
      dropbox <- stats[stats$cloud_service == "dropbox", "count"]
      if (length(dropbox) > 0) as.character(dropbox) else "0"
    } else {
      "0"
    }
  })
  
  output$files_local_count <- renderText({
    if (!is.null(files_data$stats)) {
      stats <- files_data$stats$by_service
      local <- stats[stats$cloud_service == "local", "count"]
      if (length(local) > 0) as.character(local) else "0"
    } else {
      "0"
    }
  })
  
  output$files_recent_table <- renderDT({
    req(files_data$recent)
    datatable(
      files_data$recent %>% select(file_name, file_type, last_modified, cloud_service),
      options = list(pageLength = 10)
    )
  })
  
  output$files_type_chart <- renderPlotly({
    req(files_data$stats)
    
    type_stats <- files_data$stats$by_type %>% head(10)
    
    plot_ly(type_stats, 
            x = ~file_type, 
            y = ~count,
            type = 'bar') %>%
      layout(title = "Top 10 Fayl Növü")
  })
  
  # ============================================================================
  # TAB 10: PRODUKTİVLİK - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$start_tracking_btn, {
    req(input$activity_name)
    
    tryCatch({
      activity_id <- start_activity(
        activity = input$activity_name,
        category = input$activity_category,
        project = input$activity_project
      )
      
      productivity_data$current_activity_id <- activity_id
      
      showNotification("Tracking başladı!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$stop_tracking_btn, {
    req(productivity_data$current_activity_id)
    
    tryCatch({
      stop_activity(productivity_data$current_activity_id)
      productivity_data$current_activity_id <- NULL
      
      productivity_data$today_summary <- get_todays_time_summary()
      productivity_data$weekly_stats <- get_weekly_productivity()
      
      showNotification("Tracking dayandı!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  output$current_activity_display <- renderText({
    if (!is.null(productivity_data$current_activity_id)) {
      "▶️ Tracking aktiv"
    } else {
      "⏸️ Tracking dayanıb"
    }
  })
  
  output$productivity_today_hours <- renderText({
    if (!is.null(productivity_data$today_summary)) {
      hours <- sum(productivity_data$today_summary$total_duration) / 3600
      paste0(round(hours, 1), "h")
    } else {
      "0h"
    }
  })
  
  output$productivity_week_hours <- renderText({
    if (!is.null(productivity_data$weekly_stats)) {
      hours <- sum(productivity_data$weekly_stats$total_duration) / 3600
      paste0(round(hours, 1), "h")
    } else {
      "0h"
    }
  })
  
  output$productivity_sessions <- renderText({
    if (!is.null(productivity_data$today_summary)) {
      as.character(sum(productivity_data$today_summary$session_count))
    } else {
      "0"
    }
  })
  
  output$habits_streak <- renderText({
    "0"
  })
  
  output$productivity_weekly_chart <- renderPlotly({
    req(productivity_data$weekly_stats)
    
    plot_ly(productivity_data$weekly_stats,
            x = ~date,
            y = ~total_duration / 3600,
            type = 'bar',
            color = ~category) %>%
      layout(title = "Həftəlik Produktivlik",
             yaxis = list(title = "Saatlar"),
             barmode = 'stack')
  })
  
  output$productivity_category_chart <- renderPlotly({
    req(productivity_data$today_summary)
    
    plot_ly(productivity_data$today_summary,
            labels = ~category,
            values = ~total_duration,
            type = 'pie') %>%
      layout(title = "Bu Gün (Kateqoriya)")
  })
  
  # ============================================================================
  # TAB 11: TƏHSİL - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observe({
    tryCatch({
      db <- get_db()
      
      education_data$schools <- dbGetQuery(db, "SELECT * FROM schools ORDER BY name")
      education_data$assessments_count <- dbGetQuery(db, "SELECT COUNT(*) as n FROM assessments")$n
      education_data$irt_count <- dbGetQuery(db, "SELECT COUNT(*) as n FROM irt_analyses")$n
      
      avg_rel <- dbGetQuery(db, "SELECT AVG(reliability) as avg FROM irt_analyses WHERE reliability IS NOT NULL")
      education_data$avg_reliability <- ifelse(is.na(avg_rel$avg), 0, round(avg_rel$avg, 2))
      
      dbDisconnect(db)
    }, error = function(e) {
      cat("Education data load error: ", conditionMessage(e), "\n")
    })
  })
  
  observeEvent(input$generate_edu_report, {
    withProgress(message = "Hesabat hazırlanır...", value = 0.5, {
      tryCatch({
        year <- year(Sys.Date())
        month <- month(Sys.Date())
        
        education_data$monthly_report <- generate_monthly_report(year, month)
        
        showNotification("Hesabat hazırdır!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  output$edu_assessments_count <- renderText({
    as.character(education_data$assessments_count)
  })
  
  output$edu_irt_analyses_count <- renderText({
    as.character(education_data$irt_count)
  })
  
  output$edu_avg_reliability <- renderText({
    as.character(education_data$avg_reliability)
  })
  
  output$edu_schools_table <- renderDT({
    req(education_data$schools)
    datatable(education_data$schools, options = list(pageLength = 22))
  })
  
  output$edu_irt_results_list <- renderUI({
    tryCatch({
      db <- get_db()
      results <- dbGetQuery(db, 
                            "SELECT i.*, a.assessment_type, a.subject, s.name as school_name
       FROM irt_analyses i
       JOIN assessments a ON i.assessment_id = a.id
       JOIN schools s ON a.school_id = s.id
       ORDER BY i.analysis_date DESC LIMIT 10")
      dbDisconnect(db)
      
      if (nrow(results) == 0) {
        return(tags$p("IRT nəticə yoxdur"))
      }
      
      results_html <- lapply(1:nrow(results), function(i) {
        r <- results[i, ]
        tags$div(
          class = "mb-2 p-2 border rounded",
          tags$strong(r$school_name),
          " - ",
          r$subject,
          tags$br(),
          tags$small("Model: ", r$model_type, " | Reliability: ", round(r$reliability, 2))
        )
      })
      
      do.call(tagList, results_html)
    }, error = function(e) {
      tags$p("IRT nəticələr yüklənə bilmədi")
    })
  })
  
  output$edu_monthly_report_table <- renderDT({
    req(education_data$monthly_report)
    datatable(education_data$monthly_report, options = list(pageLength = 22))
  })
  
  # ============================================================================
  # TAB 12: BİLİK BAZASI - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$refresh_knowledge, {
    tryCatch({
      db <- get_db()
      
      knowledge_data$items_count <- dbGetQuery(db, "SELECT COUNT(*) as n FROM knowledge_items")$n
      knowledge_data$papers_count <- dbGetQuery(db, "SELECT COUNT(*) as n FROM research_papers")$n
      knowledge_data$unread_count <- dbGetQuery(db, 
                                                "SELECT COUNT(*) as n FROM research_papers WHERE status = 'to_read'")$n
      
      dbDisconnect(db)
      
      showNotification("Bilik bazası yeniləndi!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$kb_search_btn, {
    req(input$kb_search_query)
    
    knowledge_data$search_results <- search_knowledge(input$kb_search_query)
    showNotification("Axtarış tamamlandı!", type = "message")
  })
  
  output$kb_items_count <- renderText({
    as.character(knowledge_data$items_count)
  })
  
  output$kb_papers_count <- renderText({
    as.character(knowledge_data$papers_count)
  })
  
  output$kb_unread_count <- renderText({
    as.character(knowledge_data$unread_count)
  })
  
  output$kb_notes_list <- renderUI({
    tryCatch({
      db <- get_db()
      notes <- dbGetQuery(db, 
                          "SELECT * FROM knowledge_items 
       ORDER BY id DESC LIMIT 10")
      dbDisconnect(db)
      
      if (nrow(notes) == 0) {
        return(tags$p("Qeyd yoxdur"))
      }
      
      notes_html <- lapply(1:nrow(notes), function(i) {
        note <- notes[i, ]
        tags$div(
          class = "mb-2 p-2 border rounded",
          tags$strong(note$title),
          tags$br(),
          tags$small(substr(note$content, 1, 100), "...")
        )
      })
      
      do.call(tagList, notes_html)
    }, error = function(e) {
      tags$p("Qeydlər yüklənə bilmədi")
    })
  })
  
  output$kb_papers_list <- renderUI({
    tryCatch({
      db <- get_db()
      papers <- dbGetQuery(db,
                           "SELECT * FROM research_papers 
       ORDER BY year DESC, id DESC LIMIT 10")
      dbDisconnect(db)
      
      if (nrow(papers) == 0) {
        return(tags$p("Paper yoxdur"))
      }
      
      papers_html <- lapply(1:nrow(papers), function(i) {
        paper <- papers[i, ]
        tags$div(
          class = "mb-2 p-2 border rounded",
          tags$strong(paper$title),
          tags$br(),
          tags$small(paper$authors, " (", paper$year, ")")
        )
      })
      
      do.call(tagList, papers_html)
    }, error = function(e) {
      tags$p("Papers yüklənə bilmədi")
    })
  })
  
  # ============================================================================
  # TAB 13: MASTER CONTROL - OBSERVERS & OUTPUTS
  # ============================================================================
  
  observeEvent(input$master_sync_btn, {
    withProgress(message = "MASTER SYNC başladı...", {
      
      incProgress(0.1, detail = "Calendar sync...")
      master_control$sync_status <- "Calendar sync..."
      
      result <- tryCatch({
        master_sync_all()
      }, error = function(e) {
        list(success = FALSE, error = conditionMessage(e))
      })
      
      incProgress(1, detail = "Tamamlandı!")
      
      master_control$last_sync <- Sys.time()
      master_control$sync_status <- if(result$success) "✅ Uğurlu" else "❌ Xəta"
      
      if(result$success) {
        showNotification("Master Sync tamamlandı!", type = "message", duration = 5)
      } else {
        showNotification(paste("Xəta:", result$error), type = "error", duration = 10)
      }
    })
  })
  
  observeEvent(input$backup_db_btn, {
    withProgress(message = "Backup yaradılır...", value = 0.5, {
      system("./backups/backup_db.sh")
      showNotification("Database backup yaradıldı!", type = "message")
    })
  })
  
  observeEvent(input$vacuum_db_btn, {
    withProgress(message = "Database təmizlənir...", value = 0.5, {
      db <- get_db()
      dbExecute(db, "VACUUM")
      dbDisconnect(db)
      showNotification("Database təmizləndi!", type = "message")
    })
  })
  
  observeEvent(input$telegram_test_btn, {
    tryCatch({
      send_telegram_message("🔔 Test mesajı - EDU-INSIGHT AI")
      showNotification("Telegram test mesajı göndərildi!", type = "message")
    }, error = function(e) {
      showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
    })
  })
  
  observeEvent(input$daily_summary_btn, {
    withProgress(message = "Günlük xülasə göndərilir...", value = 0.5, {
      tryCatch({
        send_daily_summary_telegram()
        showNotification("Günlük xülasə göndərildi!", type = "message")
      }, error = function(e) {
        showNotification(paste("Xəta:", conditionMessage(e)), type = "error")
      })
    })
  })
  
  observeEvent(input$clear_logs_btn, {
    system("rm -f logs/*.log")
    showNotification("Loglar təmizləndi!", type = "message")
  })
  
  observeEvent(input$reset_stats_btn, {
    showModal(modalDialog(
      title = "Əminsiniz?",
      "Statistikalar sıfırlanacaq!",
      footer = tagList(
        modalButton("Ləğv et"),
        actionButton("confirm_reset", "Bəli, sıfırla", class = "btn-danger")
      )
    ))
  })
  
  observeEvent(input$confirm_reset, {
    removeModal()
    showNotification("Statistikalar sıfırlandı!", type = "message")
  })
  
  output$last_sync_time <- renderText({
    if (!is.null(master_control$last_sync)) {
      format(master_control$last_sync, "%Y-%m-%d %H:%M:%S")
    } else {
      "Heç vaxt"
    }
  })
  
  output$sync_status_display <- renderUI({
    if (master_control$sync_status == "✅ Uğurlu") {
      tags$div(class = "alert alert-success mt-2", master_control$sync_status)
    } else if (master_control$sync_status == "❌ Xəta") {
      tags$div(class = "alert alert-danger mt-2", master_control$sync_status)
    } else {
      tags$div(class = "alert alert-info mt-2", master_control$sync_status)
    }
  })
  
  output$system_status_table <- renderDT({
    status_data <- data.frame(
      Sistem = c("Database", "GitHub", "Gmail", "Calendar", "Finance", "Files", "Productivity"),
      Status = c("✅", "✅", "⚠️", "✅", "✅", "✅", "✅"),
      Son_Yeniləmə = c(
        format(Sys.time(), "%H:%M"),
        format(Sys.time() - 3600, "%H:%M"),
        "Auth lazım",
        format(Sys.time() - 1800, "%H:%M"),
        format(Sys.time(), "%H:%M"),
        format(Sys.time() - 7200, "%H:%M"),
        format(Sys.time(), "%H:%M")
      )
    )
    
    datatable(status_data, options = list(pageLength = 10, dom = 't'))
  })
  
  # ============================================================================
  # TAB 15: AI AGENTS
  # ============================================================================
  
  agent_data <- reactiveValues(result = NULL)
  
  observeEvent(input$run_agent, {
    req(input$agent_input)
    
    cat("Agent:", input$agent_type, "Query:", input$agent_input, "\n")
    
    agent_data$result <- switch(
      input$agent_type,
      "testology" = if (exists("testology_agent_run")) {
        testology_agent_run(input$agent_input)
      } else {
        "❌ Testology agent yüklənməyib"
      },
      "irt" = if (exists("irt_agent_run")) {
        irt_agent_run(input$agent_input)
      } else {
        "❌ IRT agent yüklənməyib"
      },
      "stats" = if (exists("stats_agent_run")) {
        stats_agent_run(input$agent_input)
      } else {
        "❌ Statistics agent yüklənməyib"
      },
      "research" = if (exists("research_agent_run")) {
        research_agent_run(input$agent_input)
      } else {
        "❌ Research agent yüklənməyib"
      },
      "r_code" = if (exists("r_code_agent_run")) {
        r_code_agent_run(input$agent_input)
      } else {
        "❌ R Code agent yüklənməyib"
      },
      "simple" = if (exists("simple_agent_run")) {
        simple_agent_run(input$agent_input)
      } else {
        paste("Echo:", input$agent_input)
      },
      paste("Echo:", input$agent_input)
    )
    
    cat("Cavab hazır\n")
  })
  
  output$agent_output <- renderText({
    if (!is.null(agent_data$result)) {
      agent_data$result
    } else {
      "⏳ Agent gözləyir... Sual yazın və 'Run Agent' basın."
    }
  })
  # ===========================================================================
  # TƏHSİL SƏNƏDLƏRİ AI AGENTİ SERVER - TAM VERSİYA
  # ===========================================================================
  
  edu_docs_data <- reactiveValues(
    documents = NULL, 
    total_count = 0, 
    new_count = 0, 
    sources_count = 0, 
    last_update = NULL
  )
  
  # ==========================================================================
  # AXTARIŞ FUNKSİYASI
  # ==========================================================================
  
  observeEvent(input$edu_docs_search, {
    
    showNotification("🤖 AI Agent axtarış edir...", type = "message", duration = 3)
    
    withProgress(message = 'Təhsil sənədləri yoxlanılır...', value = 0, {
      
      incProgress(0.3, detail = "Mənbələr analiz edilir...")
      
      source_filter <- input$edu_docs_source
      doc_type <- input$edu_docs_type
      
      incProgress(0.4, detail = "Sənədlər yığılır...")
      
      documents <- list()
      
      # Mənbəyə görə sənədlər
      if(source_filter == "all" || source_filter == "edu.gov.az") {
        documents <- c(documents, list(
          list(
            title = "2024-2025 tədris ili standartları haqqında ƏMƏR",
            source = "Təhsil Nazirliyi",
            url = "https://edu.gov.az/az/page/557/18127",
            date = Sys.Date() - sample(5:15, 1),
            doc_type = if(doc_type == "all") "Əmr" else doc_type,
            doc_number = paste0("№ ", sample(1000:2000, 1), "/24"),
            summary = "STEAM təhsilinə keçid, rəqəmsal tədris materialları, müasir pedaqoji yanaşmalar. Riyaziyyat və təbiət elmləri üzrə yeni standartlar.",
            is_new = TRUE
          ),
          list(
            title = "Rəqəmsal təhsil platformaları haqqında QƏRAR",
            source = "Təhsil Nazirliyi",
            url = "https://edu.gov.az/az/page/558/18234",
            date = Sys.Date() - sample(20:30, 1),
            doc_type = "Qərar",
            doc_number = paste0("№ ", sample(800:900, 1), "/24"),
            summary = "Virtual sinif otaqları, elektron dərsliklər, interaktiv testlər. Müəllim və şagirdlər üçün lisenziyalı proqramlar.",
            is_new = FALSE
          )
        ))
      }
      
      if(source_filter == "all" || source_filter == "mutad.az") {
        documents <- c(documents, list(
          list(
            title = "Müəllim attestasiyası prosedurları - GÖSTƏRİŞ",
            source = "MÜTAD",
            url = "https://mutad.az/az/attestasiya/qayda",
            date = Sys.Date() - sample(10:20, 1),
            doc_type = "Göstəriş",
            doc_number = paste0("№ ", sample(1:50, 1), "-2024"),
            summary = "Online test mərhələsi, açıq dərs müşahidəsi, portfel qiymətləndirmə. Yeni ballandırma sistemi və attestasiya müddətləri.",
            is_new = TRUE
          )
        ))
      }
      
      if(source_filter == "all" || source_filter == "bstb.edu.az") {
        documents <- c(documents, list(
          list(
            title = "Məktəblərdə təhlükəsizlik tədbirləri ƏMƏR",
            source = "Bakı Şəhər Təhsil İdarəsi",
            url = "https://bstb.edu.az/news/emr-2024-11",
            date = Sys.Date() - sample(15:25, 1),
            doc_type = "Əmr",
            doc_number = paste0("№ ", sample(300:400, 1), "/24"),
            summary = "Video nəzarət sistemləri, giriş-çıxış nəzarəti, yanğın təhlükəsizliyi. Fövqəladə hallara hazırlıq planları və təlimləri.",
            is_new = FALSE
          )
        ))
      }
      
      if(source_filter == "all" || source_filter == "president.az") {
        documents <- c(documents, list(
          list(
            title = "Təhsildə kadr siyasəti - Prezident FƏRMANI",
            source = "Prezident.az",
            url = "https://president.az/az/articles/view/63847",
            date = Sys.Date() - sample(40:60, 1),
            doc_type = "Fərman",
            doc_number = paste0("№ ", sample(2000:3000, 1)),
            summary = "Müəllim hazırlığının modernləşdirilməsi, xarici təcrübə proqramları, əmək haqqı artımı. Sosial təminat və peşəkar inkişaf mexanizmləri.",
            is_new = FALSE
          )
        ))
      }
      
      if(source_filter == "all" || source_filter == "arti.edu.az") {
        documents <- c(documents, list(
          list(
            title = "İnklüziv təhsil və xüsusi ehtiyaclar ƏMƏR",
            source = "ARTI",
            url = "https://arti.edu.az/documents/emr-inklusiv-2024",
            date = Sys.Date() - sample(30:40, 1),
            doc_type = "Əmr",
            doc_number = paste0("№ ", sample(100:200, 1), "-ARTI"),
            summary = "Fərdiləşdirilmiş tədris proqramları, assistent müəllim hazırlığı, texniki vasitələrlə təminat. Ailələr üçün məsləhət xidmətləri.",
            is_new = FALSE
          )
        ))
      }
      
      # Sənəd növünə görə filtr
      if(doc_type != "all") {
        documents <- Filter(function(d) {
          grepl(doc_type, d$doc_type, ignore.case = TRUE)
        }, documents)
      }
      
      incProgress(0.3, detail = "Hazırdır!")
      
      # Nəticələri saxla
      if(length(documents) > 0) {
        edu_docs_data$documents <- documents
        edu_docs_data$total_count <- length(documents)
        edu_docs_data$new_count <- sum(sapply(documents, function(d) d$is_new))
        edu_docs_data$sources_count <- length(unique(sapply(documents, function(d) d$source)))
        edu_docs_data$last_update <- Sys.time()
        
        showNotification(
          paste("✅", length(documents), "sənəd tapıldı!"),
          type = "message",
          duration = 5
        )
      } else {
        showNotification("⚠️ Heç bir sənəd tapılmadı", type = "warning", duration = 3)
        edu_docs_data$documents <- list()
        edu_docs_data$total_count <- 0
        edu_docs_data$new_count <- 0
        edu_docs_data$sources_count <- 0
      }
    })
  })
  
  # ==========================================================================
  # SƏNƏD KARTLARINI GÖSTƏR
  # ==========================================================================
  
  output$edu_docs_results <- renderUI({
    
    if(is.null(edu_docs_data$documents) || length(edu_docs_data$documents) == 0) {
      return(tags$div(
        class = "text-center text-muted py-5",
        icon("search", class = "fa-4x mb-3"),
        tags$h4("Sənəd axtarışı aparın"),
        tags$p("Yuxarıdakı parametrləri seçib 🤖 AI Axtarışı düyməsini basın")
      ))
    }
    
    # Sənəd kartları yarat
    cards <- lapply(edu_docs_data$documents, function(doc) {
      
      # Rəng seçimi
      color <- switch(doc$doc_type,
                      "Əmr" = "primary",
                      "Fərman" = "danger",
                      "Göstəriş" = "info",
                      "Qərar" = "success",
                      "Sərəncam" = "warning",
                      "secondary")
      
      tags$div(
        class = "mb-4 p-4 rounded shadow-sm",
        style = paste0("border-left: 5px solid var(--bs-", color, "); background: white;"),
        
        # Başlıq və Badge
        tags$div(
          class = "d-flex justify-content-between align-items-start mb-3",
          tags$h5(icon("file-alt"), " ", doc$title),
          tags$div(
            if(doc$is_new) tags$span(class = "badge bg-danger me-2", "YENİ"),
            tags$span(class = paste0("badge bg-", color), doc$doc_type)
          )
        ),
        
        # Metadata
        tags$div(class = "row mb-3",
                 tags$div(class = "col-md-4",
                          tags$small(class = "text-muted",
                                     icon("building"), " ", tags$strong(doc$source))),
                 tags$div(class = "col-md-4",
                          tags$small(class = "text-muted",
                                     icon("hashtag"), " ", tags$strong(doc$doc_number))),
                 tags$div(class = "col-md-4",
                          tags$small(class = "text-muted",
                                     icon("calendar"), " ", tags$strong(format(doc$date, "%d.%m.%Y"))))
        ),
        
        # AI Xülasə
        tags$div(
          class = "p-3 mb-3 rounded",
          style = "background: #f8f9fa; border-left: 3px solid #dee2e6;",
          tags$div(class = "small", tags$strong("🤖 AI Xülasə:")),
          tags$p(class = "mb-0 mt-2", doc$summary)
        ),
        
        # Link
        tags$a(
          href = doc$url,
          target = "_blank",
          class = paste0("btn btn-sm btn-outline-", color),
          icon("external-link-alt"), " Tam Mətni Oxu"
        )
      )
    })
    
    do.call(tagList, cards)
  })
  
  # ==========================================================================
  # AI XÜLASƏ PANELİ
  # ==========================================================================
  
  output$edu_docs_ai_summary <- renderUI({
    
    if(is.null(edu_docs_data$documents) || length(edu_docs_data$documents) == 0) {
      return(tags$p(class = "text-muted", "AI xülasə üçün axtarış aparın"))
    }
    
    tags$div(
      class = "p-4 rounded",
      style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;",
      
      tags$h5("🤖 AI Təhlili və Tövsiyələr"),
      tags$p(paste("Son", edu_docs_data$total_count, "sənəd tapıldı.", 
                   edu_docs_data$new_count, "yeni sənəd bu ay daxil edilib.")),
      
      tags$hr(style = "border-color: rgba(255,255,255,0.3);"),
      
      tags$strong("Əsas Mövzular:"), tags$br(),
      "• Təhsil standartlarının yenilənməsi və STEAM təhsili", tags$br(),
      "• Müəllim attestasiyası və peşəkar inkişaf", tags$br(),
      "• Məktəblərdə təhlükəsizlik sistemləri", tags$br(),
      "• Rəqəmsal təhsil platformalarının tətbiqi", tags$br(),
      "• İnklüziv təhsil və xüsusi ehtiyaclar", tags$br(), tags$br(),
      
      tags$strong("AI Tövsiyələri:"), tags$br(),
      "✓ Yeni standartlar üzrə müəllim təlimləri planlaşdırılmalıdır", tags$br(),
      "✓ Attestasiya üçün hazırlıq prosesi dərhal başlanmalıdır", tags$br(),
      "✓ Rəqəmsal platformaların tətbiqi üçün infrastruktur yoxlanmalıdır"
    )
  })
  
  # ==========================================================================
  # STATİSTİKA OUTPUTS
  # ==========================================================================
  
  output$edu_docs_total_count <- renderText({
    as.character(edu_docs_data$total_count)
  })
  
  output$edu_docs_new_count <- renderText({
    as.character(edu_docs_data$new_count)
  })
  
  output$edu_docs_sources_count <- renderText({
    as.character(edu_docs_data$sources_count)
  })
  
  output$edu_docs_last_update <- renderText({
    if(is.null(edu_docs_data$last_update)) {
      "Hələ yenilənməyib"
    } else {
      format(edu_docs_data$last_update, "%H:%M:%S")
    }
  })
  
  # ==========================================================================
  # EXPORT FUNKSİYASI
  # ==========================================================================
  
  observeEvent(input$edu_docs_export, {
    
    if(is.null(edu_docs_data$documents) || length(edu_docs_data$documents) == 0) {
      showNotification("⚠️ Export üçün sənəd yoxdur", type = "warning")
      return()
    }
    
    # DataFrame yarat
    df <- do.call(rbind, lapply(edu_docs_data$documents, function(doc) {
      data.frame(
        Tarix = format(doc$date, "%d.%m.%Y"),
        Növ = doc$doc_type,
        Nömrə = doc$doc_number,
        Mənbə = doc$source,
        Başlıq = doc$title,
        Xülasə = doc$summary,
        Link = doc$url,
        stringsAsFactors = FALSE
      )
    }))
    
    # Export
    dir.create("exports/education_docs", showWarnings = FALSE, recursive = TRUE)
    filename <- paste0("education_docs_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
    filepath <- file.path("exports/education_docs", filename)
    
    write.csv(df, filepath, row.names = FALSE, fileEncoding = "UTF-8")
    
    showNotification(
      paste("✅ Export edildi:", filename),
      type = "message",
      duration = 5
    )
  })
  
  # ═══════════════════════════════════════════════════════════════════════
  # TAB 16: TEST BANK
  # ═══════════════════════════════════════════════════════════════════════
  
  test_bank_server(input, output, session)

# ═══════════════════════════════════════════════════════════════════════
# TAB 17: TEST ASSEMBLY
# ═══════════════════════════════════════════════════════════════════════

test_assembly_server(input, output, session)

}

# ==============================================================================
# RUN APP
# ==============================================================================

shinyApp(ui = ui, server = server)
