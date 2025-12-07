simple_agent_run <- function(query) {
  
  if (is.null(query) || query == "") {
    return("Xeta: Query boshdur")
  }
  
  result <- paste0(
    "Echo Agent Cavabi:\n\n",
    "Sualiniz: ", query, "\n",
    "Zaman: ", Sys.time(), "\n",
    "Status: Agent isleyir!"
  )
  
  return(result)
}

cat("Simple AI Agent loaded\n")
