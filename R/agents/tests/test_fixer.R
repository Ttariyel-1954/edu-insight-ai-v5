source("R/agents/analyzers/code_analyzer.R", encoding = "UTF-8")
source("R/agents/fixers/auto_fixer.R", encoding = "UTF-8")

cat("🤖 Testing Auto-Fixer Agent...\n\n")

# 1. Analyze
analysis <- analyze_shiny_app("app.R")

# 2. Auto-fix
fix_result <- auto_fix_issues(analysis, "app.R")

# 3. Generate report
generate_fix_report(fix_result, "FIX_REPORT.md")

cat("\n✅ Done! Check FIX_REPORT.md\n")
