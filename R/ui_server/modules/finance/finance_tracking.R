# ==============================================================================
# FINANCE TRACKING MODULE
# ==============================================================================

library(DBI)
library(RSQLite)
library(dplyr)
library(lubridate)

#' Add transaction
add_transaction <- function(date, amount, type, category, description = "", 
                           payment_method = "cash", currency = "AZN",
                           db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  dbExecute(con,
    "INSERT INTO transactions (date, amount, type, category, description, payment_method, currency)
     VALUES (?, ?, ?, ?, ?, ?, ?)",
    params = list(date, amount, type, category, description, payment_method, currency)
  )
  
  dbDisconnect(con)
  
  message(sprintf("✅ Transaction added: %s AZN (%s)", amount, type))
}

#' Get monthly summary
get_monthly_summary <- function(year = year(Sys.Date()), 
                               month = month(Sys.Date()),
                               db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- sprintf("
    SELECT 
      type,
      SUM(amount) as total,
      COUNT(*) as count
    FROM transactions
    WHERE strftime('%%Y', date) = '%04d'
      AND strftime('%%m', date) = '%02d'
    GROUP BY type
  ", year, month)
  
  summary <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  return(summary)
}

#' Get spending by category
get_spending_by_category <- function(year = year(Sys.Date()), 
                                     month = month(Sys.Date()),
                                     db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  query <- sprintf("
    SELECT 
      category,
      SUM(amount) as total_amount,
      COUNT(*) as count
    FROM transactions
    WHERE type = 'expense'
      AND strftime('%%Y', date) = '%04d'
      AND strftime('%%m', date) = '%02d'
    GROUP BY category
  ", year, month)
  
  spending <- dbGetQuery(con, query)
  dbDisconnect(con)
  
  return(spending)
}

#' Check budget status
check_budget_status <- function(db_path = "data/databases/edu_insight.db") {
  
  con <- dbConnect(SQLite(), db_path)
  
  current_year <- year(Sys.Date())
  current_month <- month(Sys.Date())
  
  # Get budgets
  budgets <- dbGetQuery(con, sprintf("
    SELECT * FROM budgets 
    WHERE year = %d AND month = %d
  ", current_year, current_month))
  
  if (nrow(budgets) == 0) {
    dbDisconnect(con)
    return(data.frame(message = "No budgets set"))
  }
  
  # Get actual spending
  spending <- get_spending_by_category(current_year, current_month, db_path)
  
  # Merge
  budget_status <- budgets %>%
    left_join(spending, by = "category") %>%
    mutate(
      spent = ifelse(is.na(total), 0, total),
      remaining = monthly_limit - spent,
      percent_used = (spent / monthly_limit) * 100,
      status = case_when(
        percent_used >= 100 ~ "over_budget",
        percent_used >= 80 ~ "warning",
        TRUE ~ "ok"
      )
    ) %>%
    select(category, monthly_limit, spent, remaining, percent_used, status)
  
  dbDisconnect(con)
  
  return(budget_status)
}

# ==============================================================================
# YENİ FUNKSIYALAR - GENİŞLƏNDİRMƏ
# ==============================================================================

# 1. Büdcə təyin et
set_budget <- function(category, monthly_limit, currency = "AZN") {
  tryCatch({
    db <- get_db_connection()
    
    # Mövcud büdcə varmı yoxla
    existing <- dbGetQuery(db,
                           "SELECT * FROM budgets WHERE category = ?",
                           params = list(category))
    
    if (nrow(existing) > 0) {
      # Yenilə
      dbExecute(db,
                "UPDATE budgets SET monthly_limit = ?, currency = ? WHERE category = ?",
                params = list(monthly_limit, currency, category))
    } else {
      # Yeni əlavə et
      dbExecute(db,
                "INSERT INTO budgets (category, monthly_limit, currency) VALUES (?, ?, ?)",
                params = list(category, monthly_limit, currency))
    }
    
    dbDisconnect(db)
    
    return(list(success = TRUE))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message))
  })
}

# 2. Təkrarlanan ödəniş əlavə et
add_recurring_payment <- function(title, amount, category, day_of_month, type = "expense") {
  tryCatch({
    db <- get_db_connection()
    
    dbExecute(db,
              "INSERT INTO recurring_payments (title, amount, category, day_of_month, type, active)
               VALUES (?, ?, ?, ?, ?, 1)",
              params = list(title, amount, category, day_of_month, type))
    
    dbDisconnect(db)
    
    return(list(success = TRUE))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message))
  })
}

