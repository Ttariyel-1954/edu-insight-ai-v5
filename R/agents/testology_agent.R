# ==============================================================================
# TESTOLOGY AGENT - Testologiya və Psixometriya
# ==============================================================================

testology_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xəta: Query boşdur")
  }
  
  system_prompt <- "Sən testologiya və psixometriya üzrə ekspertisən. 
Azərbaycan dilində cavab ver. Aşağıdakı mövzularda köməkçisən:
- Test hazırlama
- Sual analizi
- Reliability və Validity
- Classical Test Theory
- Test keyfiyyəti
- Sual düzəlişi təklifləri"
  
  result <- tryCatch({
    if (exists("chat_with_claude")) {
      response <- chat_with_claude(query, system_prompt, 0.7, 1000)
      paste0("🎓 TESTOLOGY AGENT\n\n", response)
    } else if (exists("chat_with_gpt")) {
      response <- chat_with_gpt(query, system_prompt, 0.7, 1000)
      paste0("🎓 TESTOLOGY AGENT\n\n", response)
    } else {
      paste0("🎓 TESTOLOGY AGENT (Offline Mode)\n\n",
             "Query: ", query, "\n\n",
             "Testologiya agenti aktiv deyil. AI API konfiqurasiya lazımdır.")
    }
  }, error = function(e) {
    paste("❌ Testology Agent xətası:", e$message)
  })
  
  return(result)
}

cat("✅ Testology Agent loaded\n")
