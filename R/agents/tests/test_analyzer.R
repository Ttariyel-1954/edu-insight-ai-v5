source("R/agents/analyzers/code_analyzer.R", encoding = "UTF-8")

cat("🤖 Testing Code Analyzer Agent...\n\n")

# Analyze app.R
analysis <- analyze_shiny_app("app.R")

# Generate report
generate_analysis_report(analysis, "ANALYSIS_REPORT.md")

cat("\n📄 Report yaradıldı: ANALYSIS_REPORT.md\n")
cat("\n📊 Summary:\n")
cat("  Lines:", analysis$lines, "\n")
cat("  Libraries:", length(analysis$libraries), "\n")
cat("  Issues:", length(analysis$issues), "\n")

# Show issues
if (length(analysis$issues) > 0) {
  cat("\n⚠️  Issues:\n")
  for (i in seq_along(analysis$issues)) {
    issue <- analysis$issues[[i]]
    cat(sprintf("  %d. [%s] %s\n", i, issue$severity, issue$message))
  }
}
