# ==============================================================================
# MEETING ASSISTANT AGENT - Smart Meeting Management
# ==============================================================================

#' Generate Meeting Agenda
#' @param meeting_title Meeting title
#' @param participants List of participants
#' @param topics List of topics
#' @param duration Duration in minutes
generate_meeting_agenda <- function(meeting_title, 
                                   participants = NULL,
                                   topics = NULL,
                                   duration = 60) {
  
  cat("📋 Generating meeting agenda...\n\n")
  
  prompt <- sprintf('
İclas məlumatları:
📌 Mövzu: %s
👥 İştirakçılar: %s
⏰ Müddət: %d dəqiqə
🎯 Əsas mövzular: %s

Professional iclas gündəmi hazırla. Format:

# 📋 İCLAS GÜNDƏMİ

## 📊 Əsas Məlumat
- **Tarix:** [təklif et]
- **Vaxt:** [optimal vaxt]
- **Müddət:** %d dəqiqə
- **İştirakçılar:** %s

## 🎯 Məqsəd
[Iclas məqsədi]

## 📝 Gündəm

### 1. Açılış (5 dəq)
- Salamlaşma
- Gündəmin təqdimatı

### 2. Əsas Mövzular (%d dəq)
%s

### 3. Müzakirə və Qərarlar (10 dəq)
- Açıq məsələlər
- Qərar qəbulu

### 4. Növbəti Addımlar (5 dəq)
- Action items
- Deadlines
- Məsuliyyətlər

## 📌 Hazırlıq Materialları
[Lazımi sənədlər]

## ✅ Gözlənilən Nəticələr
[Iclas sonunda əldə ediləcək nəticələr]

Azərbaycan dilində yaz.
',
    meeting_title,
    paste(participants, collapse = ", "),
    duration,
    paste(topics, collapse = ", "),
    duration,
    paste(participants, collapse = ", "),
    duration - 20,
    paste(sprintf("- %s (10 dəq)", topics), collapse = "\n")
  )
  
  agenda <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən professional meeting planning ekspertisin.",
    temperature = 0.7,
    max_tokens = 2000
  )
  
  # Save agenda
  agenda_file <- file.path("data/meetings", 
                          paste0("agenda_", 
                                gsub("[^a-zA-Z0-9]", "_", meeting_title), 
                                "_", 
                                format(Sys.time(), "%Y%m%d"),
                                ".md"))
  dir.create("data/meetings", showWarnings = FALSE, recursive = TRUE)
  writeLines(agenda, agenda_file)
  
  cat("✅ Meeting agenda created!\n")
  cat("📄 File:", agenda_file, "\n")
  
  return(list(
    agenda = agenda,
    file = agenda_file
  ))
}

#' Generate Meeting Minutes
#' @param meeting_title Meeting title
#' @param notes Meeting notes
generate_meeting_minutes <- function(meeting_title, notes) {
  
  cat("📝 Generating meeting minutes...\n")
  
  prompt <- sprintf('
İclas: %s

Qeydlər:
%s

Bu qeydlərdən professional iclas protokolu hazırla:

# 📋 İCLAS PROTOKOLU

## 📊 Məlumat
- **Tarix:** %s
- **İştirakçılar:** [qeydlərdən çıxart]

## 💬 Müzakirə Edilən Məsələlər
[qeydlərdən strukturlaşdır]

## ✅ Qəbul Edilən Qərarlar
[qərarları siyahıla]

## 📌 Action Items
| Tapşırıq | Məsul | Deadline |
|----------|-------|----------|
| ...      | ...   | ...      |

## 🔜 Növbəti Addımlar
[növbəti addımlar]

Azərbaycan dilində yaz.
',
    meeting_title,
    notes,
    format(Sys.Date(), "%d.%m.%Y")
  )
  
  minutes <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən meeting minutes yazma ekspertisin.",
    temperature = 0.6,
    max_tokens = 2000
  )
  
  # Save minutes
  minutes_file <- file.path("data/meetings",
                           paste0("minutes_",
                                 gsub("[^a-zA-Z0-9]", "_", meeting_title),
                                 "_",
                                 format(Sys.time(), "%Y%m%d"),
                                 ".md"))
  writeLines(minutes, minutes_file)
  
  cat("✅ Meeting minutes created!\n")
  cat("📄 File:", minutes_file, "\n")
  
  return(list(
    minutes = minutes,
    file = minutes_file
  ))
}

#' Suggest Meeting Time
#' @param participants List of participants
#' @param duration Duration in minutes
suggest_meeting_time <- function(participants, duration = 60, date = NULL) {
  
  cat("🕐 Suggesting optimal meeting time...\n")
  
  if (is.null(date)) {
    date <- Sys.Date() + 1
  }
  
  prompt <- sprintf('
İştirakçılar: %s
Müddət: %d dəqiqə
Tarix: %s

İş saatları (09:00-18:00) ərzində optimal iclas vaxtı təklif et.
Nəzərə al:
- Səhər 09:00-10:00 planlaşdırma vaxtıdır
- 12:00-13:00 nahar vaxtıdır
- 16:00-dan sonra yorğunluq var

3 optimal variant təklif et. Format:
1. HH:MM - Səbəb
2. HH:MM - Səbəb
3. HH:MM - Səbəb
',
    paste(participants, collapse = ", "),
    duration,
    format(date, "%d.%m.%Y")
  )
  
  suggestions <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5.1",
    system_prompt = "Sən meeting scheduling ekspertisin.",
    temperature = 0.7,
    max_tokens = 500
  )
  
  cat("✅ Time suggestions:\n\n")
  cat(suggestions, "\n")
  
  return(suggestions)
}

cat("✅ Meeting Assistant Agent loaded!\n")
