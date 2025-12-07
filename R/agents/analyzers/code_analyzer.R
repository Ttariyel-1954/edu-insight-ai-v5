# ==============================================================================
# CODE ANALYZER AGENT - R Shiny Analysis
# ==============================================================================

#' Analyze R Shiny Application
#' @param app_path Path to app.R or project directory
analyze_shiny_app <- function(app_path = ".") {
  
  cat("🔍 Starting Code Analysis...\n\n")
  
  # Find app.R
  if (dir.exists(app_path)) {
    app_file <- file.path(app_path, "app.R")
  } else {
    app_file <- app_path
  }
  
  if (!file.exists(app_file)) {
    return(list(success = FALSE, error = "app.R not found"))
  }
  
  # Read code
  code <- readLines(app_file, warn = FALSE)
  
  # Analysis
  analysis <- list(
    file = app_file,
    lines = length(code),
    size = file.info(app_file)$size,
    timestamp = Sys.time()
  )
  
  # 1. Find libraries
  library_lines <- grep("^library\\(|^require\\(", code, value = TRUE)
  analysis$libraries <- gsub(".*\\(|\\).*", "", library_lines)
  
  # 2. Find source files
  source_lines <- grep("^source\\(", code, value = TRUE)
  analysis$source_files <- gsub(".*\"(.*)\".*", "\\1", source_lines)
  
  # 3. Find UI structure
  ui_start <- grep("ui <-", code)[1]
  server_start <- grep("server <- function", code)[1]
  analysis$structure <- list(
    ui_start = ui_start,
    server_start = server_start,
    ui_lines = server_start - ui_start,
    server_lines = length(code) - server_start
  )
  
  # 4. Find potential issues
  analysis$issues <- find_code_issues(code)
  
  # 5. Find API keys (security check)
  analysis$security <- check_security(code)
  
  # 6. Dependencies
  analysis$dependencies <- extract_dependencies(app_path)
  
  cat("✅ Analysis Complete!\n")
  cat("📊 Lines:", analysis$lines, "\n")
  cat("📦 Libraries:", length(analysis$libraries), "\n")
  cat("⚠️  Issues:", length(analysis$issues), "\n\n")
  
  return(analysis)
}

#' Find Code Issues
find_code_issues <- function(code) {
  
  issues <- list()
  
  # Issue 1: Hard-coded credentials
  if (any(grepl("password|api_key|token.*=.*['\"]", code, ignore.case = TRUE))) {
    issues <- c(issues, list(list(
      type = "SECURITY",
      severity = "HIGH",
      message = "Hard-coded credentials detected",
      line = which(grepl("password|api_key|token.*=.*['\"]", code, ignore.case = TRUE))[1]
    )))
  }
  
  # Issue 2: Missing error handling
  function_lines <- grep("function\\(", code)
  tryCatch_lines <- grep("tryCatch", code)
  if (length(function_lines) > 5 && length(tryCatch_lines) < 3) {
    issues <- c(issues, list(list(
      type = "QUALITY",
      severity = "MEDIUM",
      message = "Insufficient error handling (tryCatch)"
    )))
  }
  
  # Issue 3: Long functions
  for (i in seq_along(function_lines)) {
    if (i < length(function_lines)) {
      func_length <- function_lines[i+1] - function_lines[i]
      if (func_length > 100) {
        issues <- c(issues, list(list(
          type = "MAINTAINABILITY",
          severity = "LOW",
          message = paste("Long function detected (", func_length, "lines)"),
          line = function_lines[i]
        )))
      }
    }
  }
  
  # Issue 4: TODO/FIXME comments
  todo_lines <- grep("TODO|FIXME|HACK", code, ignore.case = TRUE)
  if (length(todo_lines) > 0) {
    issues <- c(issues, list(list(
      type = "MAINTENANCE",
      severity = "LOW",
      message = paste(length(todo_lines), "TODO/FIXME comments found"),
      lines = todo_lines
    )))
  }
  
  return(issues)
}

#' Security Check
check_security <- function(code) {
  
  security <- list(
    has_env_file = file.exists(".Renviron"),
    has_gitignore = file.exists(".gitignore"),
    credentials_in_code = any(grepl("api.*key|token|password.*=", code, ignore.case = TRUE))
  )
  
  if (security$credentials_in_code && !security$has_env_file) {
    security$recommendation <- "Move credentials to .Renviron file"
  } else if (security$has_env_file && !security$has_gitignore) {
    security$recommendation <- "Add .gitignore to protect .Renviron"
  } else {
    security$status <- "OK"
  }
  
  return(security)
}

#' Extract Dependencies
extract_dependencies <- function(app_path) {
  
  deps <- list()
  
  # Check for DESCRIPTION file
  desc_file <- file.path(app_path, "DESCRIPTION")
  if (file.exists(desc_file)) {
    deps$from_description <- TRUE
    # Parse DESCRIPTION
  } else {
    deps$from_description <- FALSE
  }
  
  # Check for renv
  if (file.exists(file.path(app_path, "renv.lock"))) {
    deps$renv <- TRUE
  }
  
  # Check for packrat
  if (file.exists(file.path(app_path, "packrat/packrat.lock"))) {
    deps$packrat <- TRUE
  }
  
  return(deps)
}

#' Generate Analysis Report
generate_analysis_report <- function(analysis, output_file = "analysis_report.md") {
  
  report <- c(
    "# 📊 Code Analysis Report",
    "",
    paste("**Generated:** ", Sys.time()),
    paste("**File:** ", analysis$file),
    paste("**Lines:** ", analysis$lines),
    paste("**Size:** ", round(analysis$size/1024, 2), "KB"),
    "",
    "## 📦 Dependencies",
    paste("- Libraries:", length(analysis$libraries)),
    paste("  - ", analysis$libraries, collapse = "\n  - "),
    "",
    "## 🏗️ Structure",
    paste("- UI Lines:", analysis$structure$ui_lines),
    paste("- Server Lines:", analysis$structure$server_lines),
    "",
    "## ⚠️ Issues Found",
    paste("**Total Issues:**", length(analysis$issues))
  )
  
  # Add issues
  if (length(analysis$issues) > 0) {
    for (issue in analysis$issues) {
      report <- c(report, "",
                  paste("###", issue$type, "-", issue$severity),
                  paste("**Message:**", issue$message),
                  if (!is.null(issue$line)) paste("**Line:**", issue$line) else NULL)
    }
  }
  
  # Security
  report <- c(report, "",
              "## 🔒 Security",
              paste("- .Renviron:", ifelse(analysis$security$has_env_file, "✅", "❌")),
              paste("- .gitignore:", ifelse(analysis$security$has_gitignore, "✅", "❌")),
              paste("- Credentials in code:", ifelse(analysis$security$credentials_in_code, "⚠️ YES", "✅ NO")))
  
  if (!is.null(analysis$security$recommendation)) {
    report <- c(report, "",
                "**Recommendation:**", analysis$security$recommendation)
  }
  
  writeLines(report, output_file)
  cat("📄 Report saved:", output_file, "\n")
  
  return(output_file)
}
