# ==============================================================================
# TEST BANK SERVER LOGIC - TAB 16
# ==============================================================================

test_bank_server <- function(input, output, session) {
  
  # Load database agent
  source("R/agents/database_test_bank_agent.R", local = TRUE)
  
  # Database connection
  tb_con <- reactive({
    create_db_connection("data/test_bank.db")
  })
  
  # Get statistics
  tb_stats <- reactive({
    req(tb_con())
    get_db_statistics(tb_con())
  })
  
  # ============================================================================
  # STATISTICS CARDS
  # ============================================================================
  
  output$tb_total_items <- renderText({
    req(tb_stats())
    as.character(tb_stats()$total_items)
  })
  
  output$tb_subjects <- renderText({
    req(tb_stats())
    as.character(tb_stats()$total_subjects)
  })
  
  output$tb_areas <- renderText({
    req(tb_stats())
    as.character(tb_stats()$total_areas)
  })
  
  output$tb_tests <- renderText({
    req(tb_stats())
    as.character(tb_stats()$total_tests)
  })
  
  # ============================================================================
  # TAB 1: STATISTIKA
  # ============================================================================
  
  output$tb_statistics <- renderPrint({
    req(tb_stats())
    print_db_statistics(tb_stats())
  })
  
  # ============================================================================
  # TAB 2: TAPŞIRIQLAR
  # ============================================================================
  
  # Filtered items
  tb_filtered_items <- eventReactive(input$tb_apply_filter, {
    req(tb_con())
    
    con <- tb_con()
    
    # Build query
    sql <- "SELECT item_code, item_text, difficulty_level, p_value, 
            discrimination_index, irt_a, irt_b, irt_c
            FROM test_items 
            WHERE status = 'active'"
    
    params <- list()
    
    # Subject filter
    if (input$tb_filter_subject != "all") {
      sql <- paste0(sql, " AND subject_id = (SELECT subject_id FROM subjects WHERE subject_code = ?)")
      params <- c(params, input$tb_filter_subject)
    }
    
    # Difficulty filter
    if (input$tb_filter_difficulty != "all") {
      sql <- paste0(sql, " AND difficulty_level = ?")
      params <- c(params, input$tb_filter_difficulty)
    }
    
    sql <- paste0(sql, " ORDER BY item_code")
    
    if (length(params) > 0) {
      dbGetQuery(con, sql, params = params)
    } else {
      dbGetQuery(con, sql)
    }
  }, ignoreNULL = FALSE)
  
  output$tb_items_table <- renderDT({
    req(tb_filtered_items())
    
    datatable(
      tb_filtered_items(),
      options = list(
        pageLength = 25,
        scrollX = TRUE,
        dom = 'Bfrtip'
      ),
      rownames = FALSE,
      filter = 'top'
    )
  })
  
  # ============================================================================
  # TAB 3: IRT ANALIZ
  # ============================================================================
  
  output$tb_irt_plot <- renderPlotly({
    req(tb_con())
    
    con <- tb_con()
    
    # Get IRT parameters
    items <- dbGetQuery(con, 
      "SELECT item_code, irt_a, irt_b, difficulty_level, subject_id
       FROM test_items 
       WHERE status = 'active' AND irt_a IS NOT NULL AND irt_b IS NOT NULL")
    
    if (nrow(items) == 0) {
      return(NULL)
    }
    
    # Get subject names
    subjects <- dbGetQuery(con, "SELECT subject_id, subject_name FROM subjects")
    items <- merge(items, subjects, by = "subject_id")
    
    # Create plot
    plot_ly(items, x = ~irt_b, y = ~irt_a, 
            color = ~subject_name,
            text = ~paste("Item:", item_code, 
                         "<br>Difficulty:", round(irt_b, 2),
                         "<br>Discrimination:", round(irt_a, 2),
                         "<br>Level:", difficulty_level),
            hoverinfo = "text",
            type = 'scatter', mode = 'markers') %>%
      layout(
        title = "IRT Parametrləri: Difficulty (b) vs Discrimination (a)",
        xaxis = list(title = "Difficulty (b)", zeroline = TRUE),
        yaxis = list(title = "Discrimination (a)", zeroline = FALSE),
        hovermode = "closest"
      )
  })
  
  output$tb_irt_table <- renderDT({
    req(tb_con())
    
    con <- tb_con()
    
    items <- dbGetQuery(con,
      "SELECT ti.item_code, s.subject_name, ti.difficulty_level,
              ti.p_value, ti.discrimination_index,
              ti.irt_a, ti.irt_b, ti.irt_c, ti.fisher_information
       FROM test_items ti
       JOIN subjects s ON ti.subject_id = s.subject_id
       WHERE ti.status = 'active' AND ti.irt_a IS NOT NULL
       ORDER BY ti.subject_id, ti.irt_b")
    
    datatable(
      items,
      options = list(
        pageLength = 20,
        scrollX = TRUE
      ),
      rownames = FALSE
    ) %>%
      formatRound(columns = c('p_value', 'discrimination_index', 
                              'irt_a', 'irt_b', 'irt_c', 'fisher_information'), 
                  digits = 3)
  })
  
  # ============================================================================
  # TAB 4: EXPORT
  # ============================================================================
  
  output$tb_download <- downloadHandler(
    filename = function() {
      ext <- switch(input$tb_export_format,
                   "CSV" = ".csv",
                   "Excel" = ".xlsx",
                   "JSON" = ".json")
      paste0("test_bank_", Sys.Date(), ext)
    },
    content = function(file) {
      req(tb_con())
      
      con <- tb_con()
      
      # Build query
      sql <- "SELECT ti.*, s.subject_name, ca.area_name, it.type_name
              FROM test_items ti
              JOIN subjects s ON ti.subject_id = s.subject_id
              JOIN content_areas ca ON ti.area_id = ca.area_id
              JOIN item_types it ON ti.type_id = it.type_id
              WHERE ti.status = 'active'"
      
      if (input$tb_export_subject != "all") {
        sql <- paste0(sql, " AND s.subject_code = '", input$tb_export_subject, "'")
      }
      
      data <- dbGetQuery(con, sql)
      
      # Export based on format
      if (input$tb_export_format == "CSV") {
        write.csv(data, file, row.names = FALSE, fileEncoding = "UTF-8")
      } else if (input$tb_export_format == "Excel") {
        if (requireNamespace("writexl", quietly = TRUE)) {
          writexl::write_xlsx(data, file)
        } else {
          write.csv(data, file, row.names = FALSE, fileEncoding = "UTF-8")
        }
      } else if (input$tb_export_format == "JSON") {
        jsonlite::write_json(data, file, pretty = TRUE)
      }
    }
  )
  
}
