# ==============================================================================
# AI-POWERED CALENDAR & TASKS - ENHANCED VERSION
# Natural Language, Smart Scheduling, Conflict Detection, Meeting Prep AI
# ==============================================================================

# ==============================================================================
# UI ENHANCEMENT - Natural Language Input Panel
# ==============================================================================

calendar_ai_enhancements_ui <- tagList(
  
  # AI Natural Language Panel
  card(
    card_header(
      tags$div(
        style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 10px; margin: -16px -16px 0 -16px;",
        tags$h4(icon("robot"), " AI Təqvim Köməkçisi", style = "margin: 0;"),
        tags$small("Natural language ilə tədbir və tapşırıq yaradın")
      )
    ),
    card_body(
      tags$div(
        style = "background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 20px;",
        
        # Natural Language Input
        textAreaInput("ai_calendar_nl_input", 
                     NULL,
                     placeholder = "Məsələn: 'Sabah saat 14:00-da direktor ilə görüş'\n'Cümə axşamı saat 17:00-da komanda toplantısı'\n'Hər həftə çərşənbə günü test hazırlığı'",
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
        
        # AI Parse Result
        uiOutput("ai_nl_parse_result")
      )
    )
  ),
  
  tags$br(),
  
  # AI Insights Panel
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
  
  # Meeting Preparation AI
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
  )
)

# ==============================================================================
# SERVER LOGIC - AI ENHANCEMENTS
# ==============================================================================

