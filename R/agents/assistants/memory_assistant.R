# ==============================================================================
# MEMORY ASSISTANT AGENT - Context & Conversation Memory
# ==============================================================================

#' Save Conversation Context
#' @param conversation_id Unique ID
#' @param context Context information
save_context <- function(conversation_id, context) {
  
  cat("💾 Saving conversation context...\n")
  
  db <- get_db_connection()
  
  # Create contexts table if not exists
  dbExecute(db, "
    CREATE TABLE IF NOT EXISTS conversation_contexts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      conversation_id TEXT,
      context TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )
  ")
  
  # Insert context
  query <- sprintf("
    INSERT INTO conversation_contexts (conversation_id, context, created_at)
    VALUES ('%s', '%s', '%s')
  ",
    conversation_id,
    gsub("'", "''", context),  # Escape quotes
    Sys.time()
  )
  
  dbExecute(db, query)
  dbDisconnect(db)
  
  cat("✅ Context saved!\n")
}

#' Retrieve Context
#' @param conversation_id Conversation ID
#' @param last_n Get last N contexts
retrieve_context <- function(conversation_id = NULL, last_n = 5) {
  
  cat("🔍 Retrieving context...\n")
  
  db <- get_db_connection()
  
  query <- if (!is.null(conversation_id)) {
    sprintf("
      SELECT context, created_at 
      FROM conversation_contexts 
      WHERE conversation_id = '%s'
      ORDER BY created_at DESC 
      LIMIT %d
    ", conversation_id, last_n)
  } else {
    sprintf("
      SELECT context, created_at 
      FROM conversation_contexts 
      ORDER BY created_at DESC 
      LIMIT %d
    ", last_n)
  }
  
  contexts <- tryCatch({
    dbGetQuery(db, query)
  }, error = function(e) {
    data.frame(context = character(), created_at = character())
  })
  
  dbDisconnect(db)
  
  if (nrow(contexts) > 0) {
    cat("✅ Found", nrow(contexts), "contexts\n")
    return(contexts$context)
  } else {
    cat("⚠️  No context found\n")
    return(NULL)
  }
}

#' Remember Key Information
#' @param info Information to remember
#' @param category Category (personal, work, preference, etc.)
remember_info <- function(info, category = "general") {
  
  cat("🧠 Remembering information...\n")
  
  db <- get_db_connection()
  
  # Create memory table if not exists
  dbExecute(db, "
    CREATE TABLE IF NOT EXISTS memory_store (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      info TEXT,
      category TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      last_accessed TIMESTAMP
    )
  ")
  
  # Insert memory
  query <- sprintf("
    INSERT INTO memory_store (info, category, created_at, last_accessed)
    VALUES ('%s', '%s', '%s', '%s')
  ",
    gsub("'", "''", info),
    category,
    Sys.time(),
    Sys.time()
  )
  
  dbExecute(db, query)
  dbDisconnect(db)
  
  cat("✅ Information remembered!\n")
  cat("📝", info, "\n")
}

#' Recall Information
#' @param keyword Keyword to search
#' @param category Category filter
recall_info <- function(keyword = NULL, category = NULL) {
  
  cat("🔎 Recalling information...\n")
  
  db <- get_db_connection()
  
  query <- "SELECT info, category, created_at FROM memory_store WHERE 1=1"
  
  if (!is.null(keyword)) {
    query <- paste0(query, sprintf(" AND info LIKE '%%%s%%'", keyword))
  }
  
  if (!is.null(category)) {
    query <- paste0(query, sprintf(" AND category = '%s'", category))
  }
  
  query <- paste0(query, " ORDER BY last_accessed DESC LIMIT 10")
  
  memories <- tryCatch({
    dbGetQuery(db, query)
  }, error = function(e) {
    data.frame(info = character(), category = character())
  })
  
  # Update last_accessed
  if (nrow(memories) > 0) {
    dbExecute(db, sprintf("
      UPDATE memory_store 
      SET last_accessed = '%s' 
      WHERE info IN ('%s')
    ", Sys.time(), paste(gsub("'", "''", memories$info), collapse = "','")))
  }
  
  dbDisconnect(db)
  
  if (nrow(memories) > 0) {
    cat("✅ Found", nrow(memories), "memories:\n\n")
    for (i in 1:nrow(memories)) {
      cat(sprintf("[%s] %s\n", memories$category[i], memories$info[i]))
    }
    return(memories)
  } else {
    cat("⚠️  No memories found\n")
    return(NULL)
  }
}

#' Generate Context Summary
generate_context_summary <- function(contexts) {
  
  cat("📋 Generating context summary...\n")
  
  if (is.null(contexts) || length(contexts) == 0) {
    return("No previous context available.")
  }
  
  prompt <- sprintf('
Keçmiş söhbətlər:

%s

Bu söhbətlərdən əsas nöqtələri çıxarıb qısa xülasə hazırla (3-5 cümlə).
',
    paste(contexts, collapse = "\n\n---\n\n")
  )
  
  summary <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən context summarization ekspertisin.",
    temperature = 0.5,
    max_tokens = 300
  )
  
  cat("✅ Summary generated!\n\n")
  cat(summary, "\n")
  
  return(summary)
}

cat("✅ Memory Assistant Agent loaded!\n")
