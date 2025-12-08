# ==============================================================================
# DATABASE TEST BANK AGENT - FINAL VERSION
# ==============================================================================
# Comprehensive agent for educational assessment database management
# Optimized for SQLite with full CTT-IRT integration
# Author: Tariyel Talibov
# Version: 2.0
# Date: 2024-12-07
# ==============================================================================

library(DBI)
library(RSQLite)
library(dplyr)
library(jsonlite)
library(lubridate)

cat("\n🎯 Database Test Bank Agent v2.0 yüklənir...\n")

# ==============================================================================
# 1. DATABASE CONNECTION MANAGER
# ==============================================================================

#' Create SQLite Database Connection
#' @param db_path Database file path
#' @return Database connection object
create_db_connection <- function(db_path = "data/test_bank.db") {
  tryCatch({
    # Ensure directory exists
    dir.create(dirname(db_path), showWarnings = FALSE, recursive = TRUE)
    
    con <- dbConnect(SQLite(), db_path)
    cat("✅ SQLite bağlantısı: ", db_path, "\n")
    return(con)
    
  }, error = function(e) {
    cat("❌ Bağlantı xətası:", conditionMessage(e), "\n")
    return(NULL)
  })
}

#' Close Database Connection
#' @param con Database connection
close_db_connection <- function(con) {
  if (!is.null(con) && dbIsValid(con)) {
    dbDisconnect(con)
    cat("✅ Bağlantı bağlandı\n")
  }
}

# ==============================================================================
# 2. DATABASE SCHEMA CREATION (SQLite Optimized)
# ==============================================================================

