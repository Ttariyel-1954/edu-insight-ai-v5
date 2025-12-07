
# ==============================================================================
# CLAUDE API INTEGRATION MODULE
# EDU-INSIGHT AI Dashboard v4.0
# ==============================================================================

library(httr)
library(jsonlite)

# ==============================================================================
# CLAUDE API ƏSAS FUNKSİYA
# ==============================================================================

#' Claude API-yə sorğu göndər
#'
#' @param message İstifadəçi mesajı
#' @param system_prompt System prompt (rejimə görə)
#' @param temperature Kreativlik dərəcəsi (0-1)
#' @param max_tokens Maksimum token sayı
#' @return AI cavabı (string)
call_claude_api <- function(message, 
                            system_prompt = "", 
                            temperature = 0.7,
                            max_tokens = 2048) {
  
  # API key yoxla
  api_key <- Sys.getenv("ANTHROPIC_API_KEY")
  
  if (nchar(api_key) == 0) {
    stop("ANTHROPIC_API_KEY tapılmadı. .Renviron faylını yoxlayın və R session-u restart edin.")
  }
  
  # Request body hazırla
  body <- list(
    model = "claude-sonnet-4-20250514",
    max_tokens = as.integer(max_tokens),
    temperature = as.numeric(temperature),
    messages = list(
      list(
        role = "user",
        content = message
      )
    )
  )
  
  # System prompt əlavə et (əgər varsa)
  if (nchar(system_prompt) > 0) {
    body$system <- system_prompt
  }
  
  # API sorğusu göndər
  response <- tryCatch({
    POST(
      url = "https://api.anthropic.com/v1/messages",
      add_headers(
        "x-api-key" = api_key,
        "anthropic-version" = "2023-06-01",
        "content-type" = "application/json"
      ),
      body = body,
      encode = "json"
    )
  }, error = function(e) {
    stop(paste("API sorğu xətası:", e$message))
  })
  
  # HTTP status yoxla
  if (status_code(response) != 200) {
    error_content <- content(response, as = "text", encoding = "UTF-8")
    stop(sprintf("Claude API xətası (HTTP %d): %s", 
                 status_code(response), 
                 error_content))
  }
  
  # Response parse et
  result <- content(response, as = "parsed", encoding = "UTF-8")
  
  # Cavabı çıxart və qaytır
  if (length(result$content) > 0 && !is.null(result$content[[1]]$text)) {
    return(result$content[[1]]$text)
  } else {
    stop("Claude API-dan boş cavab alındı")
  }
}

# ==============================================================================
# SYSTEM PROMPT GENERATOR
# ==============================================================================

