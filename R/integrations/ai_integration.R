# ==============================================================================
# R/ai_integration.R - Real Claude & GPT Integration
# ==============================================================================

# ==============================================================================
# CLAUDE API INTEGRATION
# ==============================================================================

chat_with_claude <- function(message, system_prompt = "", temperature = 0.7, max_tokens = 2048) {
  
  # Get API key
  api_key <- Sys.getenv("ANTHROPIC_API_KEY")
  
  if (api_key == "" || api_key == "your_anthropic_api_key_here") {
    return("❌ ANTHROPIC_API_KEY konfiqurasiya olunmayıb!\n\n~/.Renviron faylına əlavə edin:\nANTHROPIC_API_KEY=sk-ant-...")
  }
  
  # API request
  tryCatch({
    response <- httr::POST(
      "https://api.anthropic.com/v1/messages",
      httr::add_headers(
        "x-api-key" = api_key,
        "anthropic-version" = "2023-06-01",
        "content-type" = "application/json"
      ),
      body = jsonlite::toJSON(list(
        model = "claude-sonnet-4-20250514",
        max_tokens = as.integer(max_tokens),
        temperature = temperature,
        system = system_prompt,
        messages = list(
          list(
            role = "user",
            content = message
          )
        )
      ), auto_unbox = TRUE),
      encode = "json"
    )
    
    # Check response
    if (httr::status_code(response) != 200) {
      error_msg <- httr::content(response, "text", encoding = "UTF-8")
      return(paste0("❌ API Xəta (", httr::status_code(response), "):\n\n", error_msg))
    }
    
    # Parse response
    content <- httr::content(response, "parsed")
    
    if (!is.null(content$content) && length(content$content) > 0) {
      return(content$content[[1]]$text)
    } else {
      return("❌ Cavab boşdur")
    }
    
  }, error = function(e) {
    return(paste0("❌ Xəta:\n\n", e$message))
  })
}

# ==============================================================================
# GPT API INTEGRATION
# ==============================================================================

chat_with_gpt <- function(message, system_prompt = "", temperature = 0.7, max_tokens = 2048) {
  
  # Get API key
  api_key <- Sys.getenv("OPENAI_API_KEY")
  
  if (api_key == "" || api_key == "your_openai_api_key_here") {
    return("❌ OPENAI_API_KEY konfiqurasiya olunmayıb!\n\n~/.Renviron faylına əlavə edin:\nOPENAI_API_KEY=sk-...")
  }
  
  # API request
  tryCatch({
    response <- httr::POST(
      "https://api.openai.com/v1/chat/completions",
      httr::add_headers(
        "Authorization" = paste("Bearer", api_key),
        "Content-Type" = "application/json"
      ),
      body = jsonlite::toJSON(list(
        model = "gpt-4-turbo-preview",
        max_tokens = as.integer(max_tokens),
        temperature = temperature,
        messages = list(
          list(role = "system", content = system_prompt),
          list(role = "user", content = message)
        )
      ), auto_unbox = TRUE),
      encode = "json"
    )
    
    # Check response
    if (httr::status_code(response) != 200) {
      error_msg <- httr::content(response, "text", encoding = "UTF-8")
      return(paste0("❌ API Xəta (", httr::status_code(response), "):\n\n", error_msg))
    }
    
    # Parse response
    content <- httr::content(response, "parsed")
    
    if (!is.null(content$choices) && length(content$choices) > 0) {
      return(content$choices[[1]]$message$content)
    } else {
      return("❌ Cavab boşdur")
    }
    
  }, error = function(e) {
    return(paste0("❌ Xəta:\n\n", e$message))
  })
}