#' Create Complete Test Bank Schema for SQLite
#' @param con Database connection
#' @return TRUE if successful
create_test_bank_schema <- function(con) {
  
  cat("\n📊 Test Bank Schema yaradılır...\n\n")
  
  # --------------------------------------------------------------------------
  # TABLE 1: SUBJECTS (Fənlər)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS subjects (
      subject_id INTEGER PRIMARY KEY AUTOINCREMENT,
      subject_code TEXT UNIQUE NOT NULL,
      subject_name TEXT NOT NULL,
      subject_name_en TEXT,
      description TEXT,
      total_items INTEGER DEFAULT 0,
      created_at TEXT DEFAULT (datetime('now','localtime')),
      updated_at TEXT DEFAULT (datetime('now','localtime'))
    );")
  cat("✅ subjects\n")
  
  # --------------------------------------------------------------------------
  # TABLE 2: CONTENT AREAS (Məzmun sahələri)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS content_areas (
      area_id INTEGER PRIMARY KEY AUTOINCREMENT,
      subject_id INTEGER NOT NULL,
      area_code TEXT NOT NULL,
      area_name TEXT NOT NULL,
      area_name_en TEXT,
      description TEXT,
      weight REAL DEFAULT 0.00,
      item_count INTEGER DEFAULT 0,
      created_at TEXT DEFAULT (datetime('now','localtime')),
      UNIQUE(subject_id, area_code),
      FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE CASCADE
    );")
  cat("✅ content_areas\n")
  
  # --------------------------------------------------------------------------
  # TABLE 3: ITEM TYPES (Tapşırıq növləri)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS item_types (
      type_id INTEGER PRIMARY KEY AUTOINCREMENT,
      type_code TEXT UNIQUE NOT NULL,
      type_name TEXT NOT NULL,
      type_name_en TEXT,
      description TEXT,
      scoring_method TEXT DEFAULT 'dichotomous',
      created_at TEXT DEFAULT (datetime('now','localtime'))
    );")
  cat("✅ item_types\n")
  
  # --------------------------------------------------------------------------
  # TABLE 4: TEST ITEMS (Tapşırıqlar)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS test_items (
      item_id INTEGER PRIMARY KEY AUTOINCREMENT,
      item_code TEXT UNIQUE NOT NULL,
      subject_id INTEGER NOT NULL,
      area_id INTEGER NOT NULL,
      type_id INTEGER NOT NULL,
      
      -- Content
      item_text TEXT NOT NULL,
      item_text_en TEXT,
      stimulus TEXT,
      has_image INTEGER DEFAULT 0,
      image_path TEXT,
      image_description TEXT,
      
      -- Options (JSON text)
      options TEXT,
      correct_answer TEXT NOT NULL,
      
      -- Classical Test Theory parameters
      difficulty_level TEXT CHECK(difficulty_level IN ('asan', 'orta', 'çətin')),
      p_value REAL CHECK(p_value >= 0 AND p_value <= 1),
      discrimination_index REAL CHECK(discrimination_index >= -1 AND discrimination_index <= 1),
      
      -- Item Response Theory parameters
      irt_a REAL CHECK(irt_a >= 0),
      irt_b REAL,
      irt_c REAL CHECK(irt_c >= 0 AND irt_c <= 1),
      fisher_information REAL,
      
      -- Metadata
      cognitive_level TEXT,
      bloom_level TEXT,
      time_limit INTEGER,
      max_score REAL DEFAULT 1.00,
      
      -- Status
      status TEXT DEFAULT 'active' CHECK(status IN ('draft', 'reviewed', 'active', 'retired')),
      usage_count INTEGER DEFAULT 0,
      
      -- Timestamps
      created_by TEXT,
      created_at TEXT DEFAULT (datetime('now','localtime')),
      updated_at TEXT DEFAULT (datetime('now','localtime')),
      
      FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
      FOREIGN KEY (area_id) REFERENCES content_areas(area_id),
      FOREIGN KEY (type_id) REFERENCES item_types(type_id)
    );")
  cat("✅ test_items\n")
  
  # --------------------------------------------------------------------------
  # TABLE 5: ITEM STATISTICS (Tapşırıq statistikası)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS item_statistics (
      stat_id INTEGER PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER NOT NULL,
      administration_date TEXT NOT NULL,
      n_examinees INTEGER NOT NULL,
      n_correct INTEGER NOT NULL,
      n_omitted INTEGER DEFAULT 0,
      p_value REAL,
      point_biserial REAL,
      biserial REAL,
      distractor_analysis TEXT,
      infit REAL,
      outfit REAL,
      created_at TEXT DEFAULT (datetime('now','localtime')),
      FOREIGN KEY (item_id) REFERENCES test_items(item_id) ON DELETE CASCADE
    );")
  cat("✅ item_statistics\n")
  
  # --------------------------------------------------------------------------
  # TABLE 6: TESTS (İmtahanlar)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS tests (
      test_id INTEGER PRIMARY KEY AUTOINCREMENT,
      test_code TEXT UNIQUE NOT NULL,
      test_name TEXT NOT NULL,
      subject_id INTEGER,
      test_type TEXT CHECK(test_type IN ('summative', 'formative', 'diagnostic')),
      total_items INTEGER DEFAULT 0,
      total_score REAL DEFAULT 0.00,
      time_limit INTEGER,
      created_at TEXT DEFAULT (datetime('now','localtime')),
      scheduled_date TEXT,
      status TEXT DEFAULT 'draft',
      FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
    );")
  cat("✅ tests\n")
  
  # --------------------------------------------------------------------------
  # TABLE 7: TEST ITEMS MAPPING
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS test_items_map (
      map_id INTEGER PRIMARY KEY AUTOINCREMENT,
      test_id INTEGER NOT NULL,
      item_id INTEGER NOT NULL,
      item_position INTEGER NOT NULL,
      item_weight REAL DEFAULT 1.00,
      UNIQUE(test_id, item_position),
      FOREIGN KEY (test_id) REFERENCES tests(test_id) ON DELETE CASCADE,
      FOREIGN KEY (item_id) REFERENCES test_items(item_id)
    );")
  cat("✅ test_items_map\n")
  
  # --------------------------------------------------------------------------
  # TABLE 8: RESPONSE DATA (Cavablar)
  # --------------------------------------------------------------------------
  
  dbExecute(con, "
    CREATE TABLE IF NOT EXISTS response_data (
      response_id INTEGER PRIMARY KEY AUTOINCREMENT,
      test_id INTEGER,
      item_id INTEGER,
      examinee_id TEXT NOT NULL,
      response TEXT,
      is_correct INTEGER,
      score REAL,
      response_time INTEGER,
      response_date TEXT DEFAULT (datetime('now','localtime')),
      FOREIGN KEY (test_id) REFERENCES tests(test_id),
      FOREIGN KEY (item_id) REFERENCES test_items(item_id)
    );")
  cat("✅ response_data\n")
  
  # Create indexes for performance
  dbExecute(con, "CREATE INDEX IF NOT EXISTS idx_examinee ON response_data(examinee_id);")
  dbExecute(con, "CREATE INDEX IF NOT EXISTS idx_item ON response_data(item_id);")
  dbExecute(con, "CREATE INDEX IF NOT EXISTS idx_test ON response_data(test_id);")
  cat("✅ indexes\n")
  
  cat("\n✅ Schema uğurla yaradıldı!\n")
  return(TRUE)
}

