source("R/agents/reporters/report_generator.R", encoding = "UTF-8")
source("R/api_functions.R", encoding = "UTF-8")

cat("🤖 Testing Report Generator Agent...\n\n")

# Generate report
result <- generate_test_report(
  test_name = "Riyaziyyat Final İmtahanı",
  test_date = Sys.Date(),
  output_format = "html"
)

cat("\n✅ Report generated!\n")
cat("📄 File:", result$file, "\n")
cat("\n📊 Statistics:\n")
cat("  Students:", result$analysis$n_students, "\n")
cat("  Mean score:", round(result$analysis$mean_score, 2), "\n")
cat("  Reliability:", result$analysis$reliability, "\n")

# Open report
system(paste("open", result$file))
