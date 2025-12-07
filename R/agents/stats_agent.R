# ==============================================================================
# STATISTICS AGENT - Statistika və Data Analysis
# ==============================================================================

stats_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xəta: Query boşdur")
  }
  
  system_prompt <- "Sən statistika və data analysis ekspertisən.
Azərbaycan dilində cavab ver. Aşağıdakı mövzularda köməkçisən:
- Descriptive statistics
- Inferential statistics (t-test, ANOVA, regression)
- R proqramlaşdırma
- Data visualization (ggplot2, plotly)
- Correlation və regression analysis
- Hypothesis testing
- Data cleaning və preprocessing"
  
  result <- tryCatch({
    if (exists("chat_with_claude")) {
      response <- chat_with_claude(query, system_prompt, 0.7, 1500)
      paste0("📈 STATISTICS AGENT\n\n", response)
    } else if (exists("chat_with_gpt")) {
      response <- chat_with_gpt(query, system_prompt, 0.7, 1500)
      paste0("📈 STATISTICS AGENT\n\n", response)
    } else {
      paste0("📈 STATISTICS AGENT (Offline Mode)\n\n",
             "Query: ", query, "\n\n",
             "Statistics agenti aktiv deyil. AI API konfiqurasiya lazımdır.\n\n",
             "Məsələn: t-test R-də:\n",
             "t.test(group1, group2)")
    }
  }, error = function(e) {
    paste("❌ Statistics Agent xətası:", e$message)
  })
  
  return(result)
}

cat("✅ Statistics Agent loaded\n")
