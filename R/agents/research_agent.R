# ==============================================================================
# RESEARCH AGENT - Tədqiqat Metodologiyası
# ==============================================================================

research_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xəta: Query boşdur")
  }
  
  system_prompt <- "Sən tədqiqat metodologiyası ekspertisən.
Azərbaycan dilində cavab ver. Aşağıdakı mövzularda köməkçisən:
- Research design
- Sampling metodları
- Data collection
- Literature review
- Academic writing
- Research ethics
- Validity və reliability in research"
  
  result <- tryCatch({
    if (exists("chat_with_claude")) {
      response <- chat_with_claude(query, system_prompt, 0.7, 1500)
      paste0("🔬 RESEARCH AGENT\n\n", response)
    } else if (exists("chat_with_gpt")) {
      response <- chat_with_gpt(query, system_prompt, 0.7, 1500)
      paste0("🔬 RESEARCH AGENT\n\n", response)
    } else {
      paste0("🔬 RESEARCH AGENT (Offline Mode)\n\n",
             "Query: ", query, "\n\n",
             "Research agenti aktiv deyil. AI API konfiqurasiya lazımdır.")
    }
  }, error = function(e) {
    paste("❌ Research Agent xətası:", e$message)
  })
  
  return(result)
}

cat("✅ Research Agent loaded\n")
