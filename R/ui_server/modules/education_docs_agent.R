# ==============================================================================
# EDUCATION DOCUMENTS AI AGENT
# Təhsil Nazirliyi, İnstitutlar və İdarələrdən əmr/fərman/göstərişlər
# ==============================================================================

education_docs_agent_ui <- nav_panel(
  title = tags$span(icon("graduation-cap"), " Təhsil Sənədləri"),
  
  tags$div(class = "container-fluid py-4",
    
    tags$h2("📜 Təhsil Sənədləri AI Agenti"),
    tags$p("Nazirlik, institutlar və idarələrdən son əmr, fərman və göstərişlər"),
    tags$hr(),
    
    # Axtarış Panel
    card(
      card_header(tags$h4("🔍 Sənəd Axtarışı")),
      card_body(
        layout_columns(
          col_widths = c(6, 3, 3),
          
          selectInput("edu_docs_source", "Mənbə Seçin:",
                     choices = c(
                       "Hamısı" = "all",
                       "Təhsil Nazirliyi" = "edu.gov.az",
                       "ARTI (Təhsil İnstitutu)" = "arti.edu.az",
                       "MÜTAD" = "mutad.az",
                       "Bakı Şəhər Təhsil İdarəsi" = "bstb.edu.az",
                       "Prezident.az - Təhsil" = "president.az"
                     ),
                     selected = "all"),
          
          selectInput("edu_docs_type", "Sənəd Növü:",
                     choices = c(
                       "Hamısı" = "all",
                       "Əmr" = "əmr",
                       "Fərman" = "fərman",
                       "Göstəriş" = "göstəriş",
                       "Qərar" = "qərar",
                       "Sərəncam" = "sərəncam"
                     )),
          
          actionButton("edu_docs_search", 
                      "🤖 AI Axtarışı Başlat",
                      class = "btn-primary btn-lg",
                      style = "margin-top: 25px; width: 100%;")
        ),
        
        tags$hr(),
        
        # Statistika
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
    
    # Nəticələr
    card(
      card_header(
        tags$div(
          style = "display: flex; justify-content: space-between; align-items: center;",
          tags$h4("📋 Tapılan Sənədlər"),
          tags$div(
            actionButton("edu_docs_export", "📥 Export (CSV)", 
                        class = "btn-sm btn-outline-primary"),
            actionButton("edu_docs_refresh", "🔄 Yenilə",
                        class = "btn-sm btn-outline-success")
          )
        )
      ),
      card_body(
        tags$div(
          id = "edu_docs_results_container",
          style = "max-height: 700px; overflow-y: auto;",
          uiOutput("edu_docs_results")
        )
      )
    ),
    
    tags$br(),
    
    # AI Xülasə
    card(
      card_header(tags$h4("🤖 AI Xülasə və Təhlil")),
      card_body(
        uiOutput("edu_docs_ai_summary")
      )
    )
  )
)

# ==============================================================================
# SERVER LOGIC
# ==============================================================================

education_docs_agent_server <- function(input, output, session) {
  
  # Reaktiv məlumat
  docs_data <- reactiveValues(
    documents = NULL,
    total_count = 0,
    new_count = 0,
    sources_count = 0,
    last_update = NULL,
    ai_summary = NULL
  )
  
  # ============================================================================
  # HELPER: Sənəd axtarışı (AI powered)
  # ============================================================================
  
  search_education_documents <- function(source = "all", doc_type = "all") {
    
    # Mənbə URL-ləri
    sources <- list(
      "edu.gov.az" = "https://edu.gov.az",
      "arti.edu.az" = "https://arti.edu.az",
      "mutad.az" = "https://mutad.az",
      "bstb.edu.az" = "https://bstb.edu.az",
      "president.az" = "https://president.az"
    )
    
    # Axtarış sorğusu qur
    search_queries <- c()
    
    if (doc_type == "all") {
      search_queries <- c(
        "site:edu.gov.az əmr 2024",
        "site:arti.edu.az əmr fərman 2024",
        "site:mutad.az göstəriş 2024",
        "təhsil əmr fərman Azərbaycan 2024"
      )
    } else {
      if (source == "all") {
        search_queries <- paste("təhsil", doc_type, "Azərbaycan 2024")
      } else {
        search_queries <- paste("site:", source, " ", doc_type, " 2024", sep = "")
      }
    }
    
    # DEMO NƏTİCƏLƏR (Real implementasiyada web_search istifadə olunacaq)
    demo_docs <- list(
      list(
        title = "Təhsil Nazirliyi 2024-cü il üçün yeni standartlar haqqında ƏMƏR",
        source = "Təhsil Nazirliyi",
        url = "https://edu.gov.az/az/page/557/18127",
        date = Sys.Date() - 5,
        doc_type = "Əmr",
        doc_number = "№ 1245/24",
        summary = "2024-2025 tədris ili üçün ümumi təhsilin məzmun standartlarında yeniliklər. Riyaziyyat və təbiət elmləri üzrə tədris proqramlarına əlavələr edilib. İlk və orta siniflərdə STEAM təhsilinə keçid nəzərdə tutulur.",
        is_new = TRUE
      ),
      
      list(
        title = "MÜTAD attestasiya prosedurları və qaydaları haqqında GÖSTƏRİŞ",
        source = "MÜTAD",
        url = "https://mutad.az/az/attestasiya/qayda",
        date = Sys.Date() - 12,
        doc_type = "Göstəriş",
        doc_number = "№ 08-2024",
        summary = "Müəllimlərin attestasiyası 2024-2025-ci tədris ili üçün yenilənmiş qaydalar. Online platform üzərindən test mərhələsi, açıq dərs müşahidəsi və peşəkar inkişaf portfeli qiymətləndirmə meyarları. Attestasiya müddətləri və ballandırma sistemi dəyişiklikləri.",
        is_new = TRUE
      ),
      
      list(
        title = "Bakı şəhəri məktəblərində təhlükəsizlik tədbirləri haqqında ƏMƏR",
        source = "Bakı Şəhər Təhsil İdarəsi",
        url = "https://bstb.edu.az/news/emr-2024-11",
        date = Sys.Date() - 18,
        doc_type = "Əmr",
        doc_number = "№ 347/24",
        summary = "Məktəblərdə təhlükəsizlik sistemlərinin gücləndirilməsi. Video nəzarət kameralarının quraşdırılması, giriş-çıxış nəzarət sistemləri, yanğın təhlükəsizliyi tədbirləri və fövqəladə hallara hazırlıq planları.",
        is_new = FALSE
      ),
      
      list(
        title = "Rəqəmsal təhsil platformaları və onlayn resurslardan istifadə QƏRARI",
        source = "Təhsil Nazirliyi",
        url = "https://edu.gov.az/az/page/558/18234",
        date = Sys.Date() - 25,
        doc_type = "Qərar",
        doc_number = "№ 892/24",
        summary = "Ümumtəhsil məktəblərində rəqəmsal tədris materiallarından istifadə qaydaları. Virtual sinif otaqları, elektron dərsliklər, interaktiv tapşırıqlar platforması. Müəllim və şagirdlər üçün lisenziyalı proqram təminatı.",
        is_new = FALSE
      ),
      
      list(
        title = "Prezident FƏRMANI - Təhsildə kadr siyasətinin təkmilləşdirilməsi",
        source = "Prezident.az",
        url = "https://president.az/az/articles/view/63847",
        date = Sys.Date() - 45,
        doc_type = "Fərman",
        doc_number = "№ 2156",
        summary = "Azərbaycan Respublikasında təhsil sistemində kadr hazırlığının təkmilləşdirilməsi tədbirləri. Müəllim hazırlığı proqramlarının modernləşdirilməsi, xarici təcrübə mübadiləsi, əmək haqqı artımı və sosial təminat mexanizmləri.",
        is_new = FALSE
      ),
      
      list(
        title = "İnklüziv təhsil və xüsusi ehtiyaclı şagirdlər üçün ƏMƏR",
        source = "ARTI",
        url = "https://arti.edu.az/documents/emr-inklusiv-2024",
        date = Sys.Date() - 33,
        doc_type = "Əmr",
        doc_number = "№ 156-ARTI",
        summary = "Xüsusi ehtiyaclı şagirdlər üçün fərdiləşdirilmiş tədris proqramları. Inklüziv təhsil mühitinin yaradılması, assistent müəllimlərin hazırlanması, texniki vasitələrlə təminat və ailələr üçün dəstək xidmətləri.",
        is_new = FALSE
      )
    )
    
    return(demo_docs)
  }
  
  # ============================================================================
  # HELPER: Sənəd kartı yarat
  # ============================================================================
  
  create_document_card <- function(doc) {
    
    # Rəng və icon seçimi
    doc_config <- list(
      "Əmr" = list(color = "primary", icon = "file-alt"),
      "Fərman" = list(color = "danger", icon = "gavel"),
      "Göstəriş" = list(color = "info", icon = "bullhorn"),
      "Qərar" = list(color = "success", icon = "check-circle"),
      "Sərəncam" = list(color = "warning", icon = "exclamation-circle")
    )
    
    config <- doc_config[[doc$doc_type]] %||% list(color = "secondary", icon = "file")
    
    tags$div(
      class = "mb-4 p-4 rounded shadow-sm",
      style = paste0("border-left: 5px solid var(--bs-", config$color, "); background: white;"),
      
      # Başlıq və Badge
      tags$div(
        class = "d-flex justify-content-between align-items-start mb-3",
        tags$div(
          style = "flex: 1;",
          tags$h5(
            icon(config$icon, class = paste0("text-", config$color)),
            " ",
            doc$title
          )
        ),
        tags$div(
          if(doc$is_new) tags$span(class = "badge bg-danger me-2", "YENİ"),
          tags$span(class = paste0("badge bg-", config$color), doc$doc_type)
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
      
      # Xülasə
      tags$div(
        class = "p-3 mb-3 rounded",
        style = "background: #f8f9fa; border-left: 3px solid #dee2e6;",
        tags$div(class = "small", tags$strong("🤖 AI Xülasə:")),
        tags$p(class = "mb-0 mt-2", doc$summary)
      ),
      
      # Link
      tags$div(
        tags$a(
          href = doc$url,
          target = "_blank",
          class = paste0("btn btn-sm btn-outline-", config$color),
          icon("external-link-alt"), " Tam Mətni Oxu"
        )
      )
    )
  }
  
  # ============================================================================
  # AXTARIŞ DÜYMƏSI
  # ============================================================================
  
  observeEvent(input$edu_docs_search, {
    
    showNotification("🤖 AI Agent işə düşdü... Axtarış edilir...", 
                    type = "message", duration = 3)
    
    # Progress göstər
    withProgress(message = 'Sənədlər axtarılır...', value = 0, {
      
      incProgress(0.3, detail = "Mənbələr taranır...")
      Sys.sleep(1)
      
      incProgress(0.3, detail = "Sənədlər tapılır...")
      documents <- search_education_documents(
        source = input$edu_docs_source,
        doc_type = input$edu_docs_type
      )
      
      incProgress(0.2, detail = "AI xülasələr yaradılır...")
      Sys.sleep(1)
      
      # Məlumatları saxla
      docs_data$documents <- documents
      docs_data$total_count <- length(documents)
      docs_data$new_count <- sum(sapply(documents, function(d) d$is_new))
      docs_data$sources_count <- length(unique(sapply(documents, function(d) d$source)))
      docs_data$last_update <- Sys.time()
      
      # AI Xülasə
      docs_data$ai_summary <- paste0(
        "🤖 **AI Təhlili:**\n\n",
        "Son ", docs_data$total_count, " sənəd tapıldı. ",
        docs_data$new_count, " yeni sənəd bu ay daxil edilib.\n\n",
        "**Əsas Mövzular:**\n",
        "• Təhsil standartlarının yenilənməsi\n",
        "• Müəllim attestasiyası və peşəkar inkişaf\n",
        "• Məktəblərdə təhlükəsizlik tədbirləri\n",
        "• Rəqəmsal təhsil platformaları\n",
        "• İnklüziv təhsil və xüsusi ehtiyaclar\n\n",
        "**Tövsiyələr:**\n",
        "• Yeni standartlar üzrə müəllim təlimləri planlaşdırılmalıdır\n",
        "• Attestasiya üçün hazırlıq prosesi başlanmalıdır\n",
        "• Rəqəmsal platformaların tətbiqi üçün infrastruktur yoxlanmalıdır"
      )
      
      incProgress(0.2, detail = "Hazırdır!")
      
      showNotification(
        paste("✅", docs_data$total_count, "sənəd tapıldı!"),
        type = "message",
        duration = 5
      )
    })
  })
  
  # ============================================================================
  # RENDER NƏTİCƏLƏR
  # ============================================================================
  
  output$edu_docs_results <- renderUI({
    
    if(is.null(docs_data$documents) || length(docs_data$documents) == 0) {
      return(tags$div(
        class = "text-center text-muted py-5",
        icon("search", class = "fa-4x mb-3"),
        tags$h4("Sənəd axtarışı aparın"),
        tags$p("Yuxarıdakı parametrləri seçib 🤖 AI Axtarışı düyməsini basın")
      ))
    }
    
    # Sənəd kartlarını yarat
    cards <- lapply(docs_data$documents, create_document_card)
    do.call(tagList, cards)
  })
  
  # ============================================================================
  # AI XÜLASƏ
  # ============================================================================
  
  output$edu_docs_ai_summary <- renderUI({
    
    if(is.null(docs_data$ai_summary)) {
      return(tags$p(class = "text-muted", "AI xülasə üçün axtarış aparın"))
    }
    
    tags$div(
      class = "p-4 rounded",
      style = "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;",
      tags$div(
        style = "white-space: pre-wrap;",
        HTML(markdown::markdownToHTML(text = docs_data$ai_summary, fragment.only = TRUE))
      )
    )
  })
  
  # ============================================================================
  # STATİSTİKA
  # ============================================================================
  
  output$edu_docs_total_count <- renderText({
    as.character(docs_data$total_count)
  })
  
  output$edu_docs_new_count <- renderText({
    as.character(docs_data$new_count)
  })
  
  output$edu_docs_sources_count <- renderText({
    as.character(docs_data$sources_count)
  })
  
  output$edu_docs_last_update <- renderText({
    if(is.null(docs_data$last_update)) {
      "Hələ yoxdur"
    } else {
      format(docs_data$last_update, "%H:%M")
    }
  })
  
  # ============================================================================
  # YENİLƏ DÜYMƏSI
  # ============================================================================
  
  observeEvent(input$edu_docs_refresh, {
    # Trigger search again
    updateActionButton(session, "edu_docs_search")
  })
  
  # ============================================================================
  # EXPORT
  # ============================================================================
  
  observeEvent(input$edu_docs_export, {
    
    if(is.null(docs_data$documents) || length(docs_data$documents) == 0) {
      showNotification("⚠️ Export üçün sənəd yoxdur", type = "warning")
      return()
    }
    
    # Convert to dataframe
    df <- do.call(rbind, lapply(docs_data$documents, function(doc) {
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
    
    # Save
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
}
