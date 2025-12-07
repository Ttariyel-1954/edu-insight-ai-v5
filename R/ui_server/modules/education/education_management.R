# ==============================================================================
# EDUCATION MANAGEMENT MODULE
# Tariyel Tahirli - 22 məktəb üçün assessment sistemi
# ==============================================================================

library(DBI)
library(RSQLite)
library(mirt)
library(dplyr)

#' Add school
add_school <- function(name, code, city, type = "lisey",
                      db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO schools (name, code, city, type) VALUES (?, ?, ?, ?)",
    params = list(name, code, city, type)
  )
  
  dbDisconnect(con)
  message(sprintf("✅ School added: %s", name))
}

#' Add assessment
add_assessment <- function(school_id, assessment_type, subject, grade, date,
                          total_students, db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO assessments (school_id, assessment_type, subject, grade, date, total_students)
     VALUES (?, ?, ?, ?, ?, ?)",
    params = list(school_id, assessment_type, subject, grade, date, total_students)
  )
  
  assessment_id <- dbGetQuery(con, "SELECT last_insert_rowid() as id")$id
  
  dbDisconnect(con)
  
  message(sprintf("✅ Assessment added: ID %d", assessment_id))
  return(assessment_id)
}

#' Run IRT analysis
run_irt_analysis <- function(assessment_id, data_matrix, model_type = "2PL",
                             db_path = "data/databases/edu_insight.db") {
  
  # Run IRT model
  if (model_type == "1PL") {
    model <- mirt(data_matrix, 1, itemtype = "Rasch", verbose = FALSE)
  } else if (model_type == "2PL") {
    model <- mirt(data_matrix, 1, itemtype = "2PL", verbose = FALSE)
  } else if (model_type == "3PL") {
    model <- mirt(data_matrix, 1, itemtype = "3PL", verbose = FALSE)
  }
  
  # Extract parameters
  params <- coef(model, simplify = TRUE)$items
  
  difficulty_mean <- mean(params[, "d"])
  discrimination_mean <- mean(params[, "a1"])
  
  # Calculate reliability
  scores <- fscores(model)
  reliability <- summary(model)$reliability
  
  # Save to database
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO irt_analyses (assessment_id, model_type, difficulty_mean, 
                               discrimination_mean, reliability, analysis_date)
     VALUES (?, ?, ?, ?, ?, ?)",
    params = list(assessment_id, model_type, difficulty_mean, 
                 discrimination_mean, reliability, Sys.time())
  )
  
  # Update assessment as analyzed
  dbExecute(con, sprintf(
    "UPDATE assessments SET analyzed = 1 WHERE id = %d", assessment_id
  ))
  
  dbDisconnect(con)
  
  message(sprintf("✅ IRT Analysis complete: %s model", model_type))
  
  return(list(
    model = model,
    difficulty_mean = difficulty_mean,
    discrimination_mean = discrimination_mean,
    reliability = reliability
  ))
}

#' Get school summary
get_school_summary <- function(school_id, db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  # School info
  school <- dbGetQuery(con, sprintf("SELECT * FROM schools WHERE id = %d", school_id))
  
  # Assessment count
  assessments <- dbGetQuery(con, sprintf("
    SELECT COUNT(*) as total, SUM(analyzed) as analyzed
    FROM assessments WHERE school_id = %d
  ", school_id))
  
  # Recent IRT results
  irt_results <- dbGetQuery(con, sprintf("
    SELECT ia.*, a.subject, a.grade
    FROM irt_analyses ia
    JOIN assessments a ON ia.assessment_id = a.id
    WHERE a.school_id = %d
    ORDER BY ia.analysis_date DESC
    LIMIT 5
  ", school_id))
  
  dbDisconnect(con)
  
  list(
    school = school,
    total_assessments = assessments$total,
    analyzed_assessments = assessments$analyzed,
    recent_irt = irt_results
  )
}

#' Generate monthly report for all schools
generate_monthly_report <- function(year, month, 
                                   db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- sprintf("
    SELECT 
      s.name as school_name,
      s.code,
      COUNT(a.id) as assessments_count,
      SUM(CASE WHEN a.analyzed = 1 THEN 1 ELSE 0 END) as analyzed_count,
      AVG(ia.reliability) as avg_reliability
    FROM schools s
    LEFT JOIN assessments a ON s.id = a.school_id 
      AND strftime('%%Y', a.date) = '%04d'
      AND strftime('%%m', a.date) = '%02d'
    LEFT JOIN irt_analyses ia ON a.id = ia.assessment_id
    GROUP BY s.id
    ORDER BY s.name
  ", year, month)
  
  report <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  return(report)
}
