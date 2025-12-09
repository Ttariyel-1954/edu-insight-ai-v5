# ==============================================================================
# ONLINE TESTING SYSTEM - TEST ASSEMBLY SERVER (SQLite versiyası)
# Tam funksional test yaratma və idarəetmə
# ==============================================================================

test_assembly_server <- function(input, output, session) {
  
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
    saved_tests = data.frame()
  )
  
  # ============================================================================
  # BAZA QOŞULMA VƏ İLKİN YÜKLƏMƏ
  # ============================================================================
  
  observe({
    rv$con <- create_db_connection("data/test_bank.db")
    
    rv$subjects <- dbGetQuery(rv$con, "
      SELECT subject_id, subject_code, subject_name 
      FROM subjects 
      ORDER BY subject_name
    ")
    
    rv$content_areas <- dbGetQuery(rv$con, "
      SELECT area_id, subject_id, area_code, area_name
      FROM content_areas
      ORDER BY area_name
    ")
    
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
    
    load_saved_tests()
    
    subject_choices <- c("Hamısı" = "all", 
                         setNames(rv$subjects$subject_id, rv$subjects$subject_name))
    updateSelectInput(session, "ta_filter_subject", choices = subject_choices)
  })
  
  observeEvent(input$ta_filter_subject, {
    if (!is.null(input$ta_filter_subject) && input$ta_filter_subject != "all") {
      filtered_areas <- rv$content_areas %>%
        filter(subject_id == as.numeric(input$ta_filter_subject))
      
      area_choices <- c("Hamısı" = "all",
                        setNames(filtered_areas$area_id, filtered_areas$area_name))
      updateSelectInput(session, "ta_filter_content_area", choices = area_choices)
    }
  })
  
  observeEvent(input$ta_apply_filters, {
    req(rv$all_items)
    
    filtered <- rv$all_items
    
    if (!is.null(input$ta_filter_subject) && input$ta_filter_subject != "all") {
      filtered <- filtered %>% filter(subject_id == as.numeric(input$ta_filter_subject))
    }
    
    if (!is.null(input$ta_filter_content_area) && 
        length(input$ta_filter_content_area) > 0 && 
        !"all" %in% input$ta_filter_content_area) {
      filtered <- filtered %>% filter(area_id %in% as.numeric(input$ta_filter_content_area))
    }
    
    if (!is.null(input$ta_filter_difficulty) && 
        length(input$ta_filter_difficulty) > 0 &&
        !"all" %in% input$ta_filter_difficulty) {
      filtered <- filtered %>% filter(difficulty_level %in% input$ta_filter_difficulty)
    }
    
    filtered <- filtered %>%
      filter(irt_b >= input$ta_filter_irt_b[1] & irt_b <= input$ta_filter_irt_b[2]) %>%
      filter(irt_a >= input$ta_filter_irt_a[1] & irt_a <= input$ta_filter_irt_a[2]) %>%
      filter(p_value >= input$ta_filter_ctt_difficulty[1] & 
               p_value <= input$ta_filter_ctt_difficulty[2]) %>%
      filter(discrimination_index >= input$ta_filter_ctt_discrimination[1] & 
               discrimination_index <= input$ta_filter_ctt_discrimination[2])
    
    if (nrow(rv$selected_items) > 0) {
      filtered <- filtered %>% filter(!item_id %in% rv$selected_items$item_id)
    }
    
    rv$available_items <- filtered
    showNotification(paste("✅", nrow(filtered), "tapşırıq tapıldı"), type = "message", duration = 3)
  })
  
  output$ta_available_count <- renderText({
    if (is.null(rv$available_items)) "0" else as.character(nrow(rv$available_items))
  })
  
  output$ta_selected_count <- renderText({
    as.character(nrow(rv$selected_items))
  })
  
  output$ta_remaining_count <- renderText({
    as.character(max(0, input$ta_target_items - nrow(rv$selected_items)))
  })
  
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
    
    datatable(display, selection = 'multiple',
              options = list(pageLength = 10, scrollX = TRUE, scrollY = "400px", dom = 'Bfrtip'),
              rownames = FALSE,
              colnames = c('Kod', 'Tapşırıq', 'Fənn', 'Məzmun', 'Çətinlik', 'P-Value', 'IRT b', 'IRT a'))
  })
  
  observeEvent(input$ta_available_table_rows_selected, {
    rv$selected_rows <- input$ta_available_table_rows_selected
  })
  
  observeEvent(input$ta_select_all, {
    if (!is.null(rv$available_items) && nrow(rv$available_items) > 0) {
      dataTableProxy('ta_available_table') %>% selectRows(1:nrow(rv$available_items))
    }
  })
  
  observeEvent(input$ta_deselect_all, {
    dataTableProxy('ta_available_table') %>% selectRows(NULL)
  })
  
  observeEvent(input$ta_add_selected, {
    if (is.null(rv$selected_rows) || length(rv$selected_rows) == 0) {
      showNotification("⚠️ Tapşırıq seçin!", type = "warning")
      return()
    }
    
    target <- input$ta_target_items
    current <- nrow(rv$selected_items)
    to_add <- length(rv$selected_rows)
    
    if (current + to_add > target) {
      showNotification(paste("⚠️ Limit:", target), type = "warning", duration = 5)
      return()
    }
    
    selected <- rv$available_items[rv$selected_rows, ]
    rv$selected_items <- rbind(rv$selected_items, selected)
    rv$available_items <- rv$available_items[-rv$selected_rows, ]
    
    showNotification(paste("✅", nrow(selected), "əlavə edildi"), type = "message", duration = 3)
    dataTableProxy('ta_available_table') %>% selectRows(NULL)
  })
