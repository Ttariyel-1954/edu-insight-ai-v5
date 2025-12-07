# ==============================================================================
# GitHub Content Extractor
# Extract research content from Tariyel's GitHub repositories
# ==============================================================================

library(httr)
library(jsonlite)
library(base64enc)

#' Repository README-ni əldə et
#' 
#' @param repo Repository (owner/repo)
#' @return README text
get_repo_readme <- function(repo) {
  token <- Sys.getenv("GITHUB_TOKEN")
  
  tryCatch({
    response <- GET(
      paste0("https://api.github.com/repos/", repo, "/readme"),
      add_headers(
        "Authorization" = paste("Bearer", token),
        "Accept" = "application/vnd.github+json"
      )
    )
    
    if (status_code(response) != 200) {
      return("")
    }
    
    content <- content(response, "parsed")
    
    # Base64 decode
    readme_text <- rawToChar(base64decode(content$content))
    
    readme_text
    
  }, error = function(e) {
    ""
  })
}

#' Bütün repos-lardan README toplama
#' 
#' @param username GitHub username
#' @return Data frame with README content
extract_all_readmes <- function(username = "Ttariyel-1954") {
  
  # Repos-ları əldə et
  source("R/github_integration.R", encoding = "UTF-8")
  repos <- get_user_repos(username)
  
  if (nrow(repos) == 0) {
    return(data.frame())
  }
  
  cat(sprintf("📚 %d repository-dən README oxunur...\n", nrow(repos)))
  
  readmes <- lapply(1:nrow(repos), function(i) {
    repo_name <- repos$full_name[i]
    
    cat(sprintf("  %d/%d: %s\n", i, nrow(repos), repo_name))
    
    readme <- get_repo_readme(repo_name)
    
    Sys.sleep(0.5) # Rate limiting
    
    if (nchar(readme) > 10) {
      data.frame(
        repo = repos$name[i],
        full_name = repo_name,
        readme = readme,
        language = repos$language[i],
        updated = repos$updated_at[i],
        stringsAsFactors = FALSE
      )
    } else {
      NULL
    }
  })
  
  # NULL-ları sil
  readmes <- readmes[!sapply(readmes, is.null)]
  
  if (length(readmes) == 0) {
    return(data.frame())
  }
  
  do.call(rbind, readmes)
}

#' Research keywords çıxarma
#' 
#' @param readmes_df README data frame
#' @return Keywords vector
extract_research_keywords <- function(readmes_df) {
  
  if (nrow(readmes_df) == 0) {
    return(character(0))
  }
  
  all_text <- paste(readmes_df$readme, collapse = " ")
  
  keywords <- c(
    # Testologiya
    "IRT", "Item Response Theory", "3PL", "2PL", "Rasch",
    "CAT", "Computer Adaptive Testing", "Adaptive Test",
    "MST", "Multi-Stage Testing",
    "CTT", "Classical Test Theory",
    
    # Psikometriya
    "psychometric", "psikometriya", "testologiya",
    "reliability", "validity", "etibarlılıq",
    "Cronbach", "alpha", "KR-20",
    "factor analysis", "faktor analizi",
    
    # R paketi
    "mirt", "TAM", "catR", "ltm",
    "Shiny", "R programming",
    
    # Təhsil
    "assessment", "qiymətləndirmə",
    "education", "təhsil",
    "student", "tələbə",
    "test", "exam", "imtahan"
  )
  
  found <- keywords[sapply(keywords, function(kw) {
    grepl(kw, all_text, ignore.case = TRUE)
  })]
  
  unique(found)
}

#' Research mövzularını analiz et
#' 
#' @param readmes_df README data frame
#' @return Summary list
analyze_research_focus <- function(readmes_df) {
  
  if (nrow(readmes_df) == 0) {
    return(list(
      total_repos = 0,
      repos_with_readme = 0,
      keywords = character(0),
      languages = character(0),
      summary = "Məlumat yoxdur"
    ))
  }
  
  keywords <- extract_research_keywords(readmes_df)
  
  # R repos-ları
  r_repos <- sum(readmes_df$language == "R", na.rm = TRUE)
  
  # Son yenilənmə
  recent_repos <- readmes_df %>%
    arrange(desc(updated)) %>%
    head(5)
  
  list(
    total_repos = nrow(readmes_df),
    repos_with_readme = nrow(readmes_df),
    keywords = keywords,
    languages = table(readmes_df$language),
    recent_work = recent_repos$repo,
    summary = sprintf(
      "📊 %d layihə analiz edildi\n🔬 %d açar söz tapıldı\n💻 %d R layihəsi\n📅 Son yenilənmə: %s",
      nrow(readmes_df),
      length(keywords),
      r_repos,
      max(readmes_df$updated)
    )
  )
}

#' Knowledge Base yaratma (AI üçün)
#' 
#' @param readmes_df README data frame
#' @return Formatted knowledge base text
create_knowledge_base <- function(readmes_df) {
  
  if (nrow(readmes_df) == 0) {
    return("Məlumat tapılmadı.")
  }
  
  kb_parts <- c(
    "# Tariyel Tahirli - Research və Layihələr\n",
    sprintf("Ümumi: %d layihə\n", nrow(readmes_df)),
    "\n## Layihələr:\n"
  )
  
  for (i in 1:min(10, nrow(readmes_df))) {
    kb_parts <- c(
      kb_parts,
      sprintf("\n### %s (%s)\n", readmes_df$repo[i], readmes_df$language[i]),
      substr(readmes_df$readme[i], 1, 500), # İlk 500 simvol
      "\n---\n"
    )
  }
  
  paste(kb_parts, collapse = "")
}