# 3. Maliyyə hesabatı yarat (CSV/Excel)
get_financial_report <- function(year, month, format = "csv") {
  tryCatch({
    library(openxlsx)
    
    db <- get_db_connection()
    
    # Əməliyyatlar
    transactions <- dbGetQuery(db,
                               "SELECT * FROM transactions 
                                WHERE strftime('%Y', date) = ? AND strftime('%m', date) = ?
                                ORDER BY date DESC",
                               params = list(as.character(year), sprintf("%02d", month)))
    
    # Xülasə
    summary <- get_monthly_summary(year, month)
    
    # Kateqoriya üzrə
    by_category <- get_spending_by_category(year, month)
    
    dbDisconnect(db)
    
    # Fayl adı
    filename <- paste0("finance_report_", year, "_", sprintf("%02d", month))
    
    if (format == "csv") {
      filepath <- paste0("data/reports/", filename, ".csv")
      write.csv(transactions, filepath, row.names = FALSE)
    } else if (format == "excel") {
      filepath <- paste0("data/reports/", filename, ".xlsx")
      
      wb <- createWorkbook()
      
      # Sheet 1: Transactions
      addWorksheet(wb, "Əməliyyatlar")
      writeData(wb, "Əməliyyatlar", transactions)
      
      # Sheet 2: Summary
      addWorksheet(wb, "Xülasə")
      summary_df <- data.frame(
        Göstərici = c("Gəlir", "Xərc", "Balans"),
        Məbləğ = c(summary$total_income, summary$total_expense, 
                   summary$total_income - summary$total_expense)
      )
      writeData(wb, "Xülasə", summary_df)
      
      # Sheet 3: By Category
      addWorksheet(wb, "Kateqoriyalar")
      writeData(wb, "Kateqoriyalar", by_category)
      
      saveWorkbook(wb, filepath, overwrite = TRUE)
    }
    
    return(list(success = TRUE, filepath = filepath))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message))
  })
}

# 4. Yığım hədəfi
track_savings_goal <- function(goal_name, target_amount, current_amount = 0, deadline = NULL) {
  tryCatch({
    db <- get_db_connection()
    
    dbExecute(db,
              "INSERT INTO savings_goals (goal_name, target_amount, current_amount, deadline, status)
               VALUES (?, ?, ?, ?, 'active')",
              params = list(goal_name, target_amount, current_amount, as.character(deadline)))
    
    dbDisconnect(db)
    
    return(list(success = TRUE))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message))
  })
}

# 5. Valyuta çevirməsi (mock - real API əlavə edilə bilər)
multi_currency_convert <- function(amount, from_currency, to_currency) {
  # Mock exchange rates
  rates <- list(
    AZN_USD = 0.59,
    USD_AZN = 1.70,
    AZN_EUR = 0.54,
    EUR_AZN = 1.85,
    USD_EUR = 0.92,
    EUR_USD = 1.09
  )
  
  if (from_currency == to_currency) {
    return(amount)
  }
  
  rate_key <- paste0(from_currency, "_", to_currency)
  
  if (rate_key %in% names(rates)) {
    return(amount * rates[[rate_key]])
  } else {
    return(NA)
  }
}

