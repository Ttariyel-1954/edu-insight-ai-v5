# ==============================================================================
# ONLINE TESTING SYSTEM - TEST ASSEMBLY PANEL (SQLite versiyası)
# Test formalarını yaratmaq və idarə etmək üçün tam funksional UI
# Əsas: PostgreSQL admin panel dizaynı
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
        border-left: 4px solid #667eea;
        padding: 10px;
        margin: 5px 0;
        border-radius: 3px;
      }
      .stat-card {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 15px;
        border-radius: 8px;
        text-align: center;
        margin-bottom: 10px;
      }
      .stat-card h3 { margin: 0; font-size: 28px; }
      .stat-card p { margin: 5px 0 0 0; opacity: 0.9; font-size: 13px; }
    "))
  ),
  
  tags$div(class = "container-fluid py-4",
    
    tags$h2("📊 Test Tərtibat Sistemi"),
    tags$p("Psixometrik parametrlərə əsaslanan professional test yaradın"),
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
                   placeholder = "məs: Riyaziyyat Final Testi 2024"),
          
          textInput("ta_test_code", "Test Kodu:",
                   placeholder = "məs: MATH_FINAL_2024"),
          
          numericInput("ta_time_limit", "Vaxt Limiti (dəqiqə):",
                      value = 60, min = 10, max = 180, step = 5)
        )
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 2: TAPŞIRIQ SEÇİM MEYARLARİ
    # ============================================================================
    
    card(
      card_header(tags$h4("2️⃣ Tapşırıq Seçim Meyarları")),
      card_body(
        
        # Əsas filtrlər
        layout_columns(
          col_widths = c(3, 3, 3, 3),
          
          selectInput("ta_filter_subject", "Fənn:",
                     choices = c("Hamısı" = "all"),
                     multiple = FALSE),
          
          selectInput("ta_filter_content_area", "Məzmun Sahəsi:",
                     choices = c("Hamısı" = "all"),
                     multiple = TRUE),
          
          selectInput("ta_filter_difficulty", "Çətinlik Səviyyəsi:",
                     choices = c("Hamısı" = "all",
                                "Asan" = "asan",
                                "Orta" = "orta",
                                "Çətin" = "çətin"),
                     multiple = TRUE),
          
          numericInput("ta_target_items", "Hədəf Tapşırıq Sayı:",
                      value = 25, min = 5, max = 100)
        ),
        
        tags$hr(),
        
        # IRT Parametrləri
        layout_columns(
          col_widths = c(6, 6),
          
          card(
            card_body(
              tags$h5("📈 IRT Çətinlik (b)"),
              sliderInput("ta_filter_irt_b", NULL,
                         min = -3, max = 3, 
                         value = c(-2, 2), 
                         step = 0.1),
              tags$small("Aşağı dəyər: asan tapşırıq, Yüksək dəyər: çətin tapşırıq")
            )
          ),
          
          card(
            card_body(
              tags$h5("📊 IRT Diskriminasiya (a)"),
              sliderInput("ta_filter_irt_a", NULL,
                         min = 0.3, max = 2.5,
                         value = c(0.8, 2.0),
                         step = 0.1),
              tags$small("Yüksək dəyər: güclü ayırdedicilik")
            )
          )
        ),
        
        # CTT Parametrləri
        layout_columns(
          col_widths = c(6, 6),
          
          card(
            card_body(
              tags$h5("💯 CTT Çətinlik (P-Value)"),
              sliderInput("ta_filter_ctt_difficulty", NULL,
                         min = 0, max = 1,
                         value = c(0.3, 0.9),
                         step = 0.05),
              tags$small("Düzgün cavab verənlərin nisbəti")
            )
          ),
          
          card(
            card_body(
              tags$h5("📉 CTT Diskriminasiya"),
              sliderInput("ta_filter_ctt_discrimination", NULL,
                         min = 0, max = 1,
                         value = c(0.3, 0.7),
                         step = 0.05),
              tags$small("Point-biserial korrelasiya")
            )
          )
        ),
        
        tags$hr(),
        
        # Tətbiq düyməsi
        layout_columns(
          col_widths = c(9, 3),
          tags$div(),
          actionButton("ta_apply_filters", 
                      "🔍 Filtrləri Tətbiq Et",
                      class = "btn-primary btn-lg",
                      style = "width: 100%;")
        )
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 3: MÖVCUD TAPŞIRIQLAR
    # ============================================================================
    
    card(
      card_header(tags$h4("3️⃣ Mövcud Tapşırıqlar")),
      card_body(
        
        # Statistika kartları
        layout_columns(
          col_widths = c(4, 4, 4),
          
          tags$div(class = "stat-card",
            tags$h3(textOutput("ta_available_count")),
            tags$p("Mövcud Tapşırıq")
          ),
          
          tags$div(class = "stat-card",
            tags$h3(textOutput("ta_selected_count")),
            tags$p("Seçilmiş Tapşırıq")
          ),
          
          tags$div(class = "stat-card",
            tags$h3(textOutput("ta_remaining_count")),
            tags$p("Qalan Yer")
          )
        ),
        
        tags$hr(),
        
        # Seçim düymələri
        layout_columns(
          col_widths = c(6, 3, 3),
          tags$div(),
          actionButton("ta_select_all", 
                      "✅ Hamısını Seç",
                      class = "btn-info",
                      style = "width: 100%;"),
          actionButton("ta_deselect_all",
                      "❌ Seçimi Sil", 
                      class = "btn-warning",
                      style = "width: 100%;")
        ),
        
        tags$br(),
        
        # Tapşırıqlar cədvəli
        DTOutput("ta_available_table"),
        
        tags$br(),
        
        # Əlavə et düyməsi
        actionButton("ta_add_selected",
                    "➕ Seçilənləri Testə Əlavə Et",
                    class = "btn-success btn-lg",
                    style = "width: 100%;")
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 4: SEÇİLMİŞ TAPŞIRIQLAR VƏ STATİSTİKA
    # ============================================================================
    
    card(
      card_header(tags$h4("4️⃣ Test Məzmunu və Statistika")),
      card_body(
        
        layout_columns(
          col_widths = c(8, 4),
          
          # Sol: Seçilmiş tapşırıqlar
          tags$div(
            tags$h4("📋 Seçilmiş Tapşırıqlar"),
            DTOutput("ta_selected_table"),
            tags$br(),
            actionButton("ta_remove_selected",
                        "🗑️ Seçilənləri Sil",
                        class = "btn-danger")
          ),
          
          # Sağ: Statistika
          tags$div(
            tags$div(class = "selected-items-box",
              tags$h4("📊 Test Statistikası"),
              uiOutput("ta_test_statistics"),
              tags$hr(),
              
              # Qrafiklər
              plotlyOutput("ta_difficulty_hist", height = "180px"),
              tags$br(),
              plotlyOutput("ta_discrimination_hist", height = "180px"),
              tags$hr(),
              
              # Əməliyyat düymələri
              actionButton("ta_save_test",
                          "💾 Testi Saxla",
                          class = "btn-success btn-lg",
                          style = "width: 100%;"),
              tags$br(), tags$br(),
              actionButton("ta_clear_all",
                          "🗑️ Hamısını Təmizlə",
                          class = "btn-danger",
                          style = "width: 100%;"),
              tags$br(), tags$br(),
              actionButton("ta_export_test",
                          "📤 Testı Export Et",
                          class = "btn-info",
                          style = "width: 100%;")
            )
          )
        )
      )
    ),
    
    tags$br(),
    
    # ============================================================================
    # BÖLMƏ 5: SAXLANILMIŞ TESTLƏR
    # ============================================================================
    
    card(
      card_header(tags$h4("5️⃣ Saxlanılmış Testlər")),
      card_body(
        
        actionButton("ta_refresh_tests",
                    "🔄 Yenilə",
                    class = "btn-primary"),
        tags$br(), tags$br(),
        
        DTOutput("ta_saved_tests_table"),
        
        tags$hr(),
        
        tags$h4("🔍 Test Detalları"),
        uiOutput("ta_test_details")
      )
    )
  )
)
