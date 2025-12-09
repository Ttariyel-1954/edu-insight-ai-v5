# ==============================================================================
# EMAIL MANAGEMENT TAB - 3 Hesab (Gmail, Mail.ru, ARTI)
# ==============================================================================

# UI HISSƏSI
email_ui <- nav_panel(
  title = tags$span(icon("envelope"), " E-poçt"),
  
  tags$div(class = "container-fluid py-4",
    
    tags$h2("📧 E-poçt İdarəetməsi"),
    tags$p("Üç e-poçt hesabınızın son 5 mesajı"),
    tags$hr(),
    
    # Statistika Kartları
    layout_columns(
      col_widths = c(4, 4, 4),
      
      tags$div(class = "stat-box bg-danger",
        tags$div(class = "stat-number", textOutput("email_gmail_count")),
        tags$div("Gmail Oxunmamış")
      ),
      
      tags$div(class = "stat-box bg-primary",
        tags$div(class = "stat-number", textOutput("email_mailru_count")),
        tags$div("Mail.ru Oxunmamış")
      ),
      
      tags$div(class = "stat-box bg-success",
        tags$div(class = "stat-number", textOutput("email_arti_count")),
        tags$div("ARTI Oxunmamış")
      )
    ),
    
    tags$hr(),
    
    # 3 Sütun: Gmail | Mail.ru | ARTI
    layout_columns(
      col_widths = c(4, 4, 4),
      
      # ===== GMAIL =====
      card(
        card_header(
          tags$div(
            style = "display: flex; justify-content: space-between; align-items: center;",
            tags$div(
              icon("google"), " Gmail",
              tags$br(),
              tags$small(class = "text-muted", "talibovtariyel@gmail.com")
            ),
            actionButton("email_refresh_gmail", "🔄", 
                        class = "btn-sm btn-outline-danger")
          )
        ),
        card_body(
          style = "max-height: 600px; overflow-y: auto;",
          uiOutput("email_gmail_list")
        )
      ),
      
      # ===== MAIL.RU =====
      card(
        card_header(
          tags$div(
            style = "display: flex; justify-content: space-between; align-items: center;",
            tags$div(
              icon("envelope"), " Mail.ru",
              tags$br(),
              tags$small(class = "text-muted", "talibov.tariyel@mail.ru")
            ),
            actionButton("email_refresh_mailru", "🔄",
                        class = "btn-sm btn-outline-primary")
          )
        ),
        card_body(
          style = "max-height: 600px; overflow-y: auto;",
          uiOutput("email_mailru_list")
        )
      ),
      
      # ===== ARTI =====
      card(
        card_header(
          tags$div(
            style = "display: flex; justify-content: space-between; align-items: center;",
            tags$div(
              icon("school"), " ARTI",
              tags$br(),
              tags$small(class = "text-muted", "t.talibov@arti.edu.az")
            ),
            actionButton("email_refresh_arti", "🔄",
                        class = "btn-sm btn-outline-success")
          )
        ),
        card_body(
          style = "max-height: 600px; overflow-y: auto;",
          uiOutput("email_arti_list")
        )
      )
    ),
    
    tags$hr(),
    
    # Ümumi Statistika
    card(
      card_header("📊 Ümumi Statistika"),
      card_body(
        layout_columns(
          col_widths = c(3, 3, 3, 3),
          
          tags$div(
            tags$h3(textOutput("email_total_unread"), style = "color: #dc3545;"),
            tags$p("Ümumi Oxunmamış")
          ),
          
          tags$div(
            tags$h3(textOutput("email_total_today"), style = "color: #0d6efd;"),
            tags$p("Bu Gün Gələn")
          ),
          
          tags$div(
            tags$h3(textOutput("email_total_messages"), style = "color: #198754;"),
            tags$p("Son 5-də Göstərilən")
          ),
          
          tags$div(
            tags$h3(textOutput("email_last_refresh"), style = "color: #6c757d;"),
            tags$p("Son Yeniləmə")
          )
        )
      )
    )
  )
)

# ==============================================================================
# EMAIL MANAGEMENT SERVER LOGIC
# ==============================================================================

