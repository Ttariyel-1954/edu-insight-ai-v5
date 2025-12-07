# ==============================================================================
# ttariyel.tech Content Scraper
# Tariyel Tahirli's personal website content extraction
# ==============================================================================

library(rvest)
library(httr)
library(dplyr)
library(stringr)

#' ttariyel.tech-dən məqalələri əldə et
#' 
#' @param base_url Sayt URL-i
#' @return Data frame with articles
scrape_ttariyel_articles <- function(base_url = "https://ttariyel.tech") {
  
  tryCatch({
    
    # Əsas səhifə
    main_page <- read_html(base_url)
    
    # Məqalə linklərini tap
    article_links <- main_page %>%
      html_elements("a") %>%
      html_attr("href") %>%
      unique() %>%
      .[grepl("post|article|blog", ., ignore.case = TRUE)]
    
    # Tam URL-lərə çevir
    if (length(article_links) > 0) {
      article_links <- ifelse(
        grepl("^http", article_links),
        article_links,
        paste0(base_url, article_links)
      )
    }
    
    if (length(article_links) == 0) {
      return(data.frame(
        title = "ttariyel.tech məlumatları",
        content = "Sayt strukturu analiz edilir...",
        url = base_url,
        date = Sys.Date(),
        category = "Ümumi",
        stringsAsFactors = FALSE
      ))
    }
    
    # Hər məqaləni oxu
    articles <- lapply(article_links[1:min(10, length(article_links))], function(link) {
      Sys.sleep(1) # Rate limiting
      
      tryCatch({
        article_page <- read_html(link)
        
        # Başlıq
        title <- article_page %>%
          html_elements("h1, .post-title, .article-title") %>%
          html_text2() %>%
          .[1]
        
        if (is.na(title) || length(title) == 0) {
          title <- article_page %>% html_element("title") %>% html_text2()
        }
        
        # Məzmun
        content <- article_page %>%
          html_elements("article, .post-content, .article-content, main, .content") %>%
          html_text2() %>%
          paste(collapse = "\n\n")
        
        # Tarix
        date_text <- article_page %>%
          html_elements("time, .post-date, .date") %>%
          html_text2() %>%
          .[1]
        
        if (is.na(date_text) || length(date_text) == 0) {
          date <- Sys.Date()
        } else {
          date <- as.Date(date_text, format = "%Y-%m-%d")
          if (is.na(date)) date <- Sys.Date()
        }
        
        # Kateqoriya
        category <- article_page %>%
          html_elements(".category, .tag") %>%
          html_text2() %>%
          paste(collapse = ", ")
        
        if (nchar(category) == 0) category <- "Ümumi"
        
        data.frame(
          title = ifelse(is.na(title), "Başlıqsız", title),
          content = substr(content, 1, 5000), # İlk 5000 simvol
          url = link,
          date = date,
          category = category,
          stringsAsFactors = FALSE
        )
        
      }, error = function(e) {
        NULL
      })
    })
    
    # NULL-ları sil
    articles <- articles[!sapply(articles, is.null)]
    
    if (length(articles) == 0) {
      return(data.frame(
        title = "ttariyel.tech",
        content = "Məqalələr yüklənmədi",
        url = base_url,
        date = Sys.Date(),
        category = "Sistem",
        stringsAsFactors = FALSE
      ))
    }
    
    do.call(rbind, articles)
    
  }, error = function(e) {
    data.frame(
      title = "Xəta",
      content = paste("Scraping xətası:", e$message),
      url = base_url,
      date = Sys.Date(),
      category = "Xəta",
      stringsAsFactors = FALSE
    )
  })
}

#' ttariyel.tech-dən research mövzularını çıxar
#' 
#' @param articles Articles data frame
#' @return Research topics
extract_research_topics <- function(articles) {
  
  if (nrow(articles) == 0) {
    return(character(0))
  }
  
  # Açar sözləri tap
  all_text <- paste(articles$title, articles$content, collapse = " ")
  
  keywords <- c(
    "IRT", "Item Response Theory",
    "CAT", "Computer Adaptive Testing",
    "MST", "Multi-Stage Testing",
    "psychometric", "psikometriya",
    "testologiya", "assessment",
    "R programming", "Shiny",
    "education", "təhsil",
    "measurement", "ölçmə"
  )
  
  found_topics <- keywords[sapply(keywords, function(kw) {
    grepl(kw, all_text, ignore.case = TRUE)
  })]
  
  found_topics
}

#' Məqalələrdən summary yaradır
#' 
#' @param articles Articles data frame
#' @return Summary text
create_articles_summary <- function(articles) {
  
  if (nrow(articles) == 0) {
    return("Məqalə tapılmadı.")
  }
  
  summary_parts <- c(
    sprintf("📚 Ümumi: %d məqalə", nrow(articles)),
    sprintf("📅 Son məqalə: %s", max(articles$date)),
    sprintf("🏷️ Kateqoriyalar: %s", 
            paste(unique(articles$category)[1:min(5, length(unique(articles$category)))], collapse = ", "))
  )
  
  paste(summary_parts, collapse = "\n")
}
