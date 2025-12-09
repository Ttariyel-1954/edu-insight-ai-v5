# ==============================================================================
# TEST BANK UI - TAB 16 (SADƏLƏŞDIRILMIŞ)
# ==============================================================================

test_bank_ui <- nav_panel(
  title = tags$span(icon("database"), " Test Bank"),
  
  tags$div(class = "container-fluid py-4",
           
           tags$h2("📊 Test Bank İdarəetmə Sistemi"),
           tags$p("151 tapşırıq | 3 fənn | 11 məzmun sahəsi"),
           
           tags$hr(),
           
           # Statistics Cards
           layout_columns(
             col_widths = c(3, 3, 3, 3),
             
             card(
               card_body(
                 tags$h3(textOutput("tb_total_items"), style="text-align:center; color:#667eea;"),
                 tags$p("Ümumi Tapşırıq", style="text-align:center;")
               )
             ),
             
             card(
               card_body(
                 tags$h3(textOutput("tb_subjects"), style="text-align:center; color:#667eea;"),
                 tags$p("Fənlər", style="text-align:center;")
               )
             ),
             
             card(
               card_body(
                 tags$h3(textOutput("tb_areas"), style="text-align:center; color:#667eea;"),
                 tags$p("Məzmun Sahələri", style="text-align:center;")
               )
             ),
             
             card(
               card_body(
                 tags$h3(textOutput("tb_tests"), style="text-align:center; color:#667eea;"),
                 tags$p("İmtahanlar", style="text-align:center;")
               )
             )
           ),
           
           tags$hr(),
           
           # Statistika
           card(
             card_header(icon("chart-bar"), " Ətraflı Statistika"),
             card_body(
               verbatimTextOutput("tb_statistics")
             )
           ),
           
           tags$hr(),
           
           # Tapşırıqlar cədvəli
           card(
             card_header(icon("table"), " Tapşırıqlar"),
             card_body(
               layout_columns(
                 col_widths = c(3, 3, 3, 3),
                 selectInput("tb_filter_subject", "Fənn:",
                             choices = c("Hamısı" = "all", "Riyaziyyat" = "MATH", 
                                         "Azərbaycan dili" = "AZL", "İngilis dili" = "ENG")),
                 selectInput("tb_filter_difficulty", "Çətinlik:",
                             choices = c("Hamısı" = "all", "Asan" = "asan", 
                                         "Orta" = "orta", "Çətin" = "çətin")),
                 tags$div(),
                 actionButton("tb_apply_filter", "Tətbiq et", class = "btn-primary", style="margin-top:25px;")
               ),
               tags$hr(),
               DTOutput("tb_items_table")
             )
           ),
           
           tags$hr(),
           
           # IRT Plot
           card(
             card_header(icon("chart-line"), " IRT Parametrləri: Difficulty vs Discrimination"),
             card_body(
               plotlyOutput("tb_irt_plot", height = "500px")
             )
           ),
           
           tags$hr(),
           
           # IRT Cədvəl
           card(
             card_header(icon("table"), " IRT Parametrləri - Ətraflı"),
             card_body(
               DTOutput("tb_irt_table")
             )
           ),
           
           tags$hr(),
           
           # Export
           card(
             card_header(icon("download"), " Məlumatları Export Et"),
             card_body(
               layout_columns(
                 col_widths = c(4, 4, 4),
                 selectInput("tb_export_format", "Format:",
                             choices = c("CSV", "JSON")),
                 selectInput("tb_export_subject", "Fənn:",
                             choices = c("Hamısı" = "all", "Riyaziyyat" = "MATH", 
                                         "Azərbaycan dili" = "AZL", "İngilis dili" = "ENG")),
                 downloadButton("tb_download", "Yüklə", class = "btn-success", style="margin-top:25px;")
               )
             )
           )
  )
)