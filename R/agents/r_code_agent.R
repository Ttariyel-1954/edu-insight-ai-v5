# ==============================================================================
# R CODE AGENT - R Proqramlaşdırma Köməkçisi
# ==============================================================================

r_code_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xəta: Query boşdur")
  }
  
  system_prompt <- "Sən R proqramlaşdırma ekspertisən.
Azərbaycan dilində izahat ver, kod isə R dilində yaz. Köməkçisən:
- R Shiny apps
- Data manipulation (dplyr, tidyr)
- Visualization (ggplot2, plotly)
- Statistical packages (mirt, ltm, psych)
- Database connections (DBI, RSQLite)
- Code optimization
- Debugging

Cavablarında işlək R kodları ver."
  
  result <- tryCatch({
    if (exists("chat_with_claude")) {
      response <- chat_with_claude(query, system_prompt, 0.7, 2000)
      paste0("💻 R CODE AGENT\n\n", response)
    } else if (exists("chat_with_gpt")) {
      response <- chat_with_gpt(query, system_prompt, 0.7, 2000)
      paste0("💻 R CODE AGENT\n\n", response)
    } else {
      paste0("💻 R CODE AGENT (Offline Mode)\n\n",
             "Query: ", query, "\n\n",
             "R Code agenti aktiv deyil. AI API konfiqurasiya lazımdır.")
    }
  }, error = function(e) {
    paste("❌ R Code Agent xətası:", e$message)
  })
  
  return(result)
}

cat("✅ R Code Agent loaded\n")