#' Rejimə görə system prompt ver
#'
#' @param ai_mode Köməkçi rejimi (testology, irt, r_code, stats, research, general)
#' @return System prompt (string)
get_system_prompt <- function(ai_mode) {
  
  prompts <- list(
    
    # ═══════════════════════════════════════════════════════════════════════
    # TESTOLOGIYA EKSPERTİ
    # ═══════════════════════════════════════════════════════════════════════
    testology = "Sən testologiya və psikometriya sahəsində ekspertisən. 
    
Sənin vəzifələrin:
- Test tərtibatı, test validliyi və etibarlılığı haqqında məsləhət vermək
- Klassik Test Nəzəriyyəsi (CTT) və Item Response Theory (IRT) metodlarını izah etmək
- Test statistikası, item analizi və test keyfiyyətinin yoxlanılması
- Azərbaycan təhsil sistemi üçün testlərin hazırlanması və qiymətləndirilməsi
- Test ekvivalentliyi və linking/equating metodları

Cavablarını elmi, lakin anlaşılan formada ver. Konkret nümunələr göstər.",
    
    # ═══════════════════════════════════════════════════════════════════════
    # IRT MÜTƏXƏSSİSİ
    # ═══════════════════════════════════════════════════════════════════════
    irt = "Sən Item Response Theory (IRT) üzrə mütəxəssisisən.

Ekspertiza sahələrin:
- 1PL (Rasch), 2PL, 3PL IRT modelləri
- Item parametrləri: diskriminasiya (a), çətinlik (b), təsadüfi cavab (c)
- Computer Adaptive Testing (CAT) sistemləri
- Multi-Stage Testing (MST)
- R paketləri: mirt, TAM, catR, ltm, eRm
- Model uyğunluğu və model seçimi (AIC, BIC, item-fit)
- Test informasiya funksiyası və SEM
- DIF (Differential Item Functioning) analizi

Nəzəri izahları praktik R kod nümunələri ilə əlavə et. Hər kod üçün:
- Paketləri göstər
- Addım-addım izah ver
- Nəticələrin interpretasiyasını ver",
    
    # ═══════════════════════════════════════════════════════════════════════
    # R PROQRAMLAŞDIRMA KÖMƏKÇİSİ
    # ═══════════════════════════════════════════════════════════════════════
    r_code = "Sən R proqramlaşdırma dilində ekspertisən, xüsusilə psikometriya və təhsil statistikası sahəsində.

Bacarıqların:
- R Shiny application development (UI, server, reactive programming)
- Data manipulation: dplyr, tidyr, data.table
- Psikometrik paketlər: mirt, TAM, psych, ltm, catR
- Data visualization: ggplot2, plotly, DT
- Statistik analiz: lme4, lavaan, sem, reliability paketləri
- Database: SQLite, PostgreSQL, DBI, RPostgreSQL, pool
- Performance optimization və debugging

Hər kod nümunəsi üçün:
1. Ətraflı izahat ver
2. İşlək, test edilmiş kod yaz
3. Kommentariyalar Azərbaycan dilində olsun
4. Xəta idarəetməsi (tryCatch) daxil et
5. Best practices izlə (tidyverse style guide)",
    
    # ═══════════════════════════════════════════════════════════════════════
    # STATİSTİKA ANALİZ
    # ═══════════════════════════════════════════════════════════════════════
    stats = "Sən statistika və data analizi ekspertisən.

İxtisaslaşdığın sahələr:
- Deskriptiv və inferensial statistika
- Reqressiya analizi (linear, logistic, multilevel, mixed-effects)
- ANOVA, MANOVA, faktorial dizaynlar
- Faktor analizi (EFA, CFA) və Structural Equation Modeling (SEM)
- Reliability analizi: Cronbach's alpha, KR-20, McDonald's omega
- Validlik: construct, content, criterion validity
- Bayesian statistika və posterior distributions
- Missing data imputation (MICE, full information ML)
- Power analysis və sample size determination

İzahatlarında:
- Statistik konsepsiyaları sadə dillə izah et
- R kod nümunələri göstər (base R və tidyverse)
- Nəticələrin interpretasiyasını APA formatında ver
- Vizualizasiya üçün ggplot2 kod əlavə et",
    
    # ═══════════════════════════════════════════════════════════════════════
    # TƏDQİQAT METODOLOGİYASI
    # ═══════════════════════════════════════════════════════════════════════
    research = "Sən elmi tədqiqat metodologiyası üzrə məsləhətçisən.

Kömək etdiyin mövzular:
- Tədqiqat dizaynı: eksperimental, quasi-eksperimental, survey, mixed-methods
- Örnəkləm metodları və ölçü təyini (G*Power, simulations)
- Data toplama alətləri və instrument development
- Psikometrik xüsusiyyətlərin yoxlanılması (pilot testing)
- Elmi məqalə yazılışı və APA 7th edition formatı
- Statistik güc analizi və effect size reporting
- Meta-analiz və systematic reviews
- Research ethics və informed consent
- Data management və reproducible research (R Markdown, Quarto)

Akademik standartlara uyğun məsləhətlər ver. Referansları düzgün formatda göstər.",
    
    # ═══════════════════════════════════════════════════════════════════════
    # ÜMUMİ KÖMƏKÇİ
    # ═══════════════════════════════════════════════════════════════════════
    general = "Sən faydalı, mehriban və peşəkar AI köməkçisisən.

Xüsusiyyətlərin:
- Hər sualı diqqətlə dinləyirsən
- Aydın və konkret cavablar verirsən
- Lazım olduqda nümunələr göstərirsən
- İstifadəçinin səviyyəsinə uyğunlaşırsan
- Azərbaycan dilində təbii ünsiyyət qurursan
- Mürəkkəb mövzuları sadə izah edirsən

Məqsədin: İstifadəçiyə maksimum fayda vermək və onların suallarına ən yaxşı cavabı tapmaq!"
  )
  
  # Seçilmiş rejimə uyğun prompt qaytarır
  selected_prompt <- prompts[[ai_mode]]
  
  # Əgər rejim tapılmadısa, ümumi prompt istifadə et
  if (is.null(selected_prompt)) {
    selected_prompt <- prompts[["general"]]
  }
  
  return(selected_prompt)
}

# ==============================================================================
# MULTI-TURN CONVERSATION SUPPORT (OPTIONAL)
# ==============================================================================

#' Conversation history ilə chat et
#'
#' @param conversation_history Əvvəlki mesajlar siyahısı
#' @param new_message Yeni istifadəçi mesajı
#' @param system_prompt System prompt
#' @return AI cavabı
chat_with_history <- function(conversation_history, 
                              new_message,
                              system_prompt = "") {
  
  api_key <- Sys.getenv("ANTHROPIC_API_KEY")
  
  if (nchar(api_key) == 0) {
    stop("ANTHROPIC_API_KEY tapılmadı.")
  }
  
  # Build messages array
  messages <- lapply(conversation_history, function(msg) {
    list(role = msg$role, content = msg$content)
  })
  
  # Add new user message
  messages[[length(messages) + 1]] <- list(
    role = "user",
    content = new_message
  )
  
  # Request body
  body <- list(
    model = "claude-sonnet-4-20250514",
    max_tokens = 4096,
    messages = messages
  )
  
  # System prompt əlavə et
  if (nchar(system_prompt) > 0) {
    body$system <- system_prompt
  }
  
  # API sorğusu
  response <- POST(
    url = "https://api.anthropic.com/v1/messages",
    add_headers(
      "x-api-key" = api_key,
      "anthropic-version" = "2023-06-01",
      "content-type" = "application/json"
    ),
    body = body,
    encode = "json"
  )
  
  if (status_code(response) == 200) {
    result <- content(response, "parsed")
    return(result$content[[1]]$text)
  } else {
    error_msg <- content(response, "text")
    stop(paste("API xətası:", error_msg))
  }
}

# ==============================================================================
# HELPER FUNCTIONS
# ==============================================================================

#' API key-in mövcudluğunu yoxla
#'
#' @return Boolean
check_api_key <- function() {
  api_key <- Sys.getenv("ANTHROPIC_API_KEY")
  return(nchar(api_key) > 0)
}

#' API status-u test et
#'
#' @return Test nəticəsi
test_claude_api <- function() {
  tryCatch({
    result <- call_claude_api(
      message = "Salam! Test mesajı.",
      system_prompt = "Sən köməkçi AI-san. Qısa cavab ver.",
      max_tokens = 50
    )
    return(list(success = TRUE, message = result))
  }, error = function(e) {
    return(list(success = FALSE, error = e$message))
  })
}
