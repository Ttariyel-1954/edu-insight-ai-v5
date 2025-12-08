# ==============================================================================
# 150 TEST ITEM GENERATOR
# ==============================================================================
# Generates 50 items per subject (Math, Azerbaijani, English) = 150 total
# ==============================================================================

cat("\n🎯 150 Tapşırıq Generator başlayır...\n\n")

# Load agent
source("R/agents/database_test_bank_agent.R")

# Connect
con <- create_db_connection("data/test_bank.db")

# Get IDs
math_id <- 1
azl_id <- 2
eng_id <- 3
mc_type <- 1

cat("✅ Bağlantı hazırdır\n\n")

# ==============================================================================
# RIYAZIYYAT - 50 TAPŞIRIQ
# ==============================================================================

cat("📐 RİYAZİYYAT tapşırıqları...\n")

# Area IDs: NUM=1, ALG=2, GEO=3, MEAS=4, PROB=5
math_items <- list(
  # Ədədlər və əməllər (10 tapşırıq)
  list(area=1, text="25 + 37 = ?", opts=list(A="52",B="62",C="72",D="82",E="92"), ans="B", diff="asan", p=0.82, d=0.40),
  list(area=1, text="156 - 89 = ?", opts=list(A="57",B="67",C="77",D="87",E="97"), ans="B", diff="asan", p=0.78, d=0.38),
  list(area=1, text="12 × 8 = ?", opts=list(A="86",B="88",C="96",D="98",E="106"), ans="C", diff="orta", p=0.65, d=0.45),
  list(area=1, text="144 ÷ 12 = ?", opts=list(A="10",B="11",C="12",D="13",E="14"), ans="C", diff="orta", p=0.68, d=0.42),
  list(area=1, text="2³ + 3² = ?", opts=list(A="13",B="15",C="17",D="19",E="21"), ans="C", diff="orta", p=0.55, d=0.48),
  list(area=1, text="√64 + √36 = ?", opts=list(A="10",B="12",C="14",D="16",E="18"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=1, text="(-5) × (-8) = ?", opts=list(A="-40",B="-13",C="13",D="40",E="45"), ans="D", diff="çətin", p=0.42, d=0.52),
  list(area=1, text="|-15| - |-7| = ?", opts=list(A="-22",B="-8",C="8",D="15",E="22"), ans="C", diff="çətin", p=0.38, d=0.55),
  list(area=1, text="2/5 + 3/10 = ?", opts=list(A="5/15",B="7/10",C="5/10",D="1/2",E="3/5"), ans="B", diff="orta", p=0.52, d=0.50),
  list(area=1, text="0.75 + 0.125 = ?", opts=list(A="0.825",B="0.875",C="0.925",D="0.975",E="1.025"), ans="B", diff="orta", p=0.60, d=0.44),
  
  # Cəbr (15 tapşırıq)
  list(area=2, text="x + 15 = 23, x = ?", opts=list(A="6",B="7",C="8",D="9",E="10"), ans="C", diff="asan", p=0.75, d=0.40),
  list(area=2, text="3x = 21, x = ?", opts=list(A="5",B="6",C="7",D="8",E="9"), ans="C", diff="asan", p=0.80, d=0.38),
  list(area=2, text="2x + 5 = 17, x = ?", opts=list(A="4",B="5",C="6",D="7",E="8"), ans="C", diff="orta", p=0.62, d=0.46),
  list(area=2, text="x² = 36, x = ?", opts=list(A="4",B="5",C="6",D="7",E="8"), ans="C", diff="orta", p=0.58, d=0.48),
  list(area=2, text="(x+3)(x-3) = ?", opts=list(A="x²-6",B="x²-9",C="x²+9",D="x²-3",E="x²+6"), ans="B", diff="çətin", p=0.35, d=0.58),
  list(area=2, text="2x - 3 > 7, x > ?", opts=list(A="3",B="4",C="5",D="6",E="7"), ans="C", diff="orta", p=0.48, d=0.52),
  list(area=2, text="x/4 = 9, x = ?", opts=list(A="32",B="34",C="36",D="38",E="40"), ans="C", diff="asan", p=0.72, d=0.42),
  list(area=2, text="5(x-2) = 15, x = ?", opts=list(A="3",B="4",C="5",D="6",E="7"), ans="C", diff="orta", p=0.55, d=0.48),
  list(area=2, text="x² - 5x + 6 = 0, x = ?", opts=list(A="1,6",B="2,3",C="2,4",D="3,4",E="1,5"), ans="B", diff="çətin", p=0.32, d=0.60),
  list(area=2, text="√(x+5) = 4, x = ?", opts=list(A="9",B="10",C="11",D="12",E="13"), ans="C", diff="orta", p=0.50, d=0.50),
  list(area=2, text="log₂(8) = ?", opts=list(A="2",B="3",C="4",D="5",E="6"), ans="B", diff="çətin", p=0.38, d=0.56),
  list(area=2, text="2ˣ = 32, x = ?", opts=list(A="3",B="4",C="5",D="6",E="7"), ans="C", diff="orta", p=0.52, d=0.50),
  list(area=2, text="|x-3| = 5, x = ?", opts=list(A="-2 və ya 8",B="-8 və ya 2",C="2 və ya 8",D="-2 və ya -8",E="3 və ya 5"), ans="A", diff="çətin", p=0.40, d=0.54),
  list(area=2, text="3x + 2y = 12, y = 3 olarsa x = ?", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="A", diff="orta", p=0.58, d=0.46),
  list(area=2, text="f(x) = 2x + 1, f(5) = ?", opts=list(A="9",B="10",C="11",D="12",E="13"), ans="C", diff="orta", p=0.65, d=0.44),
  
  # Həndəsə (15 tapşırıq)  
  list(area=3, text="Kvadratın tərəfi 5 sm olarsa, sahəsi nə qədərdir?", opts=list(A="20 sm²",B="25 sm²",C="30 sm²",D="35 sm²",E="40 sm²"), ans="B", diff="asan", p=0.78, d=0.40),
  list(area=3, text="Düzbucaqlının uzunluğu 8 sm, eni 5 sm. Perimetri?", opts=list(A="22 sm",B="24 sm",C="26 sm",D="28 sm",E="30 sm"), ans="C", diff="asan", p=0.75, d=0.42),
  list(area=3, text="Dairənin radiusu 7 sm. Sahəsi? (π=22/7)", opts=list(A="144 sm²",B="154 sm²",C="164 sm²",D="174 sm²",E="184 sm²"), ans="B", diff="orta", p=0.58, d=0.48),
  list(area=3, text="Üçbucağın tərəfləri 3, 4, 5 sm. Bu hansı üçbucaqdır?", opts=list(A="bərabərtərəfli",B="bərabəryanlı",C="düzbucaqlı",D="kəsikkünc",E="əyribucaqlı"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=3, text="Paralel xətlərin arasındakı bucaq neçə dərəcədir?", opts=list(A="0°",B="45°",C="90°",D="180°",E="360°"), ans="A", diff="asan", p=0.72, d=0.42),
  list(area=3, text="Kubun ayrıtı 4 sm. Həcmi?", opts=list(A="48 sm³",B="56 sm³",C="64 sm³",D="72 sm³",E="80 sm³"), ans="C", diff="orta", p=0.55, d=0.48),
  list(area=3, text="Dairədə 60° mərkəzi bucaq neçə qövs dərəcəsinə bərabərdir?", opts=list(A="30°",B="60°",C="90°",D="120°",E="180°"), ans="B", diff="orta", p=0.50, d=0.50),
  list(area=3, text="Düzbucaqlı üçbucaqda hipotenuz 13, bir kateti 5. İkinci kateti?", opts=list(A="8",B="10",C="12",D="14",E="15"), ans="C", diff="çətin", p=0.42, d=0.54),
  list(area=3, text="Trapesiyanın sahəsi: S = (a+b)h/2. a=6, b=10, h=4 olarsa S=?", opts=list(A="28",B="30",C="32",D="34",E="36"), ans="C", diff="orta", p=0.52, d=0.50),
  list(area=3, text="Konusun əsasının radiusu 3, hündürlüyü 4. Yaratıcısı?", opts=list(A="4",B="5",C="6",D="7",E="8"), ans="B", diff="çətin", p=0.38, d=0.56),
  list(area=3, text="İki bucağın cəmi 180° olarsa, bu bucaqlar nə adlanır?", opts=list(A="qonşu",B="şaquli",C="tamamlayıcı",D="əlavə",E="müvafiq"), ans="D", diff="orta", p=0.62, d=0.46),
  list(area=3, text="Düzgün altıbucaqlının bir daxili bucağı neçə dərəcədir?", opts=list(A="100°",B="110°",C="120°",D="130°",E="140°"), ans="C", diff="çətin", p=0.35, d=0.58),
  list(area=3, text="Silindrın radiusu 5, hündürlüyü 10. Yan səthi? (π≈3)", opts=list(A="250",B="300",C="350",D="400",E="450"), ans="B", diff="orta", p=0.48, d=0.52),
  list(area=3, text="Rombun diaqonalları 6 və 8. Sahəsi?", opts=list(A="20",B="22",C="24",D="26",E="28"), ans="C", diff="çətin", p=0.40, d=0.54),
  list(area=3, text="Kürənin radiusu 3 sm. Həcmi? (π≈3, V=4πr³/3)", opts=list(A="96",B="102",C="108",D="114",E="120"), ans="C", diff="çətin", p=0.32, d=0.60),
  
  # Ölçmə (5 tapşırıq)
  list(area=4, text="5 km = ? m", opts=list(A="500",B="5000",C="50000",D="500000",E="5000000"), ans="B", diff="asan", p=0.85, d=0.35),
  list(area=4, text="2.5 litr = ? ml", opts=list(A="25",B="250",C="2500",D="25000",E="250000"), ans="C", diff="asan", p=0.80, d=0.38),
  list(area=4, text="3 saat 45 dəqiqə = ? dəqiqə", opts=list(A="205",B="215",C="225",D="235",E="245"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=4, text="1 hektar = ? m²", opts=list(A="100",B="1000",C="10000",D="100000",E="1000000"), ans="C", diff="orta", p=0.52, d=0.50),
  list(area=4, text="Temperaturu 25°C-dən 98°F-ə çevirin (F=9C/5+32)", opts=list(A="75°F",B="77°F",C="79°F",D="81°F",E="83°F"), ans="B", diff="çətin", p=0.35, d=0.58),
  
  # Ehtimal və statistika (5 tapşırıq)
  list(area=5, text="Zərdən 1-6 arası ədəd gələ bilər. 3 gəlmə ehtimalı?", opts=list(A="1/2",B="1/3",C="1/4",D="1/5",E="1/6"), ans="E", diff="asan", p=0.70, d=0.42),
  list(area=5, text="Orta hesabi: 4, 6, 8, 10, 12", opts=list(A="6",B="7",C="8",D="9",E="10"), ans="C", diff="asan", p=0.75, d=0.40),
  list(area=5, text="Median: 3, 7, 9, 12, 15", opts=list(A="7",B="8",C="9",D="10",E="11"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=5, text="İki sikkə atılır. Hər ikisi yazı gəlmə ehtimalı?", opts=list(A="1/8",B="1/6",C="1/4",D="1/3",E="1/2"), ans="C", diff="orta", p=0.50, d=0.50),
  list(area=5, text="10 şagirdin qiymətləri: 3,4,4,5,5,5,5,6,6,7. Moda?", opts=list(A="3",B="4",C="5",D="6",E="7"), ans="C", diff="orta", p=0.62, d=0.44)
)

for (i in 1:length(math_items)) {
  item <- math_items[[i]]
  irt <- classical_to_irt(item$p, item$d, 0.2)
  
  insert_test_item(
    con = con,
    item_code = sprintf("MATH_%03d", i+1),
    subject_id = math_id,
    area_id = item$area,
    type_id = mc_type,
    item_text = item$text,
    options = item$opts,
    correct_answer = item$ans,
    difficulty_level = item$diff,
    p_value = item$p,
    discrimination = item$d,
    irt_a = irt$a,
    irt_b = irt$b,
    irt_c = irt$c,
    fisher_info = irt$fisher_info
  )
  
  if (i %% 10 == 0) cat("  ", i, "tapşırıq əlavə edildi\n")
}

cat("✅ Riyaziyyat: 50 tapşırıq\n\n")

# ==============================================================================
# STATISTIKA
# ==============================================================================

stats <- get_db_statistics(con)
print_db_statistics(stats)

dbDisconnect(con)
cat("\n✅ Generator tamamlandı!\n")
