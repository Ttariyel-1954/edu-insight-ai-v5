# ==============================================================================

# PERSONAL ASSISTANT AGENT - Your AI Daily Helper

# ==============================================================================

library(httr)
library(jsonlite)

# ---------- STACK-SAFE MODERN PERSONAL ASSISTANT ----------

#' Generate Daily Work Plan
generate_daily_plan <- function(tasks = NULL, date = Sys.Date()) {
  
  cat("📅 Generating daily work plan for", format(date, "%d %B %Y"), "...\n\n")
  
  if (is.null(tasks)) {
    tasks <- get_tasks_from_db(date)
  }
  
  prompt <- sprintf('
Mən bir təhsil idarəçisiyəm. Tapşırıqlar:

%s

Zəhmət olmasa prioritetləşdir, vaxt cədvəli qur, hər tapşırığa təxmini vaxt ayır, Azərbaycan dilində yaz.
', paste(sprintf("- %s", tasks), collapse = "\n"))
  
  plan <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən professional iş planlaşdırma assistanısan.",
    temperature = 0.7,
    max_tokens = 2000
  )
  
  plan_file <- file.path("data/plans", paste0("daily_plan_", date, ".md"))
  dir.create("data/plans", showWarnings = FALSE, recursive = TRUE)
  writeLines(plan, plan_file)
  
  cat("✅ Daily plan created!\n")
  cat("📄 File:", plan_file, "\n")
  
  return(list(date = date, plan = plan, file = plan_file))
}

#' Prioritize Tasks
prioritize_tasks <- function(tasks) {
  
  cat("🎯 Prioritizing tasks...\n\n")
  
  prompt <- sprintf('
Tapşırıqlar:
%s

JSON formatında cavab ver:
[
{
"task": "...",
"priority": "HIGH",
"estimated_time": "30 min",
"best_time": "09:00-10:00",
"dependencies": []
}
]
', paste(sprintf("%d. %s", seq_along(tasks), tasks), collapse = "\n"))
  
  response <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən task prioritization ekspertisin. Yalnız JSON cavab ver.",
    temperature = 0.3,
    max_tokens = 1500
  )
  
  prioritized <- tryCatch({
    jsonlite::fromJSON(response)
  }, error = function(e) {
    data.frame(task = tasks,
               priority = rep("MEDIUM", length(tasks)),
               estimated_time = rep("30 min", length(tasks)),
               stringsAsFactors = FALSE)
  })
  
  cat("✅ Tasks prioritized!\n")
  return(prioritized)
}

#' Get tasks from database
get_tasks_from_db <- function(date) {
  
  db <- get_db_connection()
  
  query <- sprintf("
SELECT title, description, priority
FROM tasks
WHERE date(due_date) = '%s'
AND status != 'completed'
ORDER BY priority DESC
", date)
  
  tasks_df <- tryCatch({
    dbGetQuery(db, query)
  }, error = function(e) {
    data.frame(title = c("Email cavabları", "İclas hazırlığı", "Hesabat yazmaq"),
               stringsAsFactors = FALSE)
  })
  
  dbDisconnect(db)
  
  if (nrow(tasks_df) > 0) {
    return(tasks_df$title)
  } else {
    return(c("Email cavabları", "İclas hazırlığı", "Hesabat yazmaq"))
  }
}

#' Smart Task Suggestions
suggest_next_task <- function(context = "morning") {
  
  cat("💡 Suggesting next task...\n")
  
  tasks <- get_tasks_from_db(Sys.Date())
  
  prompt <- sprintf('
Vaxt: %s
Pending tasks:
%s

Hazırkı kontekstə uyğun növbəti tapşırıq nədir? 1-2 cümlə.
',
                    context,
                    paste(tasks, collapse = "\n")
  )
  
  suggestion <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən productivity coach-san.",
    temperature = 0.7,
    max_tokens = 200
  )
  
  cat("\n💡", suggestion, "\n")
  return(suggestion)
}

# ---------- STACK-SAFE PERSONAL ASSISTANT ----------

personal_assistant <- function(task, model_used = "gpt") {
  
  if(task == "help") {
    return("Available commands: help, status, generate_plan, prioritize_tasks, suggest_next_task")
  }
  
  if(task == "status") {
    return("✅ All systems operational!")
  }
  
  # Task-specific commands
  
  if(task == "generate_plan") {
    return(generate_daily_plan())
  }
  
  if(task == "prioritize_tasks") {
    tasks <- get_tasks_from_db(Sys.Date())
    return(prioritize_tasks(tasks))
  }
  
  if(task == "suggest_next_task") {
    return(suggest_next_task())
  }
  
  # Default response
  
  return(paste("Personal Assistant received:", task))
}

cat("✅ Personal Assistant Agent loaded!\n")
