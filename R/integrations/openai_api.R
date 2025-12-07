# OpenAI GPT-5 API Integration
# Müəllif: Tariyel Tahirli

call_gpt_api <- function(message, model = "gpt-4-turbo-preview", temperature = 0.7, max_tokens = 2000) {
  api_key <- Sys.getenv("OPENAI_API_KEY")
  if (nchar(api_key) == 0) {
    stop("OPENAI_API_KEY tapılmadı! .Renviron faylında konfiqurasiya edin.")
  }
  
  response <- httr::POST(
    url = "https://api.openai.com/v1/chat/completions",
    httr::add_headers(
      `Authorization` = paste("Bearer", api_key),
      `Content-Type` = "application/json"
    ),
    body = jsonlite::toJSON(list(
      model = model,
      messages = list(
        list(role = "system", content = "You are a helpful AI assistant specializing in psychometrics and educational assessment."),
        list(role = "user", content = message)
      ),
      temperature = temperature,
      max_tokens = max_tokens
    ), auto_unbox = TRUE),
    encode = "json"
  )
  
  if (httr::status_code(response) != 200) {
    stop(paste("OpenAI API xətası:", httr::content(response, "text")))
  }
  
  content <- httr::content(response, "parsed")
  return(content$choices[[1]]$message$content)
}

get_openai_models <- function() {
  api_key <- Sys.getenv("OPENAI_API_KEY")
  if (nchar(api_key) == 0) return(data.frame())
  
  tryCatch({
    response <- httr::GET(
      url = "https://api.openai.com/v1/models",
      httr::add_headers(`Authorization` = paste("Bearer", api_key))
    )
    
    if (httr::status_code(response) == 200) {
      models <- httr::content(response, "parsed")$data
      df <- do.call(rbind, lapply(models, function(m) {
        data.frame(
          id = m$id,
          created = as.POSIXct(m$created, origin = "1970-01-01"),
          owned_by = m$owned_by,
          stringsAsFactors = FALSE
        )
      }))
      return(df)
    }
    return(data.frame())
  }, error = function(e) {
    return(data.frame())
  })
}
