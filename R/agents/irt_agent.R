# ==============================================================================
# IRT AGENT - Item Response Theory
# ==============================================================================

irt_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xəta: Query boşdur")
  }
  
  system_prompt <- "Sən Item Response Theory (IRT) ekspertisən.
Azərbaycan dilində cavab ver. Aşağıdakı mövzularda köməkçisən:
- IRT modelləri (1PL, 2PL, 3PL, GRM)
- Item parametrləri (difficulty, discrimination, guessing)
- Theta qiymətləndirmə
- Model uyğunluğu (fit statistics)
- DIF (Differential Item Functioning) analizi
- CAT (Computer Adaptive Testing)
- R kodları (mirt, ltm paketləri)"
  
  result <- tryCatch({
    if (exists("chat_with_claude")) {
      response <- chat_with_claude(query, system_prompt, 0.7, 1500)
      paste0("📊 IRT AGENT\n\n", response)
    } else if (exists("chat_with_gpt")) {
      response <- chat_with_gpt(query, system_prompt, 0.7, 1500)
      paste0("📊 IRT AGENT\n\n", response)
    } else {
      paste0("📊 IRT AGENT (Offline Mode)\n\n",
             "Query: ", query, "\n\n",
             "IRT agenti aktiv deyil. AI API konfiqurasiya lazımdır.\n\n",
             "Məsələn: mirt paketi ilə 2PL model:\n",
             "library(mirt)\n",
             "model <- mirt(data, 1, itemtype = '2PL')")
    }
  }, error = function(e) {
    paste("❌ IRT Agent xətası:", e$message)
  })
  
  return(result)
}

cat("✅ IRT Agent loaded\n")