calendar_ai_server <- function(input, output, session, calendar_data) {
  
  # AI state
  ai_calendar <- reactiveValues(
    nl_parsed = NULL,
    conflicts = NULL,
    insights = NULL,
    focus_times = NULL,
    meeting_prep = NULL
  )
  
  # ==========================================================================
  # NATURAL LANGUAGE PARSING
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
      
      # AI-powered NLP (DEMO version - real implementasiyada API istifadə olunacaq)
      parsed <- parse_natural_language_event(nl_text)
      
      incProgress(0.4, detail = "Tədbir detalları çıxarılır...")
      
      ai_calendar$nl_parsed <- parsed
      
      incProgress(0.3, detail = "Hazırdır!")
      
      if(parsed$success) {
        showNotification(
          paste("✅", parsed$event_count, "tədbir tapıldı!"),
          type = "message",
          duration = 5
        )
      } else {
        showNotification(
          paste("❌ Xəta:", parsed$error),
          type = "error",
          duration = 5
        )
      }
    })
  })
  
  output$ai_nl_parse_result <- renderUI({
    
    req(ai_calendar$nl_parsed)
    
    parsed <- ai_calendar$nl_parsed
    
    if(!parsed$success) {
      return(tags$div(
        class = "alert alert-danger",
        icon("exclamation-circle"), " ",
        "Mətn başa düşülmədi. Daha aydın yazın."
      ))
    }
    
    if(length(parsed$events) == 0) {
      return(tags$div(
        class = "alert alert-info",
        icon("info-circle"), " ",
        "Heç bir tədbir tapılmadı."
      ))
    }
    
    # Display parsed events
    event_cards <- lapply(parsed$events, function(evt) {
      tags$div(
        class = "mb-3 p-3 rounded shadow-sm",
        style = "background: white; border-left: 4px solid #667eea;",
        
        tags$div(
          class = "d-flex justify-content-between align-items-start mb-2",
          tags$h5(icon("calendar-check"), " ", evt$title),
          actionButton(
            paste0("ai_create_event_", evt$id),
            "✅ Yarat",
            class = "btn-sm btn-success",
            onclick = sprintf(
              "Shiny.setInputValue('ai_create_parsed_event', %d, {priority: 'event'})",
              evt$id
            )
          )
        ),
        
        tags$div(class = "row",
          tags$div(class = "col-md-6",
            tags$small(icon("calendar"), " ", tags$strong("Tarix:"), " ", evt$date)),
          tags$div(class = "col-md-6",
            tags$small(icon("clock"), " ", tags$strong("Vaxt:"), " ", 
                      paste(evt$start_time, "-", evt$end_time)))
        ),
        
        if(!is.null(evt$location)) {
          tags$div(class = "mt-2",
            tags$small(icon("location-dot"), " ", tags$strong("Yer:"), " ", evt$location))
        },
        
        if(!is.null(evt$recurring)) {
          tags$div(class = "mt-2",
            tags$span(class = "badge bg-info", icon("repeat"), " Təkrarlanan"))
        },
        
        tags$div(class = "mt-2 small text-muted",
          icon("robot"), " AI Etibar: ", evt$confidence, "%")
      )
    })
    
    tagList(
      tags$div(
        class = "alert alert-success",
        icon("check-circle"), " ",
        tags$strong(length(parsed$events), " tədbir uğurla təhlil edildi!")
      ),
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
      
      # Analyze current calendar
      suggestions <- generate_smart_schedule_suggestions(calendar_data$events)
      
      incProgress(0.6, detail = "Tövsiyələr hazırlanır...")
      
      ai_calendar$insights <- suggestions
      
      showNotification("✅ Smart scheduling hazırdır!", type = "message", duration = 3)
    })
  })
  
  output$ai_calendar_insights <- renderUI({
    
    if(is.null(ai_calendar$insights)) {
      return(tags$div(
        class = "text-center text-muted py-3",
        icon("brain", class = "fa-2x mb-2"),
        tags$br(),
        tags$small("Smart Scheduling düyməsini basın")
      ))
    }
    
    insights <- ai_calendar$insights
    
    tagList(
      tags$div(class = "mb-2",
        tags$strong(icon("chart-line"), " Yüklənmə:"),
        tags$br(),
        tags$span(class = "badge bg-primary", paste(insights$load_percentage, "%"))
      ),
      
      tags$div(class = "mb-2",
        tags$strong(icon("clock"), " Ən yaxşı vaxt:"),
        tags$br(),
        tags$small(insights$best_time_slot)
      ),
      
      tags$div(class = "mb-2",
        tags$strong(icon("battery-half"), " Enerji:"),
        tags$br(),
        tags$small(insights$energy_pattern)
      ),
      
      tags$hr(style = "margin: 10px 0;"),
      
      tags$div(class = "small text-muted",
        icon("lightbulb"), " ",
        insights$recommendation
      )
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
      showNotification(
        paste("⚠️", length(conflicts$conflicts), "toqquşma tapıldı!"),
        type = "warning",
        duration = 5
      )
    } else {
      showNotification("✅ Toqquşma yoxdur", type = "message", duration = 3)
    }
  })
  
  output$ai_conflicts_display <- renderUI({
    
    if(is.null(ai_calendar$conflicts)) {
      return(tags$div(
        class = "text-center text-muted py-3",
        icon("exclamation-triangle", class = "fa-2x mb-2"),
        tags$br(),
        tags$small("Toqquşma yoxlanılmayıb")
      ))
    }
    
    conflicts <- ai_calendar$conflicts
    
    if(length(conflicts$conflicts) == 0) {
      return(tags$div(
        class = "alert alert-success",
        icon("check-circle"), " Toqquşma yoxdur"
      ))
    }
    
    # Display conflicts
    conflict_items <- lapply(conflicts$conflicts, function(cf) {
      tags$div(
        class = "mb-2 p-2 rounded",
        style = "background: #fff3cd; border-left: 3px solid #ffc107;",
        tags$strong(icon("exclamation-triangle"), " ", cf$type),
        tags$br(),
        tags$small(cf$event1, " ⇄ ", cf$event2),
        tags$br(),
        tags$small(class = "text-muted", cf$time_overlap)
      )
    })
    
    do.call(tagList, conflict_items)
  })
  
  # ==========================================================================
  # FOCUS TIME RECOMMENDATION
  # ==========================================================================
  
  observe({
    
    # Auto-calculate focus time recommendations
    if(!is.null(calendar_data$events) && nrow(calendar_data$events) > 0) {
      
      focus_times <- recommend_focus_time(calendar_data$events)
      ai_calendar$focus_times <- focus_times
    }
  })
  
  output$ai_focus_time_recommendation <- renderUI({
    
    if(is.null(ai_calendar$focus_times)) {
      return(tags$div(
        class = "text-center text-muted py-3",
        icon("lightbulb", class = "fa-2x mb-2"),
        tags$br(),
        tags$small("Yüklənir...")
      ))
    }
    
    focus <- ai_calendar$focus_times
    
    tagList(
      tags$div(class = "mb-2",
        tags$strong(icon("hourglass-half"), " Boş vaxt:"),
        tags$br(),
        tags$span(class = "badge bg-success", paste(focus$available_hours, "saat"))
      ),
      
      tags$div(class = "mb-2",
        tags$strong(icon("star"), " Tövsiyə:"),
        tags$br(),
        tags$small(focus$recommended_slot)
      ),
      
      tags$hr(style = "margin: 10px 0;"),
      
      tags$div(class = "small",
        icon("brain"), " ",
        focus$reasoning
      )
    )
  })
  
  # ==========================================================================
  # MEETING PREPARATION AI
  # ==========================================================================
  
  # Update meeting selector
  observe({
    
    if(!is.null(calendar_data$events) && nrow(calendar_data$events) > 0) {
      
      # Filter upcoming meetings (next 7 days)
      upcoming <- calendar_data$events %>%
        filter(as.Date(start_time) <= Sys.Date() + 7 & as.Date(start_time) >= Sys.Date())
      
      if(nrow(upcoming) > 0) {
        choices <- setNames(
          upcoming$id,
          paste(upcoming$title, "-", format(as.POSIXct(upcoming$start_time), "%d.%m %H:%M"))
        )
        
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
      
      incProgress(0.5, detail = "İştirakçılar və məqsəd analiz edilir...")
      
      # Generate meeting prep
      prep <- generate_meeting_preparation(meeting_id, calendar_data$events)
      
      ai_calendar$meeting_prep <- prep
      
      incProgress(0.5, detail = "Hazırdır!")
    })
  })
  
  output$ai_meeting_prep_display <- renderUI({
    
    if(is.null(ai_calendar$meeting_prep)) {
      return(tags$div(
        class = "text-center text-muted py-4",
        icon("clipboard-list", class = "fa-3x mb-3"),
        tags$h5("Görüş seçin"),
        tags$p("Yuxarıdakı dropdown-dan gələcək görüşlərdən birini seçin")
      ))
    }
    
    prep <- ai_calendar$meeting_prep
    
    tagList(
      tags$div(
        class = "p-4 rounded mb-3",
        style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;",
        
        tags$h4(icon("calendar-check"), " ", prep$title),
        tags$p(class = "mb-0",
          icon("clock"), " ", prep$datetime, " | ",
          icon("users"), " ", prep$participants_count, " iştirakçı"
        )
      ),
      
      card(
        card_header("🎯 Məqsəd"),
        card_body(tags$p(prep$objective))
      ),
      
      card(
        card_header("📋 Gündəlik"),
        card_body(
          tags$ol(
            lapply(prep$agenda_items, function(item) {
              tags$li(item)
            })
          )
        )
      ),
      
      card(
        card_header("💡 AI Tövsiyələri"),
        card_body(
          tags$ul(
            class = "list-unstyled",
            lapply(prep$ai_suggestions, function(sugg) {
              tags$li(
                class = "mb-2",
                icon("check-circle", class = "text-success"), " ", sugg
              )
            })
          )
        )
      ),
      
      card(
        card_header("📎 Əlaqəli Sənədlər"),
        card_body(
          if(length(prep$related_docs) > 0) {
            tags$ul(
              lapply(prep$related_docs, function(doc) {
                tags$li(
                  tags$a(href = doc$url, target = "_blank",
                        icon("file-pdf"), " ", doc$name)
                )
              })
            )
          } else {
            tags$p(class = "text-muted", "Sənəd yoxdur")
          }
        )
      )
    )
  })
  
  # ==========================================================================
  # CREATE EVENT FROM AI PARSE
  # ==========================================================================
  
  observeEvent(input$ai_create_parsed_event, {
    
    event_id <- input$ai_create_parsed_event
    
    req(ai_calendar$nl_parsed)
    
    # Find the event
    evt <- ai_calendar$nl_parsed$events[[event_id]]
    
    if(is.null(evt)) return()
    
    tryCatch({
      
      # Create event in database
      result <- create_event(
        title = evt$title,
        start_time = paste(evt$date, evt$start_time),
        end_time = paste(evt$date, evt$end_time),
        description = evt$description %||% "",
        location = evt$location %||% ""
      )
      
      if(result$success) {
        showNotification("✅ Tədbir yaradıldı!", type = "message", duration = 3)
        
        # Clear input
        updateTextAreaInput(session, "ai_calendar_nl_input", value = "")
        ai_calendar$nl_parsed <- NULL
        
        # Refresh calendar
        trigger_calendar_refresh()
      }
      
    }, error = function(e) {
      showNotification(paste("❌ Xəta:", e$message), type = "error", duration = 5)
    })
  })
}