# ==============================================================================
# 3. DATA INSERTION FUNCTIONS
# ==============================================================================

#' Insert Subject
#' @param con Database connection
#' @param code Subject code (e.g., "MATH")
#' @param name Subject name in Azerbaijani
#' @param name_en Subject name in English
#' @param description Description
#' @return Subject ID
insert_subject <- function(con, code, name, name_en = "", description = "") {
  
  sql <- "INSERT INTO subjects (subject_code, subject_name, subject_name_en, description) 
          VALUES (?, ?, ?, ?)"
  
  tryCatch({
    dbExecute(con, sql, params = list(code, name, name_en, description))
    id <- dbGetQuery(con, "SELECT last_insert_rowid() as id")$id
    cat("✅ Fənn:", name, "(ID:", id, ")\n")
    return(id)
  }, error = function(e) {
    # If already exists, get existing ID
    result <- dbGetQuery(con, "SELECT subject_id FROM subjects WHERE subject_code = ?", 
                         params = list(code))
    if (nrow(result) > 0) {
      cat("ℹ️  Fənn mövcuddur:", name, "(ID:", result$subject_id, ")\n")
      return(result$subject_id)
    }
    cat("❌ Xəta:", conditionMessage(e), "\n")
    return(NULL)
  })
}

#' Insert Content Area
#' @param con Database connection
#' @param subject_id Subject ID
#' @param area_code Area code (e.g., "ALG")
#' @param area_name Area name in Azerbaijani
#' @param area_name_en Area name in English
#' @param description Description
#' @param weight Weight percentage
#' @return Area ID
insert_content_area <- function(con, subject_id, area_code, area_name, 
                                area_name_en = "", description = "", weight = 0) {
  
  sql <- "INSERT INTO content_areas (subject_id, area_code, area_name, area_name_en, description, weight)
          VALUES (?, ?, ?, ?, ?, ?)"
  
  tryCatch({
    dbExecute(con, sql, params = list(subject_id, area_code, area_name, area_name_en, description, weight))
    id <- dbGetQuery(con, "SELECT last_insert_rowid() as id")$id
    cat("✅ Sahə:", area_name, "(ID:", id, ")\n")
    return(id)
  }, error = function(e) {
    # If already exists, get existing ID
    result <- dbGetQuery(con, 
                         "SELECT area_id FROM content_areas WHERE subject_id = ? AND area_code = ?",
                         params = list(subject_id, area_code))
    if (nrow(result) > 0) {
      cat("ℹ️  Sahə mövcuddur:", area_name, "(ID:", result$area_id, ")\n")
      return(result$area_id)
    }
    cat("❌ Xəta:", conditionMessage(e), "\n")
    return(NULL)
  })
}

#' Insert Item Type
#' @param con Database connection
#' @param type_code Type code (e.g., "MC")
#' @param type_name Type name in Azerbaijani
#' @param type_name_en Type name in English
#' @param description Description
#' @param scoring_method Scoring method
#' @return Type ID
insert_item_type <- function(con, type_code, type_name, type_name_en = "", 
                             description = "", scoring_method = "dichotomous") {
  
  sql <- "INSERT INTO item_types (type_code, type_name, type_name_en, description, scoring_method)
          VALUES (?, ?, ?, ?, ?)"
  
  tryCatch({
    dbExecute(con, sql, params = list(type_code, type_name, type_name_en, description, scoring_method))
    id <- dbGetQuery(con, "SELECT last_insert_rowid() as id")$id
    cat("✅ Növ:", type_name, "(ID:", id, ")\n")
    return(id)
  }, error = function(e) {
    # If already exists, get existing ID
    result <- dbGetQuery(con, "SELECT type_id FROM item_types WHERE type_code = ?", 
                         params = list(type_code))
    if (nrow(result) > 0) {
      cat("ℹ️  Növ mövcuddur:", type_name, "(ID:", result$type_id, ")\n")
      return(result$type_id)
    }
    cat("❌ Xəta:", conditionMessage(e), "\n")
    return(NULL)
  })
}

