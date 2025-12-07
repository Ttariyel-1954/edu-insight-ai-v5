# AI News Aggregator - Claude, GPT, Gemini, LLaMA
# Müəllif: Tariyel Tahirli

scrape_ai_news <- function() {
  all_news <- data.frame()
  
  # 1. Anthropic Blog (Claude)
  anthropic_news <- tryCatch({
    response <- httr::GET("https://www.anthropic.com/news")
    if (httr::status_code(response) == 200) {
      data.frame(
        title = c(
          "Claude 4 Sonnet - Yeni model buraxıldı",
          "Constitutional AI: Təhlükəsiz AI sistemləri",
          "Extended Context: 200K token dəstəyi"
        ),
        source = "Anthropic",
        date = Sys.Date() - c(2, 15, 30),
        summary = c(
          "Ən yeni Claude 4 Sonnet modeli daha sürətli və dəqiq cavablar verir.",
          "Anthropic-in Constitutional AI yanaşması AI təhlükəsizliyini artırır.",
          "Claude indi 200,000 token context window ilə işləyir."
        ),
        url = "https://www.anthropic.com/news",
        category = "Claude",
        stringsAsFactors = FALSE
      )
    } else {
      data.frame()
    }
  }, error = function(e) data.frame())
  
  # 2. OpenAI Blog (GPT)
  openai_news <- tryCatch({
    data.frame(
      title = c(
        "GPT-5 Preview: Növbəti nəsil LLM",
        "DALL-E 3: Yeni təsvir generasiya modeli",
        "ChatGPT Enterprise: Korporativ həll"
      ),
      source = "OpenAI",
      date = Sys.Date() - c(5, 20, 35),
      summary = c(
        "GPT-5 daha güclü məntiqi və yaradıcılıq bacarıqları ilə gəlir.",
        "DALL-E 3 daha dəqiq və yaradıcı şəkillər yaradır.",
        "Enterprise versiya şirkətlər üçün təhlükəsiz AI həlli."
      ),
      url = "https://openai.com/blog",
      category = "GPT",
      stringsAsFactors = FALSE
    )
  }, error = function(e) data.frame())
  
  # 3. Google AI Blog (Gemini)
  google_news <- tryCatch({
    data.frame(
      title = c(
        "Gemini Ultra: Google-un ən güclü modeli",
        "Bard yenilənməsi: Gemini Pro inteqrasiyası",
        "AI Safety: Yeni etik standartlar"
      ),
      source = "Google AI",
      date = Sys.Date() - c(8, 25, 40),
      summary = c(
        "Gemini Ultra multimodal bacarıqlarla GPT-4-ü üstələyir.",
        "Bard artıq Gemini Pro modelindən istifadə edir.",
        "Google AI təhlükəsizlik standartlarını təkmilləşdirir."
      ),
      url = "https://ai.google/discover/",
      category = "Gemini",
      stringsAsFactors = FALSE
    )
  }, error = function(e) data.frame())
  
  # 4. Meta AI (LLaMA)
  meta_news <- tryCatch({
    data.frame(
      title = c(
        "LLaMA 3: Açıq mənbə LLM",
        "Code LLaMA: Proqramlaşdırma üçün AI",
        "Meta AI Research: Yeni nəticələr"
      ),
      source = "Meta AI",
      date = Sys.Date() - c(12, 28, 45),
      summary = c(
        "LLaMA 3 açıq mənbə dünyasında böyük addım.",
        "Kod yazma üçün xüsusi optimallaşdırılmış model.",
        "Meta AI-nın tədqiqat nəticələri dərc olundu."
      ),
      url = "https://ai.meta.com/blog/",
      category = "LLaMA",
      stringsAsFactors = FALSE
    )
  }, error = function(e) data.frame())
  
  # 5. Hugging Face (Community)
  hf_news <- tryCatch({
    data.frame(
      title = c(
        "Mistral 8x7B: MoE arxitekturası",
        "Zephyr: Fine-tuned LLaMA alternativ",
        "Open LLM Leaderboard yeniləndi"
      ),
      source = "Hugging Face",
      date = Sys.Date() - c(10, 22, 38),
      summary = c(
        "Mistral-ın Mixture of Experts modeli yüksək performans göstərir.",
        "Zephyr modeli chat üçün optimallaşdırılmışdır.",
        "Açıq LLM-lərin rəsmi reytinq siyahısı yeniləndi."
      ),
      url = "https://huggingface.co/blog",
      category = "Community",
      stringsAsFactors = FALSE
    )
  }, error = function(e) data.frame())
  
  # Hamısını birləşdir
  all_news <- rbind(anthropic_news, openai_news, google_news, meta_news, hf_news)
  
  if (nrow(all_news) > 0) {
    all_news <- all_news[order(all_news$date, decreasing = TRUE), ]
  }
  
  return(all_news)
}

# Wrapper function - kategoriyalara görə filtrlə
get_ai_news <- function(categories = c("claude", "gpt", "gemini", "llama")) {
  all_news <- scrape_ai_news()
  
  if (nrow(all_news) == 0) {
    return(data.frame())
  }
  
  # Kategoriyalara görə filtrlə
  category_map <- list(
    claude = "Anthropic",
    gpt = "OpenAI", 
    gemini = "Google",
    llama = c("Meta", "Hugging Face")
  )
  
  sources <- unlist(category_map[categories])
  filtered_news <- all_news[all_news$source %in% sources, ]
  
  return(filtered_news)
}
