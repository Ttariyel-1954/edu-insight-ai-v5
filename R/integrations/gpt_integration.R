# ==============================================================================
# GPT FULL INTEGRATION - 2025
# ==============================================================================

chat_with_gpt_advanced <- function(message, 
                                   model = "gpt-5.1",
                                   system_prompt = "You are a helpful assistant.",
                                   temperature = 0.7,
                                   max_tokens = 4096) {
  
  api_key <- Sys.getenv("OPENAI_API_KEY")
  if (api_key == "") return("⚠️ GPT API key tapılmadı!")
  
  # GPT-5/5.1 modelleri max_completion_tokens istifadə edir
  # Köhnə modellər max_tokens istifadə edir
  is_gpt5_model <- grepl("gpt-5|o1", model)
  
  body_params <- list(
    model = model,
    messages = list(
      list(role = "system", content = system_prompt),
      list(role = "user", content = message)
    ),
    temperature = temperature
  )
  
  # Model tipinə görə parametr əlavə et
  if (is_gpt5_model) {
    body_params$max_completion_tokens <- max_tokens
  } else {
    body_params$max_tokens <- max_tokens
  }
  
  response <- httr::POST(
    url = "https://api.openai.com/v1/chat/completions",
    httr::add_headers(
      "Authorization" = paste("Bearer", api_key),
      "Content-Type" = "application/json"
    ),
    body = jsonlite::toJSON(body_params, auto_unbox = TRUE),
    encode = "json"
  )
  
  if (httr::status_code(response) != 200) {
    error_content <- httr::content(response, as = "text", encoding = "UTF-8")
    return(paste("❌ API Error:", error_content))
  }
  
  result <- httr::content(response, as = "parsed")
  return(result$choices[[1]]$message$content)
}

# Wrapper functions
gpt51 <- function(message, system_prompt = "You are a helpful assistant.") {
  chat_with_gpt_advanced(message, model = "gpt-5.1", system_prompt, temperature = 0.7, max_tokens = 6000)
}

gpt5_pro <- function(message, system_prompt = "You are an expert assistant.") {
  chat_with_gpt_advanced(message, model = "gpt-5-pro", system_prompt, temperature = 0.7, max_tokens = 8000)
}

gpt5_codex <- function(code_question) {
  chat_with_gpt_advanced(code_question, model = "gpt-5-codex", 
                        system_prompt = "You are an expert programmer.", 
                        temperature = 0.3, max_tokens = 4000)
}

gpt_irt_expert <- function(question) {
  system_prompt <- "You are a world-leading expert in IRT, CTT, CAT, MST, psychometrics, and R programming (mirt, ltm, catR packages). Provide detailed technical answers with formulas and R code."
  
  chat_with_gpt_advanced(question, model = "gpt-5-pro", system_prompt, temperature = 0.4, max_tokens = 6000)
}