# ==============================================================================
# HELPER FUNCTIONS - AI LOGIC
# ==============================================================================

parse_natural_language_event <- function(nl_text) {
  # AI-powered NLP parser (DEMO version)
  # Real implementation: OpenAI API, Anthropic API, or custom NLP model
  
  tryCatch({
    
    lines <- strsplit(nl_text, "\\n")[[1]]
    lines <- lines[nchar(trimws(lines)) > 0]
    
    events <- list()
    
    for(i in seq_along(lines)) {
      line <- trimws(lines[i])
      
      # Extract date
      date <- extract_date_from_text(line)
      
      # Extract time
      times <- extract_time_from_text(line)
      
      # Extract title (remove date/time parts)
      title <- gsub("saat.*", "", line, ignore.case = TRUE)
      title <- gsub("(sabah|bu gün|cümə|çərşənbə|həftə).*?(\\d{1,2}:\\d{2}|\\d{1,2})", "", title, ignore.case = TRUE)
      title <- trimws(title)
      
      # Extract location (if contains "da" or "də")
      location <- NULL
      if(grepl("(\\s+da\\s+|\\s+də\\s+)", line, ignore.case = TRUE)) {
        location_match <- regmatches(line, regexpr("(\\s+da\\s+|\\s+də\\s+).*", line, ignore.case = TRUE))
        if(length(location_match) > 0) {
          location <- trimws(gsub("(\\s+da\\s+|\\s+də\\s+)", "", location_match))
        }
      }
      
      events[[i]] <- list(
        id = i,
        title = title,
        date = date,
        start_time = times$start,
        end_time = times$end,
        location = location,
        recurring = grepl("hər həftə|həftəlik", line, ignore.case = TRUE),
        confidence = 85,
        description = NULL
      )
    }
    
    return(list(
      success = TRUE,
      event_count = length(events),
      events = events
    ))
    
  }, error = function(e) {
    return(list(
      success = FALSE,
      error = e$message,
      events = list()
    ))
  })
}