# 6. Xərc tendensiyaları
get_expense_trends <- function(months = 6) {
  tryCatch({
    library(lubridate)
    
    db <- get_db_connection()
    
    # Son N ay
    end_date <- Sys.Date()
    start_date <- end_date - months(months)
    
    trends <- dbGetQuery(db,
                         "SELECT 
                            strftime('%Y-%m', date) as month,
                            category,
                            SUM(amount) as total
                          FROM transactions
                          WHERE type = 'expense' AND date >= ?
                          GROUP BY month, category
                          ORDER BY month, category",
                         params = list(as.character(start_date)))
    
    dbDisconnect(db)
    
    return(trends)
  }, error = function(e) {
    return(data.frame())
  })
}

# 7. Aylıq xərc proqnozu (sadə)
predict_monthly_expense <- function() {
  tryCatch({
    library(lubridate)
    
    # Son 3 ayın ortalaması
    db <- get_db_connection()
    
    last_3_months <- dbGetQuery(db,
                                "SELECT 
                                   strftime('%Y-%m', date) as month,
                                   SUM(amount) as total
                                 FROM transactions
                                 WHERE type = 'expense' 
                                   AND date >= date('now', '-3 months')
                                 GROUP BY month
                                 ORDER BY month DESC
                                 LIMIT 3")
    
    dbDisconnect(db)
    
    if (nrow(last_3_months) > 0) {
      avg_expense <- mean(last_3_months$total)
      return(list(
        predicted = round(avg_expense, 2),
        based_on = "Son 3 ayın ortalaması"
      ))
    } else {
      return(list(predicted = 0, based_on = "Məlumat yoxdur"))
    }
  }, error = function(e) {
    return(list(predicted = 0, error = e$message))
  })
}

# 8. AI avtomatik kateqoriyalaşdırma
categorize_auto <- function(description) {
  # Sadə keyword matching (AI API əlavə edilə bilər)
  description_lower <- tolower(description)
  
  if (grepl("market|yemək|restoran|cafe", description_lower)) {
    return("Food")
  } else if (grepl("maşın|benzin|taksi|metro", description_lower)) {
    return("Transport")
  } else if (grepl("işıq|su|qaz|internet|telefon", description_lower)) {
    return("Bills")
  } else if (grepl("maaş|əmək haqqı", description_lower)) {
    return("Salary")
  } else {
    return("Other")
  }
}

# 9. Vergi xülasəsi
get_tax_summary <- function(year) {
  tryCatch({
    db <- get_db_connection()
    
    # İllik gəlir
    income <- dbGetQuery(db,
                         "SELECT SUM(amount) as total_income
                          FROM transactions
                          WHERE type = 'income' AND strftime('%Y', date) = ?",
                         params = list(as.character(year)))
    
    # İllik xərc
    expense <- dbGetQuery(db,
                          "SELECT SUM(amount) as total_expense
                           FROM transactions
                           WHERE type = 'expense' AND strftime('%Y', date) = ?",
                          params = list(as.character(year)))
    
    dbDisconnect(db)
    
    total_income <- ifelse(is.na(income$total_income), 0, income$total_income)
    total_expense <- ifelse(is.na(expense$total_expense), 0, expense$total_expense)
    net_income <- total_income - total_expense
    
    # Sadə vergi hesablaması (mock)
    tax_rate <- 0.20  # 20%
    estimated_tax <- net_income * tax_rate
    
    return(list(
      year = year,
      total_income = total_income,
      total_expense = total_expense,
      net_income = net_income,
      estimated_tax = estimated_tax
    ))
  }, error = function(e) {
    return(list(error = e$message))
  })
}

# 10. Balans yoxlama (mock - bank API əlavə edilə bilər)
bank_balance_check <- function(account_name = "Əsas Hesab") {
  # Mock data
  list(
    account = account_name,
    balance = 5420.50,
    currency = "AZN",
    last_updated = Sys.time(),
    status = "Mock data - Real bank API gələcəkdə"
  )
}

