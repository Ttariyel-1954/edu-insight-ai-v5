# ==============================================================================
# Knowledge Base Module - Minimal Version
# ==============================================================================

library(DBI)
library(RSQLite)

add_knowledge_item <- function(title, content, type = "note", category = "general", tags = "") {
  tryCatch({
    db <- dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
    
    dbExecute(db,
      "INSERT INTO knowledge_items (title, content, type, category, tags, created_at)
       VALUES (?, ?, ?, ?, ?, datetime('now'))",
      params = list(title, content, type, category, tags)
    )
    
    dbDisconnect(db)
    return(TRUE)
  }, error = function(e) {
    warning("add_knowledge_item error: ", e$message)
    return(FALSE)
  })
}

add_research_paper <- function(title, authors, year, journal = "", doi = "", pdf_path = "", keywords = "") {
  tryCatch({
    db <- dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
    
    dbExecute(db,
      "INSERT INTO research_papers (title, authors, year, journal, doi, keywords, pdf_path, status, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, 'to_read', datetime('now'))",
      params = list(title, authors, year, journal, doi, keywords, pdf_path)
    )
    
    dbDisconnect(db)
    return(TRUE)
  }, error = function(e) {
    warning("add_research_paper error: ", e$message)
    return(FALSE)
  })
}

search_knowledge <- function(keyword) {
  tryCatch({
    db <- dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
    
    query <- paste0(
      "SELECT 'note' as source, title, content as description, created_at as date ",
      "FROM knowledge_items WHERE title LIKE '%", keyword, "%' OR content LIKE '%", keyword, "%' ",
      "UNION ALL ",
      "SELECT 'paper' as source, title, abstract as description, created_at as date ",
      "FROM research_papers WHERE title LIKE '%", keyword, "%' OR keywords LIKE '%", keyword, "%' ",
      "ORDER BY date DESC LIMIT 20"
    )
    
    result <- dbGetQuery(db, query)
    dbDisconnect(db)
    
    return(result)
  }, error = function(e) {
    warning("search_knowledge error: ", e$message)
    return(data.frame(source = character(), title = character(), 
                      description = character(), date = character(),
                      stringsAsFactors = FALSE))
  })
}

get_unread_papers <- function() {
  tryCatch({
    db <- dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
    result <- dbGetQuery(db, "SELECT * FROM research_papers WHERE status = 'to_read' ORDER BY year DESC")
    dbDisconnect(db)
    return(result)
  }, error = function(e) {
    return(data.frame())
  })
}

mark_paper_read <- function(paper_id, rating = NULL, notes = "") {
  tryCatch({
    db <- dbConnect(RSQLite::SQLite(), "data/databases/edu_insight.db")
    dbExecute(db,
      "UPDATE research_papers SET status = 'read', rating = ?, notes = ? WHERE id = ?",
      params = list(rating, notes, paper_id)
    )
    dbDisconnect(db)
    return(TRUE)
  }, error = function(e) {
    return(FALSE)
  })
}