extract_date_from_text <- function(text) {
  # Extract date from natural language
  
  today <- Sys.Date()
  
  if(grepl("bu gün|bugün", text, ignore.case = TRUE)) {
    return(format(today, "%Y-%m-%d"))
  } else if(grepl("sabah", text, ignore.case = TRUE)) {
    return(format(today + 1, "%Y-%m-%d"))
  } else if(grepl("cümə", text, ignore.case = TRUE)) {
    # Next Friday
    days_until_friday <- (5 - as.numeric(format(today, "%u"))) %% 7
    if(days_until_friday == 0) days_until_friday <- 7
    return(format(today + days_until_friday, "%Y-%m-%d"))
  } else if(grepl("çərşənbə", text, ignore.case = TRUE)) {
    # Next Wednesday
    days_until_wednesday <- (3 - as.numeric(format(today, "%u"))) %% 7
    if(days_until_wednesday == 0) days_until_wednesday <- 7
    return(format(today + days_until_wednesday, "%Y-%m-%d"))
  }
  
  # Default: tomorrow
  return(format(today + 1, "%Y-%m-%d"))
}

extract_time_from_text <- function(text) {
  # Extract time from text
  
  time_pattern <- "(\\d{1,2}):(\\d{2})"
  matches <- gregexpr(time_pattern, text, perl = TRUE)
  times <- regmatches(text, matches)[[1]]
  
  if(length(times) >= 2) {
    return(list(start = times[1], end = times[2]))
  } else if(length(times) == 1) {
    # Default 1 hour meeting
    start_hour <- as.numeric(substr(times[1], 1, 2))
    end_hour <- start_hour + 1
    return(list(
      start = times[1],
      end = sprintf("%02d:%02d", end_hour, as.numeric(substr(times[1], 4, 5)))
    ))
  }
  
  # Default
  return(list(start = "09:00", end = "10:00"))
}