output$ta_selected_table <- renderDT({
    if (nrow(rv$selected_items) == 0) {
      return(data.frame(Mesaj = "Hələ tapşırıq seçilməyib"))
    }
    
    display <- rv$selected_items %>%
      mutate(row_num = row_number()) %>%
      select(row_num, item_code, item_text, difficulty_level, irt_b, irt_a) %>%
      mutate(item_text = substr(item_text, 1, 60), irt_b = round(irt_b, 2), irt_a = round(irt_a, 2))
    
    datatable(display, selection = 'multiple',
              options = list(pageLength = 10, scrollX = TRUE, scrollY = "400px", dom = 'tp'),
              rownames = FALSE,
              colnames = c('#', 'Kod', 'Tapşırıq', 'Çətinlik', 'IRT b', 'IRT a'))
  })
  
  observeEvent(input$ta_remove_selected, {
    selected_rows <- input$ta_selected_table_rows_selected
    
    if (is.null(selected_rows) || length(selected_rows) == 0) {
      showNotification("⚠️ Silinəcək tapşırıq seçin!", type = "warning")
      return()
    }
    
    removed <- rv$selected_items[selected_rows, ]
    if (!is.null(rv$available_items)) {
      rv$available_items <- rbind(rv$available_items, removed)
    }
    rv$selected_items <- rv$selected_items[-selected_rows, ]
    showNotification(paste("🗑️", nrow(removed), "silindi"), type = "message", duration = 3)
  })
  
  output$ta_test_statistics <- renderUI({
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
      test_info = round(sum(items$irt_a^2, na.rm = TRUE) / 4, 2),
      range_b = paste(round(min(items$irt_b, na.rm = TRUE), 2), "ilə",
                      round(max(items$irt_b, na.rm = TRUE), 2))
    )
    diff_dist <- table(items$difficulty_level)
    
    tagList(
      tags$table(class = "table table-condensed table-striped", style = "margin-top: 10px; font-size: 13px;",
        tags$tr(tags$td(tags$strong("Tapşırıq:")), tags$td(stats$total)),
        tags$tr(tags$td(tags$strong("Orta P:")), tags$td(stats$mean_p)),
        tags$tr(tags$td(tags$strong("Orta Disc:")), tags$td(stats$mean_disc)),
        tags$tr(tags$td(tags$strong("Orta IRT a:")), tags$td(stats$mean_irt_a)),
        tags$tr(tags$td(tags$strong("Orta IRT b:")), tags$td(stats$mean_irt_b)),
        tags$tr(tags$td(tags$strong("IRT b SD:")), tags$td(stats$sd_irt_b)),
        tags$tr(tags$td(tags$strong("Test Info:")), tags$td(stats$test_info)),
        tags$tr(tags$td(tags$strong("b Aralıq:")), tags$td(stats$range_b))
      ),
      tags$hr(),
      tags$h5("Çətinlik:", style = "font-size: 14px;"),
      tags$ul(style = "font-size: 13px;",
        if ("asan" %in% names(diff_dist)) tags$li(paste("Asan:", diff_dist["asan"])),
        if ("orta" %in% names(diff_dist)) tags$li(paste("Orta:", diff_dist["orta"])),
        if ("çətin" %in% names(diff_dist)) tags$li(paste("Çətin:", diff_dist["çətin"]))
      )
    )
  })
  
  output$ta_difficulty_hist <- renderPlotly({
    if (nrow(rv$selected_items) == 0) return(NULL)
    
    plot_ly(rv$selected_items, x = ~irt_b, type = "histogram", marker = list(color = '#667eea')) %>%
      layout(title = list(text = "IRT Çətinlik (b)", font = list(size = 11)),
             xaxis = list(title = "b"), yaxis = list(title = "Tezlik"),
             margin = list(l = 40, r = 20, t = 35, b = 35), showlegend = FALSE)
  })
  
  output$ta_discrimination_hist <- renderPlotly({
    if (nrow(rv$selected_items) == 0) return(NULL)
    
    plot_ly(rv$selected_items, x = ~irt_a, type = "histogram", marker = list(color = '#764ba2')) %>%
      layout(title = list(text = "IRT Diskriminasiya (a)", font = list(size = 11)),
             xaxis = list(title = "a"), yaxis = list(title = "Tezlik"),
             margin = list(l = 40, r = 20, t = 35, b = 35), showlegend = FALSE)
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
    
    dir.create("tests_rds", showWarnings = FALSE, recursive = TRUE)
    rds_filename <- paste0("tests_rds/", input$ta_test_code, "_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".rds")
    
    tryCatch({
      saveRDS(test_object, file = rds_filename)
      
      subject_id <- unique(rv$selected_items$subject_id)[1]
      total_items <- nrow(rv$selected_items)
      
      sql <- sprintf("INSERT INTO tests (test_code, test_name, subject_id, test_type, total_items, time_limit, status)
                      VALUES ('%s', '%s', %d, 'summative', %d, %d, 'active')",
                     input$ta_test_code, input$ta_test_name, subject_id, total_items, input$ta_time_limit)
      
      dbExecute(rv$con, sql)
      
      test_id <- dbGetQuery(rv$con, 
        sprintf("SELECT test_id FROM tests WHERE test_code = '%s' ORDER BY created_at DESC LIMIT 1", 
                input$ta_test_code))$test_id
      
      for (i in 1:nrow(rv$selected_items)) {
        item <- rv$selected_items[i, ]
        map_sql <- sprintf("INSERT INTO test_items_map (test_id, item_id, item_position, item_weight)
                           VALUES (%d, %d, %d, 1.00)", test_id, item$item_id, i)
        dbExecute(rv$con, map_sql)
      }
      
      showNotification(HTML(paste0("<strong>✅ Test saxlanıldı!</strong><br>ID: ", test_id, 
                                   "<br>RDS: ", basename(rds_filename))),
                      type = "message", duration = 10)
      
      rv$selected_items <- data.frame()
      rv$available_items <- rv$all_items
      updateTextInput(session, "ta_test_name", value = "")
      updateTextInput(session, "ta_test_code", value = "")
      load_saved_tests()
      
    }, error = function(e) {
      showNotification(paste("❌ Xəta:", e$message), type = "error", duration = 10)
    })
  })
  
  observeEvent(input$ta_clear_all, {
    rv$selected_items <- data.frame()
    rv$available_items <- rv$all_items
    showNotification("🗑️ Təmizləndi", type = "message")
  })
  
  observeEvent(input$ta_export_test, {
    if (nrow(rv$selected_items) == 0) {
      showNotification("⚠️ Tapşırıq yoxdur!", type = "warning")
      return()
    }
    
    dir.create("exports/tests", showWarnings = FALSE, recursive = TRUE)
    filename <- paste0("test_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".csv")
    filepath <- file.path("exports/tests", filename)
    write.csv(rv$selected_items, filepath, row.names = FALSE, fileEncoding = "UTF-8")
    showNotification(paste("✅ Export:", filename), type = "message", duration = 5)
  })
  
  load_saved_tests <- function() {
    rv$saved_tests <- dbGetQuery(rv$con, "
      SELECT t.test_id, t.test_code, t.test_name, s.subject_name,
             t.total_items, t.time_limit, t.status, t.created_at
      FROM tests t
      JOIN subjects s ON t.subject_id = s.subject_id
      ORDER BY t.created_at DESC
    ")
  }
  
  observeEvent(input$ta_refresh_tests, {
    load_saved_tests()
    showNotification("🔄 Yeniləndi", type = "message")
  })
  
  output$ta_saved_tests_table <- renderDT({
    if (is.null(rv$saved_tests) || nrow(rv$saved_tests) == 0) {
      return(data.frame(Mesaj = "Test yoxdur"))
    }
    
    display <- rv$saved_tests %>%
      select(test_code, test_name, subject_name, total_items, time_limit, status, created_at)
    
    datatable(display, selection = 'single',
              options = list(pageLength = 10, scrollX = TRUE),
              rownames = FALSE,
              colnames = c('Kod', 'Ad', 'Fənn', 'Tapşırıq', 'Vaxt', 'Status', 'Tarix'))
  })
  
  output$ta_test_details <- renderUI({
    selected_row <- input$ta_saved_tests_table_rows_selected
    
    if (is.null(selected_row) || length(selected_row) == 0) {
      return(tags$p("Test seçin", style = "color: #999;"))
    }
    
    test <- rv$saved_tests[selected_row, ]
    
    test_items <- dbGetQuery(rv$con, sprintf("
      SELECT ti.item_code, ti.item_text, ti.difficulty_level, ti.irt_b, ti.irt_a, tim.item_position
      FROM test_items_map tim
      JOIN test_items ti ON tim.item_id = ti.item_id
      WHERE tim.test_id = %d
      ORDER BY tim.item_position
    ", test$test_id))
    
    tagList(
      tags$h4(test$test_name),
      tags$p(strong("Kod:"), test$test_code),
      tags$p(strong("Fənn:"), test$subject_name),
      tags$p(strong("Tapşırıq:"), test$total_items),
      tags$p(strong("Vaxt:"), test$time_limit, "dəq"),
      tags$p(strong("Status:"), test$status),
      tags$hr(),
      if (nrow(test_items) > 0) {
        tagList(
          tags$h5("İlk 10 tapşırıq:"),
          tags$ul(lapply(1:min(10, nrow(test_items)), function(i) {
            tags$li(paste(i, ".", test_items$item_code[i], "-", 
                         substr(test_items$item_text[i], 1, 50), "..."))
          }))
        )
      }
    )
  })
  
  onSessionEnded(function() {
    if (!is.null(rv$con) && dbIsValid(rv$con)) {
      dbDisconnect(rv$con)
    }
  })
}
