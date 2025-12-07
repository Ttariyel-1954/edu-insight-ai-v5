source("R/agents/master_agent.R", encoding = "UTF-8")

cat("🚀 Testing Master Agent - Full Workflow\n\n")

# Run full automated workflow
results <- master_agent(task = "full", app_path = "app.R")

cat("\n📂 Check these files:\n")
cat("   1. ANALYSIS_REPORT.md\n")
cat("   2. FIX_REPORT.md\n")
cat("   3. Test_Report_*.html\n")
