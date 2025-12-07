# ======================================================
# MASTER AGENT ROUTER SYSTEM (GPT-5.1 + Claude Unified)
# ======================================================

# ---------- AGENTS ----------
source("R/agents/master_agent.R")
source("R/agents/irt_agent.R")
source("R/agents/research_agent.R")
source("R/agents/r_code_agent.R")
source("R/agents/testology_agent.R")
source("R/agents/stats_agent.R")
source("R/agents/simple_agent.R")

# Assistants
source("R/agents/assistants/calendar_assistant.R")
source("R/agents/assistants/email_assistant.R")
source("R/agents/assistants/master_personal_assistant.R")
source("R/agents/assistants/memory_assistant.R")
source("R/agents/assistants/meeting_assistant.R")
source("R/agents/assistants/personal_assistant.R")
source("R/agents/assistants/research_assistant.R")

# Reporters
source("R/agents/reporters/report_generator.R")
source("R/agents/reporters/email_reporter.R")

# Analyzers
source("R/agents/analyzers/code_analyzer.R")

# Deployers
source("R/agents/deployers/github_agent.R")

# CORE
source("R/core/database_agent.R")
source("R/core/log_agent.R")
source("R/core/scheduler_agent.R")
source("R/core/performance_agent.R")

# INTEGRATIONS
source("R/integrations/gpt_integration.R")
source("R/integrations/ai_integration.R")
source("R/integrations/api_functions.R")
source("R/integrations/claude_api.R")
source("R/integrations/github_integration.R")
source("R/integrations/gmail_integration.R")
source("R/integrations/openai_api.R")

# ======================================================
# MODEL SELECTION ENGINE
# ======================================================
choose_model <- function(task) {
  if (grepl("kod|debug|R kodu", task, ignore.case = TRUE)) return("claude")
  if (grepl("hesabla|statistika|irt|rasch|item", task, ignore.case = TRUE)) return("gpt")
  if (grepl("email|məktub", task, ignore.case = TRUE)) return("gpt")
  return("gpt")
}

# ======================================================
# MAIN ROUTER
# ======================================================
route_request <- function(task) {
  
  model_used <- choose_model(task)
  
  # Calendar
  if (grepl("təqvim|calendar", task, ignore.case = TRUE)) {
    return(calendar_assistant(task, model_used))
  }
  
  # Email
  if (grepl("email|məktub", task, ignore.case = TRUE)) {
    return(email_assistant(task, model_used))
  }
  
  # IRT
  if (grepl("irt|rasch|item", task, ignore.case = TRUE)) {
    return(irt_agent(task, model_used))
  }
  
  # Research
  if (grepl("araşdır|research", task, ignore.case = TRUE)) {
    return(research_assistant(task, model_used))
  }
  
  # Github
  if (grepl("github|repo|commit", task, ignore.case = TRUE)) {
    return(github_agent(task, model_used))
  }
  
  # Code (Claude)
  if (grepl("kod|debug", task, ignore.case = TRUE)) {
    return(r_code_agent(task, model_used))
  }
  
  # Default: Personal Assistant (yalnız internal commands)
  return(personal_assistant(task, model_used))
}

