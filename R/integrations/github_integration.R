# ==============================================================================
# R/github_integration.R - GitHub API Integration with Token Fix
# ==============================================================================

# CHECK TOKEN FUNCTION
check_github_token <- function() {
  token <- Sys.getenv("GITHUB_TOKEN")
  
  if (token == "" || nchar(token) < 10) {
    cat("GitHub: No valid token found\n")
    return(FALSE)
  }
  
  cat("GitHub: Token found (length: ", nchar(token), ")\n")
  return(TRUE)
}

# GET USER REPOS
get_user_repos <- function(username) {
  has_token <- check_github_token()
  
  if (!has_token) {
    cat("GitHub: Using mock data (no token)\n")
    return(data.frame(
      name = c("edu-insight-ai", "irt-analysis", "cat-system", "testology-tools", "psychometrics-r"),
      description = c(
        "EDU-INSIGHT AI Dashboard - Full Ecosystem",
        "Item Response Theory Analysis Package",
        "Computer Adaptive Testing System",
        "Testology and Psychometrics Tools",
        "R Psychometrics Library"
      ),
      language = c("R", "R", "R", "R", "R"),
      stars = c(12, 8, 5, 3, 2),
      forks = c(3, 2, 1, 0, 0),
      updated_at = c(
        format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 86400, "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 172800, "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 259200, "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 345600, "%Y-%m-%d %H:%M:%S")
      ),
      stringsAsFactors = FALSE
    ))
  }
  
  # REAL API CALL
  token <- Sys.getenv("GITHUB_TOKEN")
  
  tryCatch({
    response <- httr::GET(
      paste0("https://api.github.com/users/", username, "/repos"),
      httr::add_headers(
        "Authorization" = paste("token", token),
        "Accept" = "application/vnd.github.v3+json"
      ),
      query = list(
        per_page = 100,
        sort = "updated",
        direction = "desc"
      )
    )
    
    if (httr::status_code(response) != 200) {
      cat("GitHub API error: ", httr::status_code(response), "\n")
      return(NULL)
    }
    
    repos <- httr::content(response, "parsed")
    
    if (length(repos) == 0) {
      cat("No repos found\n")
      return(NULL)
    }
    
    cat("GitHub: Found ", length(repos), " repositories\n")
    
    repos_df <- do.call(rbind, lapply(repos, function(repo) {
      data.frame(
        name = repo$name,
        description = ifelse(is.null(repo$description), "", repo$description),
        language = ifelse(is.null(repo$language), "Unknown", repo$language),
        stars = repo$stargazers_count,
        forks = repo$forks_count,
        updated_at = as.character(repo$updated_at),
        stringsAsFactors = FALSE
      )
    }))
    
    return(repos_df)
    
  }, error = function(e) {
    cat("GitHub error: ", e$message, "\n")
    return(NULL)
  })
}

# GET RECENT COMMITS
get_recent_commits <- function(username, max_repos = 10) {
  repos <- get_user_repos(username)
  
  if (is.null(repos) || nrow(repos) == 0) {
    return(data.frame(
      repo = c("edu-insight-ai", "irt-analysis", "cat-system"),
      message = c(
        "feat: Add AI integration with Claude & GPT",
        "fix: IRT parameter estimation bug",
        "update: Adaptive algorithm improvements"
      ),
      author = c("Tariyel Talibov", "Tariyel Talibov", "Tariyel Talibov"),
      date = c(
        format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 3600, "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 7200, "%Y-%m-%d %H:%M:%S")
      ),
      stringsAsFactors = FALSE
    ))
  }
  
  has_token <- check_github_token()
  
  if (!has_token) {
    return(data.frame(
      repo = head(repos$name, 3),
      message = c("Recent commit 1", "Recent commit 2", "Recent commit 3"),
      author = rep("Tariyel Talibov", 3),
      date = c(
        format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 3600, "%Y-%m-%d %H:%M:%S"),
        format(Sys.time() - 7200, "%Y-%m-%d %H:%M:%S")
      ),
      stringsAsFactors = FALSE
    ))
  }
  
  token <- Sys.getenv("GITHUB_TOKEN")
  all_commits <- list()
  
  for (i in 1:min(max_repos, nrow(repos))) {
    repo_name <- repos$name[i]
    
    tryCatch({
      response <- httr::GET(
        paste0("https://api.github.com/repos/", username, "/", repo_name, "/commits"),
        httr::add_headers(
          "Authorization" = paste("token", token),
          "Accept" = "application/vnd.github.v3+json"
        ),
        query = list(per_page = 5)
      )
      
      if (httr::status_code(response) == 200) {
        commits <- httr::content(response, "parsed")
        
        for (commit in commits) {
          all_commits[[length(all_commits) + 1]] <- data.frame(
            repo = repo_name,
            message = substr(commit$commit$message, 1, 100),
            author = ifelse(
              is.null(commit$commit$author$name),
              "Unknown",
              commit$commit$author$name
            ),
            date = as.character(commit$commit$author$date),
            stringsAsFactors = FALSE
          )
        }
      }
    }, error = function(e) {
      cat("Error getting commits for ", repo_name, "\n")
    })
  }
  
  if (length(all_commits) == 0) {
    return(NULL)
  }
  
  commits_df <- do.call(rbind, all_commits)
  commits_df <- commits_df[order(commits_df$date, decreasing = TRUE), ]
  
  return(head(commits_df, 50))
}

# GET GITHUB STATS
get_github_stats <- function(username) {
  repos <- get_user_repos(username)
  
  if (is.null(repos) || nrow(repos) == 0) {
    return(list(
      total_repos = 5,
      total_stars = 30,
      total_forks = 6,
      languages = c("R", "Python", "JavaScript")
    ))
  }
  
  list(
    total_repos = nrow(repos),
    total_stars = sum(repos$stars, na.rm = TRUE),
    total_forks = sum(repos$forks, na.rm = TRUE),
    languages = unique(repos$language[repos$language != "Unknown"])
  )
}

# TEST TOKEN FUNCTION
test_github_token <- function() {
  cat("\n=== GitHub Token Test ===\n")
  
  token <- Sys.getenv("GITHUB_TOKEN")
  cat("Token length: ", nchar(token), "\n")
  
  if (nchar(token) < 10) {
    cat("❌ Token yoxdur!\n")
    cat("\n~/.Renviron faylına əlavə edin:\n")
    cat("GITHUB_TOKEN=ghp_sizin_tokeniniz\n")
    return(FALSE)
  }
  
  cat("Token prefix: ", substr(token, 1, 10), "...\n")
  cat("\nAPI test...\n")
  
  tryCatch({
    response <- httr::GET(
      "https://api.github.com/user",
      httr::add_headers(
        "Authorization" = paste("token", token),
        "Accept" = "application/vnd.github.v3+json"
      )
    )
    
    if (httr::status_code(response) == 200) {
      user <- httr::content(response, "parsed")
      cat("✅ Token işləyir!\n")
      cat("User: ", user$login, "\n")
      cat("Name: ", user$name, "\n")
      return(TRUE)
    } else {
      cat("❌ Token səhvdir! Status: ", httr::status_code(response), "\n")
      return(FALSE)
    }
  }, error = function(e) {
    cat("❌ Xəta: ", e$message, "\n")
    return(FALSE)
  })
}