generate_smart_schedule_suggestions <- function(events) {
  # AI-powered scheduling suggestions
  
  if(is.null(events) || nrow(events) == 0) {
    return(list(
      load_percentage = 0,
      best_time_slot = "09:00-10:00",
      energy_pattern = "Yüksək enerji: səhər",
      recommendation = "Təqvim boşdur. İstirahət edin!"
    ))
  }
  
  # Calculate load
  total_hours <- nrow(events)
  working_hours <- 40 # per week
  load_pct <- min(100, round(total_hours / working_hours * 100))
  
  # Analyze time patterns
  event_hours <- as.numeric(format(as.POSIXct(events$start_time), "%H"))
  busy_hours <- table(event_hours)
  
  # Find best time (least busy hour)
  all_hours <- 9:17
  available_hours <- setdiff(all_hours, as.numeric(names(busy_hours)))
  
  if(length(available_hours) > 0) {
    best_hour <- available_hours[1]
    best_slot <- sprintf("%02d:00-%02d:00", best_hour, best_hour + 1)
  } else {
    best_slot <- "Boş vaxt yoxdur"
  }
  
  # Energy pattern (morning person bias)
  if(mean(event_hours, na.rm = TRUE) < 12) {
    energy <- "Yüksək enerji: səhər"
    recommendation <- "Ağır tapşırıqları səhər saatlarına planlayın"
  } else {
    energy <- "Yüksək enerji: günorta"
    recommendation <- "Ağır tapşırıqları günortadan sonraya planlayın"
  }
  
  return(list(
    load_percentage = load_pct,
    best_time_slot = best_slot,
    energy_pattern = energy,
    recommendation = recommendation
  ))
}

detect_calendar_conflicts <- function(events) {
  # Detect overlapping events
  
  if(is.null(events) || nrow(events) < 2) {
    return(list(conflicts = list()))
  }
  
  conflicts <- list()
  
  for(i in 1:(nrow(events) - 1)) {
    for(j in (i + 1):nrow(events)) {
      
      evt1 <- events[i, ]
      evt2 <- events[j, ]
      
      start1 <- as.POSIXct(evt1$start_time)
      end1 <- as.POSIXct(evt1$end_time)
      start2 <- as.POSIXct(evt2$start_time)
      end2 <- as.POSIXct(evt2$end_time)
      
      # Check overlap
      if((start1 < end2) && (start2 < end1)) {
        conflicts[[length(conflicts) + 1]] <- list(
          type = "Toqquşma",
          event1 = evt1$title,
          event2 = evt2$title,
          time_overlap = paste(
            format(max(start1, start2), "%H:%M"),
            "-",
            format(min(end1, end2), "%H:%M")
          )
        )
      }
    }
  }
  
  return(list(conflicts = conflicts))
}

recommend_focus_time <- function(events) {
  # Recommend focus time slots
  
  if(is.null(events) || nrow(events) == 0) {
    return(list(
      available_hours = 8,
      recommended_slot = "09:00-12:00",
      reasoning = "Təqvim boşdur. Səhər saatları məhsuldarlıq üçün idealdır."
    ))
  }
  
  # Calculate available hours
  total_busy <- nrow(events)
  available <- max(0, 8 - total_busy)
  
  # Find largest gap
  event_times <- sort(as.POSIXct(events$start_time))
  
  if(length(event_times) > 0) {
    # Morning slot (before first event)
    first_event <- format(event_times[1], "%H:%M")
    
    recommended <- paste("09:00", first_event, sep = "-")
    reasoning <- "İlk tədbirə qədər dərin iş üçün ideal vaxt."
  } else {
    recommended <- "09:00-12:00"
    reasoning <- "Səhər saatları ən məhsuldar vaxtdır."
  }
  
  return(list(
    available_hours = available,
    recommended_slot = recommended,
    reasoning = reasoning
  ))
}

generate_meeting_preparation <- function(meeting_id, events) {
  # Generate AI-powered meeting preparation
  
  meeting <- events[events$id == meeting_id, ]
  
  if(nrow(meeting) == 0) {
    return(NULL)
  }
  
  # DEMO data (real implementation: analyze meeting context, emails, docs)
  return(list(
    title = meeting$title,
    datetime = format(as.POSIXct(meeting$start_time), "%d.%m.%Y %H:%M"),
    participants_count = sample(3:10, 1),
    objective = "Layihənin cari statusunu müzakirə etmək və növbəti addımları planlaşdırmaq.",
    agenda_items = c(
      "Keçən həftənin icmalı və nailiyyətlər",
      "Qarşıda duran çətinliklər və həll yolları",
      "Resurs tələbləri və büdcə",
      "Növbəti həftə üçün prioritetlər"
    ),
    ai_suggestions = c(
      "Görüşə 5 dəqiqə tez başlayın",
      "Hər mövzu üçün 10 dəqiqə vaxt ayırın",
      "Qərarları dərhal sənədləşdirin",
      "Növbəti addımlar üçün cavabdeh şəxslər təyin edin"
    ),
    related_docs = list(
      list(name = "Q4 Progress Report.pdf", url = "#"),
      list(name = "Budget Overview.xlsx", url = "#")
    )
  ))
}
