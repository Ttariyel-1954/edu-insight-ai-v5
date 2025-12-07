# Gmail API Integration
# Müəllif: Tariyel Tahirli

get_gmail_unread <- function(max_results = 10) {
  # Gmail API OAuth2 token lazımdır
  # Bu nümunə sadələşdirilmiş versiya, tam OAuth2 flow lazımdır
  
  token <- Sys.getenv("GMAIL_TOKEN")
  if (nchar(token) == 0) {
    return(data.frame(
      from = "Konfiqurasiya lazımdır",
      subject = "GMAIL_TOKEN .Renviron-da yoxdur",
      date = Sys.time(),
      snippet = "Gmail API üçün OAuth2 token konfiqurasiya edin",
      stringsAsFactors = FALSE
    ))
  }
  
  tryCatch({
    response <- httr::GET(
      url = "https://gmail.googleapis.com/gmail/v1/users/me/messages",
      query = list(q = "is:unread", maxResults = max_results),
      httr::add_headers(`Authorization` = paste("Bearer", token))
    )
    
    if (httr::status_code(response) != 200) {
      return(data.frame(
        from = "API xətası",
        subject = "Gmail API əlaqə xətası",
        date = Sys.time(),
        snippet = httr::content(response, "text"),
        stringsAsFactors = FALSE
      ))
    }
    
    messages <- httr::content(response, "parsed")$messages
    if (is.null(messages) || length(messages) == 0) {
      return(data.frame(
        from = character(0),
        subject = character(0),
        date = as.POSIXct(character(0)),
        snippet = character(0),
        stringsAsFactors = FALSE
      ))
    }
    
    # Hər mesajın detallarını al
    emails <- lapply(messages, function(msg) {
      detail_response <- httr::GET(
        url = paste0("https://gmail.googleapis.com/gmail/v1/users/me/messages/", msg$id),
        httr::add_headers(`Authorization` = paste("Bearer", token))
      )
      
      if (httr::status_code(detail_response) == 200) {
        detail <- httr::content(detail_response, "parsed")
        headers <- detail$payload$headers
        
        from <- ""
        subject <- ""
        date_str <- ""
        
        for (h in headers) {
          if (h$name == "From") from <- h$value
          if (h$name == "Subject") subject <- h$value
          if (h$name == "Date") date_str <- h$value
        }
        
        data.frame(
          from = from,
          subject = subject,
          date = Sys.time(), # Sadələşdirilmiş
          snippet = ifelse(is.null(detail$snippet), "", detail$snippet),
          stringsAsFactors = FALSE
        )
      } else {
        NULL
      }
    })
    
    df <- do.call(rbind, Filter(Negate(is.null), emails))
    return(df)
    
  }, error = function(e) {
    return(data.frame(
      from = "Xəta",
      subject = e$message,
      date = Sys.time(),
      snippet = "Gmail API xətası",
      stringsAsFactors = FALSE
    ))
  })
}