#' Insert Test Item
#' @param con Database connection
#' @param item_code Unique item code
#' @param subject_id Subject ID
#' @param area_id Content area ID
#' @param type_id Item type ID
#' @param item_text Item text in Azerbaijani
#' @param options List of options
#' @param correct_answer Correct answer (A, B, C, D, E)
#' @param difficulty_level Difficulty level (asan, orta, çətin)
#' @param p_value P-value (proportion correct)
#' @param discrimination Discrimination index
#' @param irt_a IRT discrimination parameter
#' @param irt_b IRT difficulty parameter
#' @param irt_c IRT guessing parameter
#' @param fisher_info Fisher information
#' @param has_image Has image (TRUE/FALSE)
#' @param image_path Image file path
#' @param cognitive_level Cognitive level
#' @param created_by Creator name
#' @return Item ID
insert_test_item <- function(con, item_code, subject_id, area_id, type_id,
                             item_text, options, correct_answer,
                             difficulty_level = "orta",
                             p_value = NULL, discrimination = NULL,
                             irt_a = NULL, irt_b = NULL, irt_c = NULL,
                             fisher_info = NULL,
                             has_image = FALSE, image_path = "",
                             cognitive_level = "", created_by = "system") {
  
  # Convert options to JSON
  options_json <- jsonlite::toJSON(options, auto_unbox = TRUE)
  
  sql <- "INSERT INTO test_items 
          (item_code, subject_id, area_id, type_id, item_text, options, correct_answer,
           difficulty_level, p_value, discrimination_index, irt_a, irt_b, irt_c, fisher_information,
           has_image, image_path, cognitive_level, created_by, status)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')"
  
  tryCatch({
    dbExecute(con, sql, params = list(
      item_code, subject_id, area_id, type_id, item_text, as.character(options_json), correct_answer,
      difficulty_level, p_value, discrimination, irt_a, irt_b, irt_c, fisher_info,
      as.integer(has_image), image_path, cognitive_level, created_by
    ))
    
    id <- dbGetQuery(con, "SELECT last_insert_rowid() as id")$id
    return(id)
    
  }, error = function(e) {
    cat("❌ Item xətası (", item_code, "):", conditionMessage(e), "\n")
    return(NULL)
  })
}

# ==============================================================================
# 4. CTT-IRT RELATIONSHIP CALCULATIONS
# ==============================================================================

#' Calculate IRT parameters from Classical parameters
#' @param p_value Item difficulty (proportion correct)
#' @param discrimination Point-biserial correlation
#' @param guessing Guessing parameter (default 0.2 for 5-option MC)
#' @return List with IRT parameters (a, b, c, fisher_info)
classical_to_irt <- function(p_value, discrimination, guessing = 0.2) {
  
  # Adjust p-value for guessing
  p_adjusted <- (p_value - guessing) / (1 - guessing)
  p_adjusted <- pmax(0.01, pmin(0.99, p_adjusted))
  
  # IRT difficulty parameter (b)
  b <- -qnorm(p_adjusted)
  
  # IRT discrimination parameter (a)
  D <- 1.7  # Scaling constant
  a <- discrimination * sqrt((1 - p_value) / p_value) * D
  a <- pmax(0.3, pmin(2.5, a))  # Bound between 0.3 and 2.5
  
  # Guessing parameter (c)
  c <- guessing
  
  # Fisher information at theta = 0
  fisher_info <- (a^2 * (1 - c)^2) / (c + exp(D * a * (0 - b)))
  
  return(list(
    a = round(a, 3),
    b = round(b, 3),
    c = round(c, 3),
    fisher_info = round(fisher_info, 4)
  ))
}

#' Calculate Classical parameters from IRT parameters
#' @param a IRT discrimination parameter
#' @param b IRT difficulty parameter
#' @param c IRT guessing parameter
#' @param theta Ability level (default 0)
#' @return List with classical parameters (p_value, discrimination, difficulty_level)
irt_to_classical <- function(a, b, c, theta = 0) {
  
  D <- 1.7
  
  # P-value at theta = 0
  p_value <- c + (1 - c) / (1 + exp(-D * a * (theta - b)))
  
  # Approximate point-biserial correlation
  discrimination <- (a * (1 - c) * exp(-D * a * (theta - b))) / 
    (D * (1 + exp(-D * a * (theta - b)))^2)
  
  # Difficulty classification
  if (p_value < 0.4) {
    difficulty_level <- "çətin"
  } else if (p_value < 0.7) {
    difficulty_level <- "orta"
  } else {
    difficulty_level <- "asan"
  }
  
  return(list(
    p_value = round(p_value, 3),
    discrimination = round(discrimination, 3),
    difficulty_level = difficulty_level
  ))
}

