# ==============================================================================
# MASTER ORCHESTRATOR - AI Agentic System
# ==============================================================================

# Load all agents
source("R/agents/analyzers/code_analyzer.R", encoding = "UTF-8")
source("R/agents/fixers/auto_fixer.R", encoding = "UTF-8")
source("R/agents/reporters/report_generator.R", encoding = "UTF-8")

#' Master Agent - Full Automated Workflow
#' @param task Task type: "analyze", "fix", "report", "full"
#' @param app_path Application path
master_agent <- function(task = "full", app_path = "app.R", ...) {
  
  cat("\n")
  cat("╔═══════════════════════════════════════════════════════════════╗\n")
  cat("║           🤖 EDU-INSIGHT AI MASTER AGENT v1.0             ║\n")
  cat("╚═══════════════════════════════════════════════════════════════╝\n\n")
  
  start_time <- Sys.time()
  results <- list(task = task, start_time = start_time)
  
  # TASK 1: Code Analysis
  if (task %in% c("analyze", "full")) {
    cat("📊 STEP 1: Code Analysis\n")
    cat("─────────────────────────────────────\n")
    results$analysis <- analyze_shiny_app(app_path)
    generate_analysis_report(results$analysis, "ANALYSIS_REPORT.md")
    cat("\n")
  }
  
  # TASK 2: Auto-Fix
  if (task %in% c("fix", "full") && !is.null(results$analysis)) {
    cat("🔧 STEP 2: Auto-Fix Issues\n")
    cat("─────────────────────────────────────\n")
    results$fixes <- auto_fix_issues(results$analysis, app_path)
    generate_fix_report(results$fixes, "FIX_REPORT.md")
    cat("\n")
  }
  
  # TASK 3: Generate Report
  if (task %in% c("report", "full")) {
    cat("📄 STEP 3: Generate Reports\n")
    cat("─────────────────────────────────────\n")
    results$report <- generate_test_report(
      test_name = "Automated Test Report",
      test_date = Sys.Date(),
      output_format = "html"
    )
    cat("\n")
  }
  
  # Summary
  end_time <- Sys.time()
  duration <- as.numeric(difftime(end_time, start_time, units = "secs"))
  
  cat("╔═══════════════════════════════════════════════════════════════╗\n")
  cat("║                    ✅ TASK COMPLETED                       ║\n")
  cat("╚═══════════════════════════════════════════════════════════════╝\n\n")
  
  cat("⏱️  Duration:", round(duration, 2), "seconds\n")
  cat("📊 Generated files:\n")
  if (!is.null(results$analysis)) cat("   - ANALYSIS_REPORT.md\n")
  if (!is.null(results$fixes)) cat("   - FIX_REPORT.md\n")
  if (!is.null(results$report)) cat("   -", results$report$file, "\n")
  
  cat("\n🎉 Master Agent completed successfully!\n\n")
  
  return(invisible(results))
}

#' Quick Commands
quick_analyze <- function(app_path = "app.R") {
  master_agent("analyze", app_path)
}

quick_fix <- function(app_path = "app.R") {
  master_agent("fix", app_path)
}

quick_report <- function() {
  master_agent("report")
}

#' AI Assistant - Natural Language Interface
ai_assistant <- function(prompt) {
  
  cat("🤖 AI Assistant processing your request...\n\n")
  
  # Parse prompt
  if (grepl("analiz|analyze|code", prompt, ignore.case = TRUE)) {
    return(master_agent("analyze"))
  } else if (grepl("düzəlt|fix|error", prompt, ignore.case = TRUE)) {
    return(master_agent("fix"))
  } else if (grepl("hesabat|report", prompt, ignore.case = TRUE)) {
    return(master_agent("report"))
  } else if (grepl("hər şey|everything|full", prompt, ignore.case = TRUE)) {
    return(master_agent("full"))
  } else {
    cat("❓ Available commands:\n")
    cat("   - 'Kodu analiz et'\n")
    cat("   - 'Xətaları düzəlt'\n")
    cat("   - 'Hesabat hazırla'\n")
    cat("   - 'Hər şeyi et'\n")
  }
}

