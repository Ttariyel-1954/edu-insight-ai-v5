# ==============================================================================
# TEST ASSEMBLY SERVER - Köhnə Dizaynla (SQLite)
# ==============================================================================

test_assembly_server <- function(input, output, session) {
  
  source("R/agents/database_test_bank_agent.R", local = TRUE)
  
  # ============================================================================
  # REAKTIV DƏYƏRLƏR
  # ============================================================================
  
  rv <- reactiveValues(
    con = NULL,
    subjects = NULL,
    all_items = NULL,
    available_items = NULL,
    selected_items = data.frame(),
    selected_rows_available = NULL,
    saved_tests = data.frame()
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
    
    # BÜTÜN tapşırıqları yüklə (filtrsiz)
    rv$all_items <- dbGetQuery(rv$con, "
      SELECT 
        ti.item_id, ti.item_code, ti.item_text,
        ti.subject_id, ti.area_id,
        ti.options, ti.correct_answer,
        ti.difficulty_level, ti.p_value, ti.discrimination_index,
        ti.irt_a, ti.irt_b, ti.irt_c,
        s.subject_name, ca.area_name
      FROM test_items ti
      JOIN subjects s ON ti.subject_id = s.subject_id
      JOIN content_areas ca ON ti.area_id = ca.area_id
      WHERE ti.status = 'active'
      ORDER BY ti.item_code
    ")
    
    rv$available_items <- rv$all_items
    
    # Saxlanılmış testləri yüklə
    load_saved_tests()
    
    # Fənn dropdown-unu yenilə
    subject_choices <- c("Hamısı" = "all", 
                         setNames(rv$subjects$subject_id, rv$subjects$subject_name))
    updateSelectInput(session, "ta_filter_subject", choices = subject_choices)
  })
  
  # ============================================================================
  # FİLTRLƏRİ TƏTBİQ ET
  # ============================================================================
  
  observeEvent(input$ta_apply_filters, {
    
    filtered <- rv$all_items
    
    # Fənn filtri
    if (!is.null(input$ta_filter_subject) && input$ta_filter_subject != "all") {
      filtered <- filtered %>%
        filter(subject_id == as.numeric(input$ta_filter_subject))
    }
    
    # Çətinlik filtri
    if (!is.null(input$ta_filter_difficulty) && input$ta_filter_difficulty != "all") {
      filtered <- filtered %>%
        filter(difficulty_level == input$ta_filter_difficulty)
    }
    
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
  # MÖVCUD TAPŞIRIQLAR SAYĞACI
  # ============================================================================
  
  output$ta_available_count_display <- renderText({
    paste("📋 Mövcud:", nrow(rv$available_items))
  })
  
  # ============================================================================
  # MÖVCUD TAPŞIRIQLAR CƏDVƏLİ
  # ============================================================================
  
  output$ta_available_items_table <- renderDT({
    
    req(rv$available_items)
    
    display <- rv$available_items %>%
      select(item_id, item_code, item_text, subject_name, 
             difficulty_level, p_value, irt_b, irt_a) %>%
      mutate(
        item_text = substr(item_text, 1, 100),
        p_value = round(p_value, 3),
        irt_b = round(irt_b, 2),
        irt_a = round(irt_a, 2)
      )
    
    datatable(
      display,
      selection = 'multiple',
      options = list(
        pageLength = 15,
        scrollX = TRUE,
        scrollY = "400px",
        dom = 'Bfrtip'
      ),
      rownames = FALSE,
      colnames = c('ID', 'Kod', 'Tapşırıq', 'Fənn', 
                   'Çətinlik', 'P-Value', 'IRT b', 'IRT a')
    )
  })
  
  # Seçilmiş sətrləri saxla
  observeEvent(input$ta_available_items_table_rows_selected, {
    rv$selected_rows_available <- input$ta_available_items_table_rows_selected
  })
  
  # ============================================================================
  # SEÇİM ƏMƏLİYYATLARI
  # ============================================================================
  
  # Hamısını seç
  observeEvent(input$ta_select_all_items, {
    if (!is.null(rv$available_items) && nrow(rv$available_items) > 0) {
      dataTableProxy('ta_available_items_table') %>%
        selectRows(1:nrow(rv$available_items))
    }
  })
  
  # Seçimi sil
  observeEvent(input$ta_deselect_all_items, {
    dataTableProxy('ta_available_items_table') %>%
      selectRows(NULL)
  })
  
  # Seçilənləri testə əlavə et
  observeEvent(input$ta_add_to_test, {
    
    if (is.null(rv$selected_rows_available) || length(rv$selected_rows_available) == 0) {
      showNotification("⚠️ Tapşırıq seçin!", type = "warning")
      return()
    }
    
    # Seçilmiş tapşırıqları əlavə et
    selected <- rv$available_items[rv$selected_rows_available, ]
    rv$selected_items <- rbind(rv$selected_items, selected)
    
    # Mövcud siyahıdan sil
    rv$available_items <- rv$available_items[-rv$selected_rows_available, ]
    
    showNotification(
      paste("✅", nrow(selected), "tapşırıq əlavə edildi"),
      type = "message",
      duration = 3
    )
    
    # Seçimi sıfırla
    dataTableProxy('ta_available_items_table') %>%
      selectRows(NULL)
  })
  
  # ============================================================================
  # SEÇİLMİŞ TAPŞIRIQLAR CƏDVƏLİ
  # ============================================================================
  
  output$ta_selected_items_table <- renderDT({
    
    if (nrow(rv$selected_items) == 0) {
      return(data.frame(Mesaj = "Hələ tapşırıq seçilməyib"))
    }
    
    display <- rv$selected_items %>%
      mutate(row_num = row_number()) %>%
      select(row_num, item_code, item_text, difficulty_level, irt_b, irt_a) %>%
      mutate(
        item_text = substr(item_text, 1, 80),
        irt_b = round(irt_b, 2),
        irt_a = round(irt_a, 2)
      )
    
    datatable(
      display,
      selection = 'none',
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        scrollY = "400px",
        dom = 't',
        ordering = FALSE
      ),
      rownames = FALSE,
      colnames = c('#', 'Kod', 'Tapşırıq', 'Çətinlik', 'IRT b', 'IRT a')
    )
  })
  
  # ============================================================================
  # TEST STATİSTİKASI
  # ============================================================================
  
  output$ta_test_stats_display <- renderUI({
    
    if (nrow(rv$selected_items) == 0) {
      return(tags$p("Hələ tapşırıq seçilməyib", style = "color: #999;"))
    }
    
    items <- rv$selected_items
    
    stats <- list(
      total = nrow(items),
      mean_p = round(mean(items$p_value, na.rm = TRUE), 3),
      mean_disc = round(mean(items$discrimination_index, na.rm = TRUE), 3),
      mean_irt_a = round(mean(items$irt_a, na.rm = TRUE), 3),
      mean_irt_b = round(mean(items$irt_b, na.rm = TRUE), 3),
      sd_irt_b = round(sd(items$irt_b, na.rm = TRUE), 3),
      test_info = round(sum(items$irt_a^2, na.rm = TRUE) / 4, 2)
    )
    
    diff_dist <- table(items$difficulty_level)
    
    tagList(
      tags$table(
        class = "table table-condensed",
        tags$tr(tags$td(strong("Tapşırıq Sayı:")), tags$td(stats$total)),
        tags$tr(tags$td(strong("Orta P-Value:")), tags$td(stats$mean_p)),
        tags$tr(tags$td(strong("Orta Diskriminasiya:")), tags$td(stats$mean_disc)),
        tags$tr(tags$td(strong("Orta IRT a:")), tags$td(stats$mean_irt_a)),
        tags$tr(tags$td(strong("Orta IRT b:")), tags$td(stats$mean_irt_b)),
        tags$tr(tags$td(strong("IRT b SD:")), tags$td(stats$sd_irt_b)),
        tags$tr(tags$td(strong("Test İnformasiyası:")), tags$td(stats$test_info))
      ),
      tags$hr(),
      tags$h5("Çətinlik Bölgüsü:"),
      tags$ul(
        if ("asan" %in% names(diff_dist)) tags$li(paste("Asan:", diff_dist["asan"])),
        if ("orta" %in% names(diff_dist)) tags$li(paste("Orta:", diff_dist["orta"])),
        if ("çətin" %in% names(diff_dist)) tags$li(paste("Çətin:", diff_dist["çətin"]))
      )
    )
  })
  
  # ============================================================================
  # TESTİ SAXLA (.RDS)
  # ============================================================================
  
  observeEvent(input$ta_save_test_btn, {
    
    if (nrow(rv$selected_items) == 0) {
      showNotification("⚠️ Heç bir tapşırıq seçilməyib!", type = "error")
      return()
    }
    
    if (input$ta_test_name == "" || input$ta_test_code == "") {
      showNotification("⚠️ Test adı və kodu doldurulmalıdır!", type = "error")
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
        difficulty_distribution = as.list(table(rv$selected_items$difficulty_level))
      ),
      
      items = rv$selected_items,
      
      answer_key = data.frame(
        position = 1:nrow(rv$selected_items),
        item_code = rv$selected_items$item_code,
        correct_answer = rv$selected_items$correct_answer
      )
    )
    
    # tests_rds qovluğunu yarat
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
        VALUES ('%s', '%s', %d, 'summative', %d, %d, 'active')
      ",
      input$ta_test_code,
      input$ta_test_name,
      subject_id,
      total_items,
      input$ta_time_limit
      )
      
      dbExecute(rv$con, sql)
      
      test_id <- dbGetQuery(rv$con, 
        sprintf("SELECT test_id FROM tests WHERE test_code = '%s' ORDER BY created_at DESC LIMIT 1", 
                input$ta_test_code))$test_id
      
      # Test-item mapping-i əlavə et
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
          "<strong>✅ Test uğurla saxlanıldı!</strong><br>",
          "Test ID: ", test_id, "<br>",
          "RDS fayl: ", basename(rds_filename), "<br>",
          "Yer: tests_rds/ qovluğu"
        )),
        type = "message",
        duration = 10
      )
      
      # Sıfırla
      rv$selected_items <- data.frame()
      rv$available_items <- rv$all_items
      updateTextInput(session, "ta_test_name", value = "")
      updateTextInput(session, "ta_test_code", value = "")
      
      # Testləri yenilə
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
  # SEÇİMİ TƏMİZLƏ
  # ============================================================================
  
  observeEvent(input$ta_clear_test_btn, {
    rv$selected_items <- data.frame()
    rv$available_items <- rv$all_items
    showNotification("🗑️ Seçim təmizləndi", type = "message")
  })
  
  # ============================================================================
  # SAXLANILMIŞ TESTLƏR
  # ============================================================================
  
  load_saved_tests <- function() {
    rv$saved_tests <- dbGetQuery(rv$con, "
      SELECT 
        t.test_id, t.test_code, t.test_name,
        s.subject_name,
        t.total_items, t.time_limit, t.status,
        t.created_at
      FROM tests t
      JOIN subjects s ON t.subject_id = s.subject_id
      ORDER BY t.created_at DESC
    ")
  }
  
  observeEvent(input$ta_refresh_saved_tests, {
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
  
  output$ta_test_details_display <- renderUI({
    
    selected_row <- input$ta_saved_tests_table_rows_selected
    
    if (is.null(selected_row) || length(selected_row) == 0) {
      return(tags$p("Test seçin", style = "color: #999;"))
    }
    
    test <- rv$saved_tests[selected_row, ]
    
    # Test tapşırıqlarını götür
    test_items <- dbGetQuery(rv$con, sprintf("
      SELECT 
        ti.item_code, ti.item_text,
        ti.difficulty_level, ti.irt_b, ti.irt_a,
        tim.item_position
      FROM test_items_map tim
      JOIN test_items ti ON tim.item_id = ti.item_id
      WHERE tim.test_id = %d
      ORDER BY tim.item_position
    ", test$test_id))
    
    tagList(
      tags$h4(test$test_name),
      tags$p(strong("Kod:"), test$test_code),
      tags$p(strong("Fənn:"), test$subject_name),
      tags$p(strong("Tapşırıq Sayı:"), test$total_items),
      tags$p(strong("Vaxt Limiti:"), test$time_limit, "dəqiqə"),
      tags$p(strong("Status:"), test$status),
      tags$p(strong("Yaradılma:"), test$created_at),
      
      tags$hr(),
      
      if (nrow(test_items) > 0) {
        tagList(
          tags$h5("Tapşırıqlar (ilk 10):"),
          DTOutput(paste0("ta_test_preview_", test$test_id))
        )
      } else {
        tags$p("Tapşırıqlar tapılmadı")
      }
    )
  })
  
  # ============================================================================
  # BAĞLANMA
  # ============================================================================
  
  onSessionEnded(function() {
    if (!is.null(rv$con) && dbIsValid(rv$con)) {
      dbDisconnect(rv$con)
    }
  })
}