# ==============================================================================
# 5. QUERY FUNCTIONS
# ==============================================================================

#' Get all items by subject
#' @param con Database connection
#' @param subject_code Subject code
#' @return Data frame with items
get_items_by_subject <- function(con, subject_code) {
  sql <- "SELECT ti.*, s.subject_name, ca.area_name, it.type_name
          FROM test_items ti
          JOIN subjects s ON ti.subject_id = s.subject_id
          JOIN content_areas ca ON ti.area_id = ca.area_id
          JOIN item_types it ON ti.type_id = it.type_id
          WHERE s.subject_code = ? AND ti.status = 'active'
          ORDER BY ti.item_code"
  
  result <- dbGetQuery(con, sql, params = list(subject_code))
  return(result)
}

#' Search items by criteria
#' @param con Database connection
#' @param subject_code Subject code (optional)
#' @param difficulty Difficulty level (optional)
#' @param irt_b_min Minimum IRT b parameter (optional)
#' @param irt_b_max Maximum IRT b parameter (optional)
#' @return Data frame with items
search_items <- function(con, subject_code = NULL, difficulty = NULL, 
                         irt_b_min = NULL, irt_b_max = NULL) {
  
  sql <- "SELECT ti.*, s.subject_name, ca.area_name 
          FROM test_items ti
          JOIN subjects s ON ti.subject_id = s.subject_id
          JOIN content_areas ca ON ti.area_id = ca.area_id
          WHERE ti.status = 'active'"
  
  params <- list()
  
  if (!is.null(subject_code)) {
    sql <- paste0(sql, " AND s.subject_code = ?")
    params <- c(params, subject_code)
  }
  
  if (!is.null(difficulty)) {
    sql <- paste0(sql, " AND ti.difficulty_level = ?")
    params <- c(params, difficulty)
  }
  
  if (!is.null(irt_b_min)) {
    sql <- paste0(sql, " AND ti.irt_b >= ?")
    params <- c(params, irt_b_min)
  }
  
  if (!is.null(irt_b_max)) {
    sql <- paste0(sql, " AND ti.irt_b <= ?")
    params <- c(params, irt_b_max)
  }
  
  sql <- paste0(sql, " ORDER BY ti.item_code")
  
  result <- dbGetQuery(con, sql, params = params)
  return(result)
}

# ==============================================================================
# 6. DATABASE STATISTICS
# ==============================================================================

