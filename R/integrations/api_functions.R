# ==============================================================================
# EDU-INSIGHT Dashboard - Cloud API Functions
# ==============================================================================

library(httr)
library(jsonlite)
library(rsconnect)
library(dplyr)

# ==============================================================================
# DIGITAL OCEAN FUNCTIONS
# ==============================================================================

get_digitalocean_droplets <- function() {
  do_token <- Sys.getenv("DIGITALOCEAN_TOKEN")
  
  if (do_token == "") {
    warning("DIGITALOCEAN_TOKEN tapılmadı")
    return(data.frame())
  }
  
  tryCatch({
    response <- GET(
      "https://api.digitalocean.com/v2/droplets",
      add_headers(Authorization = paste("Bearer", do_token))
    )
    
    if (response$status_code != 200) {
      warning("DigitalOcean API xətası: ", response$status_code)
      return(data.frame())
    }
    
    content <- content(response)
    droplets <- content$droplets
    
    if (length(droplets) == 0) {
      return(data.frame(
        name = character(0),
        status = character(0),
        ip = character(0),
        memory = numeric(0),
        vcpus = numeric(0),
        disk = numeric(0),
        region = character(0)
      ))
    }
    
    droplet_df <- data.frame(
      name = sapply(droplets, function(d) d$name),
      status = sapply(droplets, function(d) d$status),
      ip = sapply(droplets, function(d) {
        if (length(d$networks$v4) > 0) {
          d$networks$v4[[1]]$ip_address
        } else {
          "N/A"
        }
      }),
      memory = sapply(droplets, function(d) d$memory),
      vcpus = sapply(droplets, function(d) d$vcpus),
      disk = sapply(droplets, function(d) d$disk),
      region = sapply(droplets, function(d) d$region$name)
    )
    
    return(droplet_df)
    
  }, error = function(e) {
    warning("DigitalOcean droplets xətası: ", e$message)
    return(data.frame())
  })
}

get_digitalocean_balance <- function() {
  do_token <- Sys.getenv("DIGITALOCEAN_TOKEN")
  
  if (do_token == "") {
    return(0)
  }
  
  tryCatch({
    response <- GET(
      "https://api.digitalocean.com/v2/customers/my/balance",
      add_headers(Authorization = paste("Bearer", do_token))
    )
    
    if (response$status_code == 200) {
      content <- content(response)
      balance_str <- gsub("[^0-9.-]", "", content$account_balance)
      return(as.numeric(balance_str))
    } else {
      return(0)
    }
    
  }, error = function(e) {
    return(0)
  })
}

get_digitalocean_usage <- function() {
  do_token <- Sys.getenv("DIGITALOCEAN_TOKEN")
  
  if (do_token == "") {
    return(0)
  }
  
  tryCatch({
    response <- GET(
      "https://api.digitalocean.com/v2/customers/my/balance",
      add_headers(Authorization = paste("Bearer", do_token))
    )
    
    if (response$status_code == 200) {
      content <- content(response)
      usage_str <- gsub("[^0-9.-]", "", content$month_to_date_usage)
      return(as.numeric(usage_str))
    } else {
      return(0)
    }
    
  }, error = function(e) {
    return(0)
  })
}

# ==============================================================================
# SHINYAPPS.IO FUNCTIONS
# ==============================================================================

get_shinyapps_list <- function() {
  tryCatch({
    apps <- rsconnect::applications(account = "t01061954")
    
    if (nrow(apps) == 0) {
      return(data.frame(
        name = character(0),
        url = character(0),
        status = character(0),
        created = character(0),
        updated = character(0)
      ))
    }
    
    apps_df <- apps %>%
      select(name, url, status, created_time, updated_time) %>%
      rename(
        created = created_time,
        updated = updated_time
      ) %>%
      arrange(desc(updated))
    
    return(apps_df)
    
  }, error = function(e) {
    warning("ShinyApps list xətası: ", e$message)
    return(data.frame())
  })
}

get_shinyapps_usage <- function() {
  tryCatch({
    list(
      active_hours = 0,
      total_hours = 25,
      plan = "Free"
    )
  }, error = function(e) {
    list(
      active_hours = 0,
      total_hours = 25,
      plan = "Free"
    )
  })
}

# ==============================================================================
# GITHUB FUNCTIONS
# ==============================================================================

get_user_repos <- function(username = "Ttariyel-1954") {
  tryCatch({
    library(gh)
    
    repos <- gh("/users/:username/repos", 
                username = username,
                per_page = 100,
                sort = "updated")
    
    if (length(repos) == 0) {
      return(data.frame())
    }
    
    repos_df <- data.frame(
      name = sapply(repos, function(r) r$name),
      description = sapply(repos, function(r) ifelse(is.null(r$description), "", r$description)),
      language = sapply(repos, function(r) ifelse(is.null(r$language), "Unknown", r$language)),
      stars = sapply(repos, function(r) r$stargazers_count),
      forks = sapply(repos, function(r) r$forks_count),
      updated_at = sapply(repos, function(r) r$updated_at),
      url = sapply(repos, function(r) r$html_url)
    )
    
    return(repos_df)
    
  }, error = function(e) {
    warning("GitHub repos xətası: ", e$message)
    return(data.frame())
  })
}

get_recent_commits <- function(username = "Ttariyel-1954") {
  tryCatch({
    library(gh)
    
    events <- gh("/users/:username/events", 
                 username = username,
                 per_page = 100)
    
    push_events <- Filter(function(e) e$type == "PushEvent", events)
    
    if (length(push_events) == 0) {
      return(data.frame())
    }
    
    commits_list <- list()
    
    for (event in push_events[1:min(50, length(push_events))]) {
      repo_name <- event$repo$name
      
      for (commit in event$payload$commits) {
        commits_list <- c(commits_list, list(data.frame(
          repo = repo_name,
          message = commit$message,
          author = commit$author$name,
          date = event$created_at
        )))
      }
    }
    
    if (length(commits_list) == 0) {
      return(data.frame())
    }
    
    commits_df <- do.call(rbind, commits_list)
    commits_df <- commits_df[!duplicated(commits_df), ]
    
    return(commits_df)
    
  }, error = function(e) {
    warning("GitHub commits xətası: ", e$message)
    return(data.frame())
  })
}

get_github_stats <- function(username = "Ttariyel-1954") {
  tryCatch({
    library(gh)
    
    repos <- gh("/users/:username/repos", 
                username = username,
                per_page = 100)
    
    total_stars <- sum(sapply(repos, function(r) r$stargazers_count))
    total_forks <- sum(sapply(repos, function(r) r$forks_count))
    
    list(
      total_repos = length(repos),
      total_stars = total_stars,
      total_forks = total_forks
    )
    
  }, error = function(e) {
    list(
      total_repos = 0,
      total_stars = 0,
      total_forks = 0
    )
  })
}
