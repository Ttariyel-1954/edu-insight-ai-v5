# ==============================================================================
# RESEARCH ASSISTANT AGENT - Academic & Research Support
# ==============================================================================

#' Generate Research Article
#' @param topic Research topic
#' @param structure Article structure
#' @param length "short", "medium", "long"
generate_research_article <- function(topic, 
                                     structure = c("introduction", "methodology", "results", "discussion", "conclusion"),
                                     length = "medium") {
  
  cat("📚 Generating research article...\n\n")
  
  word_count <- switch(length,
                      "short" = 1500,
                      "medium" = 3000,
                      "long" = 5000)
  
  prompt <- sprintf('
Tədqiqat mövzusu: %s

Təxmini %d söz məqalə yaz.

Struktur:
%s

Tələblər:
1. Akademik dil
2. Elmi mənbələr (hipotetik)
3. Statistik məlumatlar
4. Qrafiklər üçün təkliflər
5. Nəticə və tövsiyələr

Format:

# %s

## XÜLASƏ
[200 söz]

## GİRİŞ
[Mövzunun əhəmiyyəti, background, research questions]

## METODOLOGİYA
[Tədqiqat metodları, sample, data collection]

## NƏTİCƏLƏR
[Findings, statistical analysis, tables]

## MÜZAKİRƏ
[Results interpretation, comparison, implications]

## NƏTİCƏ
[Summary, contributions, future research]

## İSTİNADLAR
[Academic references]

Azərbaycan dilində professional akademik məqalə yaz.
',
    topic,
    word_count,
    paste(structure, collapse = ", "),
    topic
  )
  
  article <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5-pro",  # Use GPT-5 Pro for research
    system_prompt = "Sən akademik research ekspertisin. PhD səviyyəsində məqalə yazırsan.",
    temperature = 0.8,
    max_tokens = 4000
  )
  
  # Save article
  article_file <- file.path("data/research",
                           paste0("research_",
                                 gsub("[^a-zA-Z0-9]", "_", topic),
                                 "_",
                                 format(Sys.time(), "%Y%m%d"),
                                 ".md"))
  dir.create("data/research", showWarnings = FALSE, recursive = TRUE)
  writeLines(article, article_file)
  
  cat("✅ Research article created!\n")
  cat("📄 File:", article_file, "\n")
  cat("📊 Length:", length, "\n")
  
  return(list(
    article = article,
    file = article_file
  ))
}

#' Literature Review
#' @param topic Topic for review
#' @param sources Number of sources to synthesize
generate_literature_review <- function(topic, sources = 10) {
  
  cat("📖 Generating literature review...\n")
  
  prompt <- sprintf('
Mövzu: %s

Bu mövzu üzrə ədəbiyyat icmalı (literature review) yaz.
Təxmini %d mənbə əsasında.

Struktur:

# %s ÜZRƏ ƏDƏBİYYAT İCMALI

## 1. GİRİŞ
[Mövzunun əhəmiyyəti]

## 2. TARİXÇƏ VƏ İNKİŞAF
[Sahənin inkişafı]

## 3. ƏSAS NƏZƏRİYYƏLƏR
[Fundamental theories]

## 4. MÜASİR TƏDQIQATLAR
[Son 5 il ərzində aparılmış tədqiqatlar]

## 5. RESEARCH GAPS
[Mövcud boşluqlar]

## 6. NƏTİCƏ
[Summary və future directions]

## 7. İSTİNADLAR
[%d academic reference, APA format]

Akademik və elmi dildə yaz.
',
    topic,
    sources,
    topic,
    sources
  )
  
  review <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5-pro",
    system_prompt = "Sən literature review ekspertisin.",
    temperature = 0.7,
    max_tokens = 3500
  )
  
  # Save review
  review_file <- file.path("data/research",
                          paste0("literature_review_",
                                gsub("[^a-zA-Z0-9]", "_", topic),
                                "_",
                                format(Sys.time(), "%Y%m%d"),
                                ".md"))
  writeLines(review, review_file)
  
  cat("✅ Literature review created!\n")
  cat("📄 File:", review_file, "\n")
  
  return(list(
    review = review,
    file = review_file
  ))
}

#' Generate Research Proposal
generate_research_proposal <- function(topic, objectives) {
  
  cat("📝 Generating research proposal...\n")
  
  prompt <- sprintf('
Tədqiqat mövzusu: %s
Məqsədlər: %s

Professional research proposal hazırla:

# TƏDQİQAT TƏKLİFİ: %s

## 1. TƏDQİQATIN ADDI
%s

## 2. GİRİŞ VƏ PROBLEM
[Research problem və significance]

## 3. TƏDQİQAT MƏQSƏD VƏ SÜALLARı
%s

## 4. ƏDƏBİYYAT İCMALI
[Theoretical framework]

## 5. METODOLOGİYA
- Research design
- Sample selection
- Data collection methods
- Analysis techniques

## 6. GÖZLƏNİLƏN NƏTİCƏLƏR
[Expected outcomes və contributions]

## 7. VAXTKEÇİDİ
[Timeline with milestones]

## 8. BÜDCƏ
[Resource requirements]

## 9. İSTİNADLAR

Akademik və professional dildə yaz.
',
    topic,
    paste(objectives, collapse = ", "),
    topic,
    topic,
    paste(objectives, collapse = "\n")
  )
  
  proposal <- chat_with_gpt_advanced(
    message = prompt,
    model = "gpt-5-pro",
    system_prompt = "Sən research proposal yazma ekspertisin.",
    temperature = 0.7,
    max_tokens = 3000
  )
  
  # Save proposal
  proposal_file <- file.path("data/research",
                            paste0("proposal_",
                                  gsub("[^a-zA-Z0-9]", "_", topic),
                                  "_",
                                  format(Sys.time(), "%Y%m%d"),
                                  ".md"))
  writeLines(proposal, proposal_file)
  
  cat("✅ Research proposal created!\n")
  cat("📄 File:", proposal_file, "\n")
  
  return(list(
    proposal = proposal,
    file = proposal_file
  ))
}

cat("✅ Research Assistant Agent loaded!\n")