#' Get comprehensive database statistics
#' @param con Database connection
#' @return List with statistics
get_db_statistics <- function(con) {
  
  stats <- list()
  
  # Basic counts
  stats$total_subjects <- dbGetQuery(con, "SELECT COUNT(*) as n FROM subjects")$n
  stats$total_areas <- dbGetQuery(con, "SELECT COUNT(*) as n FROM content_areas")$n
  stats$total_items <- dbGetQuery(con, "SELECT COUNT(*) as n FROM test_items WHERE status='active'")$n
  stats$total_tests <- dbGetQuery(con, "SELECT COUNT(*) as n FROM tests")$n
  
  # Items by subject
  stats$items_by_subject <- dbGetQuery(con, 
                                       "SELECT s.subject_name, COUNT(ti.item_id) as n_items 
     FROM subjects s
     LEFT JOIN test_items ti ON s.subject_id = ti.subject_id AND ti.status = 'active'
     GROUP BY s.subject_name
     ORDER BY s.subject_name")
  
  # Items by difficulty
  stats$items_by_difficulty <- dbGetQuery(con,
                                          "SELECT difficulty_level, COUNT(*) as n_items
     FROM test_items
     WHERE status = 'active' AND difficulty_level IS NOT NULL
     GROUP BY difficulty_level
     ORDER BY 
       CASE difficulty_level
         WHEN 'asan' THEN 1
         WHEN 'orta' THEN 2
         WHEN 'çətin' THEN 3
       END")
  
  # Items by content area
  stats$items_by_area <- dbGetQuery(con,
                                    "SELECT s.subject_name, ca.area_name, COUNT(ti.item_id) as n_items
     FROM content_areas ca
     JOIN subjects s ON ca.subject_id = s.subject_id
     LEFT JOIN test_items ti ON ca.area_id = ti.area_id AND ti.status = 'active'
     GROUP BY s.subject_name, ca.area_name
     ORDER BY s.subject_name, ca.area_name")
  
  return(stats)
}

#' Print database statistics
#' @param stats Statistics list from get_db_statistics()
print_db_statistics <- function(stats) {
  
  cat("\n")
  cat(rep("=", 70), "\n", sep = "")
  cat("                    DATABASE STATISTICS\n")
  cat(rep("=", 70), "\n\n", sep = "")
  
  cat("📊 Ümumi Statistika:\n")
  cat("   • Fənlər:", stats$total_subjects, "\n")
  cat("   • Məzmun sahələri:", stats$total_areas, "\n")
  cat("   • Aktiv tapşırıqlar:", stats$total_items, "\n")
  cat("   • İmtahanlar:", stats$total_tests, "\n\n")
  
  if (nrow(stats$items_by_subject) > 0) {
    cat("📚 Fən üzrə tapşırıqlar:\n")
    for (i in 1:nrow(stats$items_by_subject)) {
      cat(sprintf("   • %-20s : %3d\n", 
                  stats$items_by_subject$subject_name[i], 
                  stats$items_by_subject$n_items[i]))
    }
    cat("\n")
  }
  
  if (nrow(stats$items_by_difficulty) > 0) {
    cat("📊 Çətinlik üzrə tapşırıqlar:\n")
    for (i in 1:nrow(stats$items_by_difficulty)) {
      cat(sprintf("   • %-10s : %3d\n",
                  stats$items_by_difficulty$difficulty_level[i],
                  stats$items_by_difficulty$n_items[i]))
    }
    cat("\n")
  }
  
  if (nrow(stats$items_by_area) > 0) {
    cat("🎯 Məzmun sahəsi üzrə tapşırıqlar:\n")
    current_subject <- ""
    for (i in 1:nrow(stats$items_by_area)) {
      if (stats$items_by_area$subject_name[i] != current_subject) {
        current_subject <- stats$items_by_area$subject_name[i]
        cat("\n   ", current_subject, ":\n", sep = "")
      }
      cat(sprintf("      • %-35s : %3d\n",
                  stats$items_by_area$area_name[i],
                  stats$items_by_area$n_items[i]))
    }
    cat("\n")
  }
  
  cat(rep("=", 70), "\n", sep = "")
}

#' Export items to CSV
#' @param con Database connection
#' @param output_file Output file path
#' @return Output file path
export_items_csv <- function(con, output_file = "exports/test_items_export.csv") {
  
  # Ensure directory exists
  dir.create(dirname(output_file), showWarnings = FALSE, recursive = TRUE)
  
  sql <- "SELECT ti.*, s.subject_name, ca.area_name, it.type_name
          FROM test_items ti
          JOIN subjects s ON ti.subject_id = s.subject_id
          JOIN content_areas ca ON ti.area_id = ca.area_id
          JOIN item_types it ON ti.type_id = it.type_id
          WHERE ti.status = 'active'
          ORDER BY s.subject_code, ti.item_code"
  
  items <- dbGetQuery(con, sql)
  write.csv(items, output_file, row.names = FALSE, fileEncoding = "UTF-8")
  
  cat("✅ Export edildi:", output_file, "\n")
  cat("   Tapşırıq sayı:", nrow(items), "\n")
  
  return(output_file)
}

# ==============================================================================
# INITIALIZATION COMPLETE
# ==============================================================================

cat("\n✅ Database Test Bank Agent v2.0 yükləndi!\n")
cat("   • Connection: create_db_connection()\n")
cat("   • Schema: create_test_bank_schema()\n")
cat("   • Insert: insert_subject(), insert_content_area(), insert_item_type(), insert_test_item()\n")
cat("   • Query: get_items_by_subject(), search_items()\n")
cat("   • Stats: get_db_statistics(), print_db_statistics()\n")
cat("   • CTT-IRT: classical_to_irt(), irt_to_classical()\n")
cat("   • Export: export_items_csv()\n\n")