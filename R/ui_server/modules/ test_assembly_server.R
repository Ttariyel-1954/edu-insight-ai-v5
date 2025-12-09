# ==============================================================================
# TEST ASSEMBLY SERVER - TAB 17
# ==============================================================================
# Test yaratma və idarəetmə server logic
# ==============================================================================

test_assembly_server <- function(input, output, session) {
  
  # Load database agent
  source("R/agents/database_test_bank_agent.R", local = TRUE)
  
  # ============================================================================
  # REAKTIV DƏYƏRLƏR
  # ============================================================================
  
  rv <- reactiveValues(
    con = NULL,
    subjects = NULL,
    content_areas = NULL,
    all_items = NULL,
    available_items = NULL,
    selected_items = data.frame(),
    selected_rows = NULL,
    saved_tests = data.frame(),
    current_test_id = NULL
  )
  
  # ============================================================================
  # BAZA QOŞULMA VƏ İLKİN YÜKLƏMƏ
  # ============================================================================
  
  observe({
    rv$con <- create_db_connection("data/test_bank.db")
    
    # Fənləri yüklə
    rv$subjects <- dbGetQuery(rv$con, "
      SELECT subject_id, subject_code, subject_name 
      FROM subjects 
      ORDER BY subject_name
    ")
    
    # Məzmun sahələrini yüklə
    rv$content_areas <- dbGetQuery(rv$con, "
      SELECT area_id, subject_id, area_code, area_name
      FROM content_areas
      ORDER BY area_name
    ")
    
    # Bütün aktiv tapşırıqları yüklə
    rv$all_items <- dbGetQuery(rv$con, "
      SELECT 
        ti.item_id, ti.item_code, ti.item_text,
        ti.subject_id, ti.area_id,
        ti.options, ti.correct_answer,
        ti.difficulty_level, ti.p_value, ti.discrimination_index,
        ti.irt_a, ti.irt_b, ti.irt_c, ti.fisher_information,
        s.subject_name, ca.area_name
      FROM test_items ti
      JOIN subjects s ON ti.subject_id = s.subject_id
      JOIN content_areas ca ON ti.area_id = ca.area_id
      WHERE ti.status = 'active'
      ORDER BY ti.item_code
    ")
    
    rv$available_items <- rv$all_items  # <-- BU SƏTİR VARMI YOXLA
    
    # Saxlanılmış testləri yüklə
    load_saved_tests()
    
    # Fənn dropdown-unu yenilə
    subject_choices <- c("Hamısı" = "all", 
                         setNames(rv$subjects$subject_id, rv$subjects$subject_name))
    updateSelectInput(session, "ta_filter_subject", choices = subject_choices)
    
  })
  
  # ============================================================================
  # MƏZMUN SAHƏLƏRİNİ FƏNNƏ GÖRƏ FİLTRLƏ
  # ============================================================================
  
  observeEvent(input$ta_filter_subject, {
    if (!is.null(input$ta_filter_subject) && input$ta_filter_subject != "all") {
      filtered_areas <- rv$content_areas %>%
        filter(subject_id == as.numeric(input$ta_filter_subject))
      
      area_choices <- c("Hamısı" = "all",
                        setNames(filtered_areas$area_id, filtered_areas$area_name))
      
      updateSelectInput(session, "ta_filter_area", choices = area_choices)
    } else {
      area_choices <- c("Hamısı" = "all",
                        setNames(rv$content_areas$area_id, rv$content_areas$area_name))
      
      updateSelectInput(session, "ta_filter_area", choices = area_choices)
    }
  })
  
  # ============================================================================
  # FİLTRLƏRİ TƏTBİQ ET
  # ============================================================================
  
  observeEvent(input$ta_apply_filters, {
    
    req(rv$all_items)
    
    filtered <- rv$all_items
    
    # Fənn filtri
    if (!is.null(input$ta_filter_subject) && input$ta_filter_subject != "all") {
      filtered <- filtered %>%
        filter(subject_id == as.numeric(input$ta_filter_subject))
    }
    
    # Məzmun sahəsi filtri
    if (!is.null(input$ta_filter_area) && length(input$ta_filter_area) > 0 && 
        !"all" %in% input$ta_filter_area) {
      filtered <- filtered %>%
        filter(area_id %in% as.numeric(input$ta_filter_area))
    }
    
    # Çətinlik səviyyəsi
    if (!is.null(input$ta_filter_difficulty) && length(input$ta_filter_difficulty) > 0 &&
        !"all" %in% input$ta_filter_difficulty) {
      filtered <- filtered %>%
        filter(difficulty_level %in% input$ta_filter_difficulty)
    }
    
    # IRT parametrləri
    filtered <- filtered %>%
      filter(irt_b >= input$ta_irt_b_range[1] & irt_b <= input$ta_irt_b_range[2]) %>%
      filter(irt_a >= input$ta_irt_a_range[1] & irt_a <= input$ta_irt_a_range[2])
    
    # CTT parametrləri
    filtered <- filtered %>%
      filter(p_value >= input$ta_p_value_range[1] & p_value <= input$ta_p_value_range[2]) %>%
      filter(discrimination_index >= input$ta_discrimination_range[1] & 
               discrimination_index <= input$ta_discrimination_range[2])
    
    # Artıq seçilmiş tapşırıqları çıxar
    if (nrow(rv$selected_items) > 0) {
      filtered <- filtered %>%
        filter(!item_id %in% rv$selected_items$item_id)
    }
    
    rv$available_items <- filtered
    
    showNotification(
      paste("✅", nrow(filtered), "tapşırıq tapıldı"),
      type = "message",
      duration = 3
    )
  })
  
  # ============================================================================
  # STATİSTİKA KARTLARI
  # ============================================================================
  
  output$ta_available_count <- renderText({
    if (is.null(rv$available_items)) "0" 
    else as.character(nrow(rv$available_items))
  })
  
  output$ta_selected_count <- renderText({
    as.character(nrow(rv$selected_items))
  })
  
  output$ta_remaining_count <- renderText({
    target <- input$ta_target_items
    current <- nrow(rv$selected_items)
    remaining <- max(0, target - current)
    as.character(remaining)
  })
  
  # ============================================================================
  # MÖVCUD TAPŞIRIQLAR CƏDVƏLİ
  # ============================================================================
  
  output$ta_available_table <- renderDT({
    req(rv$available_items)
    
    display <- rv$available_items %>%
      select(item_code, item_text, subject_name, area_name, 
             difficulty_level, p_value, irt_b, irt_a) %>%
      mutate(
        item_text = substr(item_text, 1, 80),
        p_value = round(p_value, 3),
        irt_b = round(irt_b, 2),
        irt_a = round(irt_a, 2)
      )
    
    datatable(
      display,
      selection = 'multiple',
      options = list(
        pageLength = 20,
        scrollX = TRUE,
        scrollY = "500px",
        dom = 'lfrtip', 
        paging = TRUE,
        language = list(
          search = "Axtar:",
          lengthMenu = "Göstər _MENU_ sətir",
          info = "_START_-dən _END_-ə qədər (_TOTAL_ ümumi)",
          paginate = list(previous = "Əvvəlki", `next` = "Növbəti")
        )
      ),
      rownames = FALSE,
      colnames = c('Kod', 'Tapşırıq', 'Fənn', 'Məzmun', 
                   'Çətinlik', 'P-Value', 'IRT b', 'IRT a')
    )
  })
  
  # Seçilmiş sətrləri saxla
  observeEvent(input$ta_available_table_rows_selected, {
    rv$selected_rows <- input$ta_available_table_rows_selected
  })
  
  # ============================================================================
  # SEÇİM ƏMƏLİYYATLARI
  # ============================================================================
  
  # Hamısını seç
  observeEvent(input$ta_select_all, {
    if (!is.null(rv$available_items) && nrow(rv$available_items) > 0) {
      dataTableProxy('ta_available_table') %>%
        selectRows(1:nrow(rv$available_items))
    }
  })
  
  # Seçimi sil
  observeEvent(input$ta_deselect_all, {
    dataTableProxy('ta_available_table') %>%
      selectRows(NULL)
  })
  
  # Seçilənləri testə əlavə et
  observeEvent(input$ta_add_selected, {
    
    if (is.null(rv$selected_rows) || length(rv$selected_rows) == 0) {
      showNotification("⚠️ Tapşırıq seçin!", type = "warning")
      return()
    }
    
    # Hədəf limiti yoxla
    target <- input$ta_target_items
    current <- nrow(rv$selected_items)
    to_add <- length(rv$selected_rows)
    
    if (current + to_add > target) {
      showNotification(
        paste("⚠️ Hədəf limitini keçə bilməzsiniz! (", target, "tapşırıq)"),
        type = "warning",
        duration = 5
      )
      return()
    }
    
    # Seçilmiş tapşırıqları əlavə et
    selected <- rv$available_items[rv$selected_rows, ]
    rv$selected_items <- rbind(rv$selected_items, selected)
    
    # Mövcud siyahıdan sil
    rv$available_items <- rv$available_items[-rv$selected_rows, ]
    
    showNotification(
      paste("✅", nrow(selected), "tapşırıq əlavə edildi"),
      type = "message",
      duration = 3
    )
    
    # Seçimi sıfırla
    dataTableProxy('ta_available_table') %>%
      selectRows(NULL)
  })
  
  # ============================================================================
  # SEÇİLMİŞ TAPŞIRIQLAR CƏDVƏLİ
  # ============================================================================
  
  output$ta_selected_table <- renderDT({
    
    if (nrow(rv$selected_items) == 0) {
      return(data.frame(Mesaj = "Hələ tapşırıq seçilməyib"))
    }
    
    display <- rv$selected_items %>%
      mutate(row_num = row_number()) %>%
      select(row_num, item_code, item_text, difficulty_level, irt_b, irt_a) %>%
      mutate(
        item_text = substr(item_text, 1, 60),
        irt_b = round(irt_b, 2),
        irt_a = round(irt_a, 2)
      )
    
    datatable(
      display,
      selection = 'multiple',
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        dom = 'tp'
      ),
      rownames = FALSE,
      colnames = c('#', 'Kod', 'Tapşırıq', 'Çətinlik', 'IRT b', 'IRT a')
    )
  })
  
  # Seçilənləri sil
  observeEvent(input$ta_remove_selected, {
    
    selected_rows <- input$ta_selected_table_rows_selected
    
    if (is.null(selected_rows) || length(selected_rows) == 0) {
      showNotification("⚠️ Silinəcək tapşırıq seçin!", type = "warning")
      return()
    }
    
    # Silinmiş tapşırıqları available-a qaytır
    removed <- rv$selected_items[selected_rows, ]
    if (!is.null(rv$available_items)) {
      rv$available_items <- rbind(rv$available_items, removed)
    }
    
    # Seçilmiş siyahıdan sil
    rv$selected_items <- rv$selected_items[-selected_rows, ]
    
    showNotification(
      paste("🗑️", nrow(removed), "tapşırıq silindi"),
      type = "message",
      duration = 3
    )
  })
  
  # ============================================================================
  # TEST STATİSTİKASI
  # ============================================================================
  
  output$ta_test_statistics <- renderUI({
    
    if (nrow(rv$selected_items) == 0) {
      return(tagList(
        tags$p("Hələ tapşırıq seçilməyib", style = "color: #999;")
      ))
    }
    
    items <- rv$selected_items
    
    # Statistika hesabla
    stats <- list(
      total = nrow(items),
      mean_p = round(mean(items$p_value, na.rm = TRUE), 3),
      mean_disc = round(mean(items$discrimination_index, na.rm = TRUE), 3),
      mean_irt_a = round(mean(items$irt_a, na.rm = TRUE), 3),
      mean_irt_b = round(mean(items$irt_b, na.rm = TRUE), 3),
      sd_irt_b = round(sd(items$irt_b, na.rm = TRUE), 3),
      test_info = round(sum(items$irt_a^2, na.rm = TRUE) / 4, 2),
      range_b = paste(round(min(items$irt_b, na.rm = TRUE), 2),
                      "ilə",
                      round(max(items$irt_b, na.rm = TRUE), 2))
    )
    
    # Çətinlik bölgüsü
    diff_dist <- table(items$difficulty_level)
    
    tagList(
      tags$table(
        class = "table table-condensed table-striped",
        style = "margin-top: 10px;",
        tags$tr(
          tags$td(tags$strong("Tapşırıq Sayı:")),
          tags$td(stats$total)
        ),
        tags$tr(
          tags$td(tags$strong("Orta P-Value:")),
          tags$td(stats$mean_p)
        ),
        tags$tr(
          tags$td(tags$strong("Orta Diskriminasiya:")),
          tags$td(stats$mean_disc)
        ),
        tags$tr(
          tags$td(tags$strong("Orta IRT a:")),
          tags$td(stats$mean_irt_a)
        ),
        tags$tr(
          tags$td(tags$strong("Orta IRT b:")),
          tags$td(stats$mean_irt_b)
        ),
        tags$tr(
          tags$td(tags$strong("IRT b SD:")),
          tags$td(stats$sd_irt_b)
        ),
        tags$tr(
          tags$td(tags$strong("Test İnformasiyası:")),
          tags$td(stats$test_info)
        ),
        tags$tr(
          tags$td(tags$strong("Çətinlik Aralığı:")),
          tags$td(stats$range_b)
        )
      ),
      tags$hr(),
      tags$h5("Çətinlik Bölgüsü:"),
      tags$ul(
        if ("asan" %in% names(diff_dist)) 
          tags$li(paste("Asan:", diff_dist["asan"])),
        if ("orta" %in% names(diff_dist))
          tags$li(paste("Orta:", diff_dist["orta"])),
        if ("çətin" %in% names(diff_dist))
          tags$li(paste("Çətin:", diff_dist["çətin"]))
      )
    )
  })
  
  # ============================================================================
  # QRAFİKLƏR
  # ============================================================================
  
  output$ta_difficulty_hist <- renderPlotly({
    
    if (nrow(rv$selected_items) == 0) return(NULL)
    
    plot_ly(rv$selected_items, x = ~irt_b, type = "histogram",
            marker = list(color = '#667eea')) %>%
      layout(
        title = list(text = "IRT Çətinlik (b)", font = list(size = 12)),
        xaxis = list(title = "b"),
        yaxis = list(title = "Tezlik"),
        margin = list(l = 40, r = 20, t = 40, b = 40)
      )
  })
  
  output$ta_discrimination_hist <- renderPlotly({
    
    if (nrow(rv$selected_items) == 0) return(NULL)
    
    plot_ly(rv$selected_items, x = ~irt_a, type = "histogram",
            marker = list(color = '#764ba2')) %>%
      layout(
        title = list(text = "IRT Diskriminasiya (a)", font = list(size = 12)),
        xaxis = list(title = "a"),
        yaxis = list(title = "Tezlik"),
        margin = list(l = 40, r = 20, t = 40, b = 40),
        height = 200
      )
  })
  
  observeEvent(input$ta_save_test, {
    if (nrow(rv$selected_items) == 0) {
      showNotification("⚠️ Tapşırıq yoxdur!", type = "error")
      return()
    }
    
    if (input$ta_test_name == "" || input$ta_test_code == "") {
      showNotification("⚠️ Ad və kod lazımdır!", type = "error")
      return()
    }
    
    # Test obyekti yarat
    test_object <- list(
      metadata = list(
        test_name = input$ta_test_name,
        test_code = input$ta_test_code,
        subject_id = unique(rv$selected_items$subject_id)[1],
        subject_name = unique(rv$selected_items$subject_name)[1],
        total_items = nrow(rv$selected_items),
        time_limit = input$ta_time_limit,
        created_date = Sys.time(),
        created_by = Sys.info()["user"]
      ),
      
      statistics = list(
        mean_p_value = round(mean(rv$selected_items$p_value, na.rm = TRUE), 3),
        mean_discrimination = round(mean(rv$selected_items$discrimination_index, na.rm = TRUE), 3),
        mean_irt_a = round(mean(rv$selected_items$irt_a, na.rm = TRUE), 3),
        mean_irt_b = round(mean(rv$selected_items$irt_b, na.rm = TRUE), 3),
        sd_irt_b = round(sd(rv$selected_items$irt_b, na.rm = TRUE), 3),
        test_information = round(sum(rv$selected_items$irt_a^2, na.rm = TRUE) / 4, 2),
        difficulty_distribution = table(rv$selected_items$difficulty_level)
      ),
      
      items = rv$selected_items,
      
      item_details = lapply(1:nrow(rv$selected_items), function(i) {
        item <- rv$selected_items[i, ]
        
        # Options-ları əldə et
        # Options və correct_answer əldə et
        item_data <- dbGetQuery(rv$con, sprintf(
          "SELECT options, correct_answer FROM test_items WHERE item_id = %d", item$item_id
        ))
        
        options <- if (nrow(options_result) > 0 && !is.na(options_result$options)) {
          tryCatch({
            jsonlite::fromJSON(options_result$options)
          }, error = function(e) list())
        } else {
          list()
        }
        
        list(
          position = i,
          item_id = item$item_id,
          item_code = item$item_code,
          item_text = item$item_text,
          options = options,
          correct_answer = if(nrow(item_data) > 0) item_data$correct_answer else "",
          difficulty_level = item$difficulty_level,
          p_value = item$p_value,
          discrimination_index = item$discrimination_index,
          irt_a = item$irt_a,
          irt_b = item$irt_b,
          irt_c = item$irt_c
        )
      })
    )
    
    # .rds qovluğunu yarat
    dir.create("tests_rds", showWarnings = FALSE, recursive = TRUE)
    
    # .rds faylını saxla
    rds_filename <- paste0("tests_rds/", input$ta_test_code, "_", 
                           format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
    
    tryCatch({
      saveRDS(test_object, file = rds_filename)
      
      # Database-ə də əlavə et
      subject_id <- unique(rv$selected_items$subject_id)[1]
      total_items <- nrow(rv$selected_items)
      
      sql <- sprintf("
        INSERT INTO tests 
        (test_code, test_name, subject_id, test_type, total_items, time_limit, status)
        VALUES ('%s', '%s', %d, 'summative', %d, %d, 'draft')
      ",
                     input$ta_test_code,
                     input$ta_test_name,
                     subject_id,
                     total_items,
                     input$ta_time_limit
      )
      
      dbExecute(rv$con, sql)
      
      test_id <- dbGetQuery(rv$con, 
                            sprintf("SELECT test_id FROM tests WHERE test_code = '%s'", 
                                    input$ta_test_code))$test_id
      
      for (i in 1:nrow(rv$selected_items)) {
        item <- rv$selected_items[i, ]
        map_sql <- sprintf("
          INSERT INTO test_items_map (test_id, item_id, item_position, item_weight)
          VALUES (%d, %d, %d, 1.00)
        ", test_id, item$item_id, i)
        
        dbExecute(rv$con, map_sql)
      }
      
      showNotification(
        HTML(paste0(
          "✅ Test saxlanıldı:<br>",
          "<strong>Database:</strong> test_id = ", test_id, "<br>",
          "<strong>RDS fayl:</strong> ", basename(rds_filename)
        )),
        type = "message",
        duration = 10
      )
      
      rv$selected_items <- data.frame()
      updateTextInput(session, "ta_test_name", value = "")
      updateTextInput(session, "ta_test_code", value = "")
      
      load_saved_tests()
      
    }, error = function(e) {
      showNotification(
        paste("❌ Xəta:", e$message),
        type = "error",
        duration = 10
      )
    })
  })
  
  # ============================================================================
  # HAMSI Nİ TƏMİZLƏ
  # ============================================================================
  
  observeEvent(input$ta_clear_all, {
    
    showModal(modalDialog(
      title = "⚠️ Təsdiq",
      "Bütün seçilmiş tapşırıqları silmək istədiyinizə əminsiniz?",
      footer = tagList(
        modalButton("Ləğv et"),
        actionButton("ta_confirm_clear", "Bəli, Sil", class = "btn-danger")
      )
    ))
  })
  
  observeEvent(input$ta_confirm_clear, {
    rv$selected_items <- data.frame()
    removeModal()
    showNotification("🗑️ Bütün seçimlər təmizləndi", type = "message")
  })
  
  # ============================================================================
  # TESTİ EXPORT ET
  # ============================================================================
  
  observeEvent(input$ta_export_test, {
    
    if (nrow(rv$selected_items) == 0) {
      showNotification("⚠️ Heç bir tapşırıq seçilməyib!", type = "warning")
      return()
    }
    
    # Export qovluğu
    dir.create("exports/tests", showWarnings = FALSE, recursive = TRUE)
    
    # Fayl adı
    filename <- paste0("test_", 
                       format(Sys.time(), "%Y%m%d_%H%M%S"),
                       ".csv")
    filepath <- file.path("exports/tests", filename)
    
    # Export
    write.csv(rv$selected_items, filepath, row.names = FALSE, fileEncoding = "UTF-8")
    
    showNotification(
      paste("✅ Test export edildi:", filename),
      type = "message",
      duration = 5
    )
  })
  
  # ============================================================================
  # SAXLANILMIŞ TESTLƏR
  # ============================================================================
  
  load_saved_tests <- function() {
    rv$saved_tests <- dbGetQuery(rv$con, "
      SELECT 
        t.test_id, t.test_code, t.test_name,
        t.subject_id, s.subject_name,
        t.total_items, t.time_limit, t.status,
        t.created_at
      FROM tests t
      JOIN subjects s ON t.subject_id = s.subject_id
      ORDER BY t.created_at DESC
    ")
  }
  
  observeEvent(input$ta_refresh_tests, {
    load_saved_tests()
    showNotification("🔄 Testlər yeniləndi", type = "message")
  })
  
  output$ta_saved_tests_table <- renderDT({
    
    if (is.null(rv$saved_tests) || nrow(rv$saved_tests) == 0) {
      return(data.frame(Mesaj = "Hələ test saxlanılmayıb"))
    }
    
    display <- rv$saved_tests %>%
      select(test_code, test_name, subject_name, total_items, time_limit, status, created_at)
    
    datatable(
      display,
      selection = 'single',
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE,
      colnames = c('Kod', 'Ad', 'Fənn', 'Tapşırıq', 'Vaxt (dəq)', 'Status', 'Tarix')
    )
  })
  
  # ============================================================================
  # TEST DETALLARI
  # ============================================================================
  
  output$ta_test_details <- renderUI({
    
    selected_row <- input$ta_saved_tests_table_rows_selected
    
    if (is.null(selected_row) || length(selected_row) == 0) {
      return(tags$p("Test seçin", style = "color: #999;"))
    }
    
    test <- rv$saved_tests[selected_row, ]
    rv$current_test_id <- test$test_id
    
    # Test tapşırıqlarını götür
    test_items <- dbGetQuery(rv$con, sprintf("
      SELECT 
        ti.item_id, ti.item_code, ti.item_text,
        ti.difficulty_level, ti.irt_b, ti.irt_a,
        tim.item_position
      FROM test_items_map tim
      JOIN test_items ti ON tim.item_id = ti.item_id
      WHERE tim.test_id = %d
      ORDER BY tim.item_position
    ", test$test_id))
    
    tagList(
      card(
        card_header(
          tags$h4(icon("info-circle"), " ", test$test_name)
        ),
        card_body(
          layout_columns(
            col_widths = c(6, 6),
            
            tags$div(
              tags$h5("Test Məlumatları"),
              tags$table(
                class = "table table-striped",
                tags$tr(tags$td("Kod:"), tags$td(test$test_code)),
                tags$tr(tags$td("Fənn:"), tags$td(test$subject_name)),
                tags$tr(tags$td("Tapşırıq Sayı:"), tags$td(test$total_items)),
                tags$tr(tags$td("Vaxt Limiti:"), tags$td(paste(test$time_limit, "dəq"))),
                tags$tr(tags$td("Status:"), tags$td(test$status)),
                tags$tr(tags$td("Yaradılma:"), tags$td(test$created_at))
              )
            ),
            
            tags$div(
              tags$h5("Əməliyyatlar"),
              actionButton(paste0("ta_view_test_", test$test_id),
                           icon("eye"), " Tam Bax",
                           class = "btn-info btn-block"),
              tags$br(),
              actionButton(paste0("ta_duplicate_test_", test$test_id),
                           icon("copy"), " Kopyala",
                           class = "btn-warning btn-block"),
              tags$br(),
              actionButton(paste0("ta_delete_test_", test$test_id),
                           icon("trash"), " Sil",
                           class = "btn-danger btn-block")
            )
          ),
          
          tags$hr(),
          
          tags$h5("Tapşırıqlar Preview (ilk 10):"),
          if (nrow(test_items) > 0) {
            DTOutput(paste0("ta_test_items_preview_", test$test_id))
          } else {
            tags$p("Tapşırıqlar tapılmadı")
          }
        )
      )
    )
  })
  
}