email_server <- function(input, output, session) {
  
  # Reactive data stores
  email_data <- reactiveValues(
    gmail = list(messages = NULL, unread = 0),
    mailru = list(messages = NULL, unread = 0),
    arti = list(messages = NULL, unread = 0),
    last_refresh = NULL
  )
  
  # ============================================================================
  # HELPER FUNCTION: Create Email Card
  # ============================================================================
  
  create_email_card <- function(msg, index) {
    
    # Determine if unread
    is_unread <- !is.null(msg$unread) && isTRUE(msg$unread)
    
    # Background and border
    bg_class <- if(is_unread) "bg-light border-start border-primary border-3" else "bg-white"
    
    # Snippet (first 150 chars)
    snippet_text <- if(!is.null(msg$snippet) && nchar(msg$snippet) > 0) {
      full_text <- gsub("\\s+", " ", msg$snippet) # Remove extra spaces
      if(nchar(full_text) > 150) {
        paste0(substr(full_text, 1, 150), "...")
      } else {
        full_text
      }
    } else {
      tags$em("Məzmun yoxdur")
    }
    
    tags$div(
      class = paste("mb-3 p-3 rounded shadow-sm", bg_class),
      
      # Header: Subject + Badge
      tags$div(
        class = "d-flex justify-content-between align-items-start mb-2",
        tags$div(
          style = "flex: 1;",
          tags$strong(
            style = "font-size: 14px; color: #212529;",
            if(!is.null(msg$subject) && nchar(msg$subject) > 0) {
              msg$subject
            } else {
              tags$em("(Mövzusuz)")
            }
          )
        ),
        if(is_unread) {
          tags$span(class = "badge bg-primary", "YENİ")
        }
      ),
      
      # From
      tags$div(
        class = "small text-muted mb-1",
        icon("user"), " ",
        tags$strong(
          if(!is.null(msg$from)) msg$from else "Naməlum"
        )
      ),
      
      # Date
      tags$div(
        class = "small text-muted mb-2",
        icon("calendar"), " ",
        if(!is.null(msg$date)) {
          format(msg$date, "%d.%m.%Y %H:%M")
        } else {
          "Tarix yoxdur"
        }
      ),
      
      # Snippet
      tags$div(
        class = "small text-secondary p-2 rounded",
        style = "background: #f8f9fa; border-left: 3px solid #dee2e6;",
        snippet_text
      )
    )
  }
  
  # ============================================================================
  # GMAIL REFRESH
  # ============================================================================
  
  observeEvent(input$email_refresh_gmail, {
    
    showNotification("🔄 Gmail yenilənir...", type = "message", duration = 2)
    
    tryCatch({
      
      # DEMO DATA (real Gmail API integration lazımdır)
      email_data$gmail <- list(
        messages = data.frame(
          subject = c(
            "Meeting Tomorrow at 10 AM",
            "Your Order Has Shipped",
            "Weekly Newsletter",
            "Action Required: Verify Email",
            "Project Update - Q4 2024"
          ),
          from = c(
            "John Doe <john@example.com>",
            "Amazon <orders@amazon.com>",
            "Newsletter <info@company.com>",
            "Security <noreply@service.com>",
            "Team Lead <lead@company.com>"
          ),
          date = c(
            Sys.time() - 3600,
            Sys.time() - 7200,
            Sys.time() - 86400,
            Sys.time() - 172800,
            Sys.time() - 259200
          ),
          snippet = c(
            "Hi Tariyel, This is a reminder about our meeting scheduled for tomorrow at 10 AM. Please review the attached documents before the meeting.",
            "Good news! Your order #12345 has been shipped and will arrive within 2-3 business days. Track your package using the link below.",
            "Welcome to this week's newsletter! Here are the top stories: AI developments, new research papers, and upcoming conferences.",
            "For your security, please verify your email address by clicking the link below. This link will expire in 24 hours.",
            "Quick update on our Q4 project progress. We've completed 75% of the planned milestones and are on track for the December deadline."
          ),
          unread = c(TRUE, TRUE, FALSE, FALSE, FALSE),
          stringsAsFactors = FALSE
        ),
        unread = 2
      )
      
      email_data$last_refresh <- Sys.time()
      
      showNotification("✅ Gmail yeniləndi", type = "message", duration = 2)
      
    }, error = function(e) {
      showNotification(paste("❌ Gmail xətası:", e$message), type = "error", duration = 5)
    })
  })
  
  # ============================================================================
  # MAIL.RU REFRESH
  # ============================================================================
  
  observeEvent(input$email_refresh_mailru, {
    
    showNotification("🔄 Mail.ru yenilənir...", type = "message", duration = 2)
    
    tryCatch({
      
      # DEMO DATA
      email_data$mailru <- list(
        messages = data.frame(
          subject = c(
            "Важное уведомление",
            "Подтверждение регистрации",
            "Новое сообщение от банка",
            "Акция недели",
            "Встреча перенесена"
          ),
          from = c(
            "Service <service@mail.ru>",
            "Registration <reg@portal.ru>",
            "Bank <info@bank.ru>",
            "Marketing <promo@shop.ru>",
            "Colleague <ivan@company.ru>"
          ),
          date = c(
            Sys.time() - 1800,
            Sys.time() - 5400,
            Sys.time() - 43200,
            Sys.time() - 129600,
            Sys.time() - 216000
          ),
          snippet = c(
            "Уважаемый пользователь, для вашей безопасности необходимо подтвердить последнюю операцию. Пожалуйста, перейдите по ссылке.",
            "Спасибо за регистрацию на нашем портале. Для активации аккаунта нажмите на кнопку ниже.",
            "Ваш счет был успешно пополнен на сумму 50000 руб. Детали операции можно посмотреть в личном кабинете.",
            "Не пропустите специальное предложение этой недели! Скидки до 50% на популярные товары. Акция действует до конца недели.",
            "Добрый день! Наша встреча перенесена с пятницы на понедельник в 14:00. Пожалуйста, подтвердите свое присутствие."
          ),
          unread = c(TRUE, FALSE, FALSE, FALSE, FALSE),
          stringsAsFactors = FALSE
        ),
        unread = 1
      )
      
      email_data$last_refresh <- Sys.time()
      
      showNotification("✅ Mail.ru yeniləndi", type = "message", duration = 2)
      
    }, error = function(e) {
      showNotification(paste("❌ Mail.ru xətası:", e$message), type = "error", duration = 5)
    })
  })
  
  # ============================================================================
  # ARTI REFRESH
  # ============================================================================
  
  observeEvent(input$email_refresh_arti, {
    
    showNotification("🔄 ARTI yenilənir...", type = "message", duration = 2)
    
    tryCatch({
      
      # DEMO DATA
      email_data$arti <- list(
        messages = data.frame(
          subject = c(
            "Yeni test tapşırıqları hazırdır",
            "Pedaqoji Şura iclası - 15 Dekabr",
            "Attestasiya nəticələri",
            "Təhsil Nazirliyindən məktub",
            "İmtahan cədvəlləri dəyişikliyi"
          ),
          from = c(
            "Test Şöbəsi <test@arti.edu.az>",
            "Direktor <director@arti.edu.az>",
            "HR Department <hr@arti.edu.az>",
            "Ministry <info@edu.gov.az>",
            "Planning <plan@arti.edu.az>"
          ),
          date = c(
            Sys.time() - 900,
            Sys.time() - 10800,
            Sys.time() - 64800,
            Sys.time() - 151200,
            Sys.time() - 237600
          ),
          snippet = c(
            "Hörmətli həmkarlar, 2024-cü il dekabrın finalı üçün hazırlanan 150 test tapşırığı Test Bankında yerləşdirilmişdir. Baxış üçün sistemə daxil olun.",
            "Dekabr ayının pedaqoji şurası 15 tarixdə saat 10:00-da keçiriləcək. Gündəlik: il yekunları və yeni il planı. Hamının iştirakı vacibdir.",
            "2024-cü il attestasiya nəticələri elan olunub. Yüksək dərəcə alan müəllimləri təbrik edirik. Təfərrüatlar əlavədədir.",
            "Təhsil Nazirliyi tərəfindən yeni standartlar və tələblər barədə məlumat göndərilib. Sənədlər əlavədə qeyd olunub.",
            "Qış imtahan sessiyası cədvəllərində dəyişiklik edilib. Yenilənmiş cədvəllər sistemdə yerləşdirilib. Nəzərdən keçirin."
          ),
          unread = c(TRUE, TRUE, TRUE, FALSE, FALSE),
          stringsAsFactors = FALSE
        ),
        unread = 3
      )
      
      email_data$last_refresh <- Sys.time()
      
      showNotification("✅ ARTI yeniləndi", type = "message", duration = 2)
      
    }, error = function(e) {
      showNotification(paste("❌ ARTI xətası:", e$message), type = "error", duration = 5)
    })
  })
  
  # ============================================================================
  # RENDER EMAIL LISTS
  # ============================================================================
  
  output$email_gmail_list <- renderUI({
    if(is.null(email_data$gmail$messages) || nrow(email_data$gmail$messages) == 0) {
      return(tags$div(
        class = "text-center text-muted py-5",
        icon("inbox", class = "fa-3x mb-3"),
        tags$br(),
        "Mesaj yoxdur",
        tags$br(),
        tags$small("🔄 düyməsini basaraq yeniləyin")
      ))
    }
    
    messages <- email_data$gmail$messages
    cards <- lapply(1:min(5, nrow(messages)), function(i) {
      create_email_card(messages[i, ], i)
    })
    
    do.call(tagList, cards)
  })
  
  output$email_mailru_list <- renderUI({
    if(is.null(email_data$mailru$messages) || nrow(email_data$mailru$messages) == 0) {
      return(tags$div(
        class = "text-center text-muted py-5",
        icon("inbox", class = "fa-3x mb-3"),
        tags$br(),
        "Mesaj yoxdur",
        tags$br(),
        tags$small("🔄 düyməsini basaraq yeniləyin")
      ))
    }
    
    messages <- email_data$mailru$messages
    cards <- lapply(1:min(5, nrow(messages)), function(i) {
      create_email_card(messages[i, ], i)
    })
    
    do.call(tagList, cards)
  })
  
  output$email_arti_list <- renderUI({
    if(is.null(email_data$arti$messages) || nrow(email_data$arti$messages) == 0) {
      return(tags$div(
        class = "text-center text-muted py-5",
        icon("inbox", class = "fa-3x mb-3"),
        tags$br(),
        "Mesaj yoxdur",
        tags$br(),
        tags$small("🔄 düyməsini basaraq yeniləyin")
      ))
    }
    
    messages <- email_data$arti$messages
    cards <- lapply(1:min(5, nrow(messages)), function(i) {
      create_email_card(messages[i, ], i)
    })
    
    do.call(tagList, cards)
  })
  
  # ============================================================================
  # STATISTICS OUTPUTS
  # ============================================================================
  
  output$email_gmail_count <- renderText({
    if(is.null(email_data$gmail$unread)) "0"
    else as.character(email_data$gmail$unread)
  })
  
  output$email_mailru_count <- renderText({
    if(is.null(email_data$mailru$unread)) "0"
    else as.character(email_data$mailru$unread)
  })
  
  output$email_arti_count <- renderText({
    if(is.null(email_data$arti$unread)) "0"
    else as.character(email_data$arti$unread)
  })
  
  output$email_total_unread <- renderText({
    total <- sum(
      email_data$gmail$unread %||% 0,
      email_data$mailru$unread %||% 0,
      email_data$arti$unread %||% 0
    )
    as.character(total)
  })
  
  output$email_total_today <- renderText({
    today_start <- as.POSIXct(format(Sys.Date(), "%Y-%m-%d 00:00:00"))
    
    count_today <- function(messages) {
      if(is.null(messages) || nrow(messages) == 0) return(0)
      sum(messages$date >= today_start, na.rm = TRUE)
    }
    
    total <- sum(
      count_today(email_data$gmail$messages),
      count_today(email_data$mailru$messages),
      count_today(email_data$arti$messages)
    )
    
    as.character(total)
  })
  
  output$email_total_messages <- renderText({
    total <- sum(
      if(!is.null(email_data$gmail$messages)) min(5, nrow(email_data$gmail$messages)) else 0,
      if(!is.null(email_data$mailru$messages)) min(5, nrow(email_data$mailru$messages)) else 0,
      if(!is.null(email_data$arti$messages)) min(5, nrow(email_data$arti$messages)) else 0
    )
    as.character(total)
  })
  
  output$email_last_refresh <- renderText({
    if(is.null(email_data$last_refresh)) {
      "Hələ yenilənməyib"
    } else {
      format(email_data$last_refresh, "%H:%M:%S")
    }
  })
}
