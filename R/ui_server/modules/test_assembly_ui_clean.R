# ==============================================================================
# TEST ASSEMBLY UI - Köhnə Dizaynla (SQLite)
# ==============================================================================

test_assembly_ui <- nav_panel(
  title = "Test Tərtibat",
  
  tags$head(
    tags$style(HTML("
      .selected-items-box {
        background: #fff3cd;
        border: 2px solid #ffc107;
        border-radius: 5px;
        padding: 15px;
        margin-top: 10px;
      }
      .item-preview {
        background: white;
        border-left: 4px solid #3498db;
        padding: 10px;
        margin: 5px 0;
        border-radius: 3px;
      }
    "))
  ),
  
  tags$div(class = "container-fluid py-4",
    
    tags$h2("📊 Test Tərtibat Sistemi"),
    tags$hr(),
    
    # ============================================================================
    # BÖLMƏ 1: TEST PARAMETRLƏRI
    # ============================================================================
    
    card(
      card_header(tags$h4("1️⃣ Test Parametrlərini Təyin Et")),
      card_body(
        layout_columns(
          col_widths = c(4, 4, 4),
          
          textInput("ta_test_name", "Test Adı:",
                   placeholder = "məs: Riyaziyyat Final Testi"),
          
          textInput("ta_test_code", "Test Kodu:",
                   placeholder = "məs: MATH_FINAL_2024"),
          
          numericInput("ta_time_limit", "Vaxt Limiti (dəqiqə):",
                      value = 60, min = 10, max = 180)
        )
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 2: BÜTÜN TAPŞIRIQLAR
    # ============================================================================
    
    card(
      card_header(tags$h4("2️⃣ Mövcud Tapşırıqlar (Database)")),
      card_body(
        
        layout_columns(
          col_widths = c(3, 3, 3, 3),
          
          selectInput("ta_filter_subject", "Fənn Filtri:",
                     choices = c("Hamısı" = "all"),
                     selected = "all"),
          
          selectInput("ta_filter_difficulty", "Çətinlik Filtri:",
                     choices = c("Hamısı" = "all",
                                "Asan" = "asan",
                                "Orta" = "orta",
                                "Çətin" = "çətin"),
                     selected = "all"),
          
          tags$div(
            tags$h4(textOutput("ta_available_count_display"), 
                   style = "margin-top: 25px; color: #667eea;")
          ),
          
          tags$div(
            actionButton("ta_apply_filters", "🔍 Tətbiq Et",
                        class = "btn-primary",
                        style = "margin-top: 25px; width: 100%;")
          )
        ),
        
        tags$hr(),
        
        layout_columns(
          col_widths = c(9, 3),
          tags$div(),
          tags$div(
            actionButton("ta_select_all_items", "✅ Hamısını Seç",
                        class = "btn-info btn-sm",
                        style = "width: 100%;"),
            tags$br(),
            actionButton("ta_deselect_all_items", "❌ Seçimi Sil",
                        class = "btn-warning btn-sm",
                        style = "width: 100%; margin-top: 5px;")
          )
        ),
        
        tags$br(),
        
        DTOutput("ta_available_items_table"),
        
        tags$br(),
        
        actionButton("ta_add_to_test", "➕ Seçilənləri Testə Əlavə Et",
                    class = "btn-success btn-lg btn-block")
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 3: SEÇİLMİŞ TAPŞIRIQLAR VƏ STATİSTİKA
    # ============================================================================
    
    card(
      card_header(tags$h4("3️⃣ Seçilmiş Tapşırıqlar və Test Göstəriciləri")),
      card_body(
        
        layout_columns(
          col_widths = c(8, 4),
          
          # Sol: Seçilmiş tapşırıqlar cədvəli
          tags$div(
            DTOutput("ta_selected_items_table")
          ),
          
          # Sağ: Statistika və əməliyyatlar
          tags$div(
            tags$div(class = "selected-items-box",
              tags$h4("📊 Test Statistikası"),
              uiOutput("ta_test_stats_display"),
              tags$br(),
              actionButton("ta_save_test_btn", "💾 Testi Saxla",
                          class = "btn-success btn-lg btn-block"),
              tags$br(),
              actionButton("ta_clear_test_btn", "🗑️ Hamısını Sil",
                          class = "btn-danger btn-block")
            )
          )
        )
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 4: SAXLANILMIŞ TESTLƏR
    # ============================================================================
    
    card(
      card_header(tags$h4("4️⃣ Saxlanılmış Testlər")),
      card_body(
        
        actionButton("ta_refresh_saved_tests", "🔄 Yenilə",
                    class = "btn-primary"),
        
        tags$br(), tags$br(),
        
        DTOutput("ta_saved_tests_table"),
        
        tags$hr(),
        
        tags$h4("🔍 Test Detalları"),
        uiOutput("ta_test_details_display")
      )
    )
  )
)
