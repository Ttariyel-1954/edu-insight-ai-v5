# ==============================================================================
# AZƏRBAYCAN VƏ İNGİLİS DİLİ - 100 TAPŞIRIQ GENERATOR
# ==============================================================================

cat("\n📚 Azərbaycan və İngilis dili tapşırıqları...\n\n")

source("R/agents/database_test_bank_agent.R")
con <- create_db_connection("data/test_bank.db")

azl_id <- 2
eng_id <- 3
mc_type <- 1
tf_type <- 2
essay_type <- 4

# ==============================================================================
# AZƏRBAYCAN DİLİ - 50 TAPŞIRIQ
# ==============================================================================

cat("📖 AZƏRBAYCAN DİLİ tapşırıqları...\n")

# Area IDs: READ=6, GRAM=7, WRIT=8

azl_items <- list(
  # OXU VƏ BAŞA DÜŞ (20 tapşırıq)
  list(area=6, text="'Kitab biliklər mənbəyidir' cümləsində xəbər hansıdır?", opts=list(A="kitab",B="biliklər",C="mənbəyidir",D="biliklər mənbəyi",E="mənbəyi"), ans="C", diff="asan", p=0.75, d=0.40),
  list(area=6, text="'Dağlar qarla örtülmüşdür' cümləsində mübtəda hansıdır?", opts=list(A="dağlar",B="qarla",C="örtülmüşdür",D="qar",E="örtülü"), ans="A", diff="asan", p=0.80, d=0.38),
  list(area=6, text="Hansı söz mücərrəd isimdir?", opts=list(A="ev",B="ağac",C="dostluq",D="kitab",E="masa"), ans="C", diff="orta", p=0.62, d=0.46),
  list(area=6, text="'Gözəl', 'yaşıl', 'böyük' sözləri hansı nitq hissəsidir?", opts=list(A="isim",B="fel",C="sifət",D="zərf",E="əvəzlik"), ans="C", diff="asan", p=0.78, d=0.40),
  list(area=6, text="Hansı söz düzgün yazılıb?", opts=list(A="mütəlim",B="müəllim",C="müellim",D="müalim",E="mualim"), ans="B", diff="orta", p=0.58, d=0.48),
  list(area=6, text="'Oxudum, yazdım, öyrəndim' cümləsində neçə fel var?", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="C", diff="asan", p=0.72, d=0.42),
  list(area=6, text="Hansı cümlə sadə cümlədir?", opts=list(A="Gəldim və gördüm",B="O oxuyur",C="Kitab oxudum, dərs yazdım",D="Gələndə deyin",E="Bilirəm ki, oxuyur"), ans="B", diff="orta", p=0.55, d=0.48),
  list(area=6, text="'Azərbaycan' sözündə neçə səs var?", opts=list(A="8",B="9",C="10",D="11",E="12"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=6, text="Hansı söz antonimdir (ziddir)?", opts=list(A="böyük-kiçik",B="ev-bina",C="yol-məsafə",D="kitab-dəftər",E="ağac-meşə"), ans="A", diff="asan", p=0.82, d=0.36),
  list(area=6, text="'Mən, sən, o' hansı əvəzliklərdir?", opts=list(A="göstərici",B="şəxs",C="sual",D="qeyri-müəyyən",E="mənfi"), ans="B", diff="asan", p=0.75, d=0.40),
  list(area=6, text="Hansı cümlədə məchul növ işlənib?", opts=list(A="Kitab oxudum",B="Ev tikilir",C="Bağa getdim",D="Dərs yazdım",E="Ağac əkdim"), ans="B", diff="orta", p=0.52, d=0.50),
  list(area=6, text="'Dünən', 'sabah', 'indi' hansı nitq hissəsidir?", opts=list(A="isim",B="fel",C="sifət",D="zərf",E="ədat"), ans="D", diff="orta", p=0.58, d=0.46),
  list(area=6, text="Hansı söz birləşməsi təyinli tərkibdir?", opts=list(A="oxumaq istəmək",B="ağ ev",C="ev tikmək",D="tez gəlmək",E="dərs oxumaq"), ans="B", diff="çətin", p=0.42, d=0.54),
  list(area=6, text="'Qarabağ' sözü hansı üsulla düzəlib?", opts=list(A="sadə",B="düzəltmə",C="birləşmə",D="tərkib",E="əlavə"), ans="C", diff="çətin", p=0.38, d=0.56),
  list(area=6, text="Hansı cümlədə təsirlik hal var?", opts=list(A="Kitabı oxudum",B="Kitabla gəldim",C="Kitabdan yazdım",D="Kitaba baxdım",E="Kitabda şəkil var"), ans="A", diff="orta", p=0.60, d=0.46),
  list(area=6, text="'Dərs oxumaq, musiqi dinləmək' hansı fel formasıdır?", opts=list(A="əmr",B="şərt",C="əsas",D="məsdər",E="keçmiş"), ans="D", diff="orta", p=0.55, d=0.48),
  list(area=6, text="Hansı söz omonimdır (eyni səslənən)?", opts=list(A="qol (əl) - qol (çay)",B="ev-bina",C="böyük-kiçik",D="ağ-qara",E="yaxşı-pis"), ans="A", diff="çətin", p=0.45, d=0.52),
  list(area=6, text="'Mən oxudum, sən yazırsan' mürəkkəb cümlənin hansı növüdür?", opts=list(A="tabe",B="əlaqəsiz",C="şərti",D="tərkibi",E="qarışıq"), ans="B", diff="çətin", p=0.40, d=0.54),
  list(area=6, text="Hansı şəkilçi hal şəkilçisidir?", opts=list(A="-lıq",B="-da",C="-lı",D="-cı",E="-aq"), ans="B", diff="orta", p=0.62, d=0.44),
  list(area=6, text="'Ağ qaranı seçmək' ifadəsinin mənası nədir?", opts=list(A="rəngləri ayırmaq",B="yaxşı-yamanı bilmək",C="gözəl yazmaq",D="tez oxumaq",E="dərs öyrənmək"), ans="B", diff="orta", p=0.58, d=0.46),
  
  # DİL QAYDALARI (18 tapşırıq)
  list(area=7, text="'Kitablar' sözündə hansı şəkilçi var?", opts=list(A="cəm",B="mənsubiyyət",C="hal",D="fel",E="təsğir"), ans="A", diff="asan", p=0.75, d=0.40),
  list(area=7, text="Samit səslər hansılardır?", opts=list(A="a,e,i",B="b,c,d",C="ə,ı,o",D="u,ü,ö",E="a,ı,u"), ans="B", diff="asan", p=0.80, d=0.38),
  list(area=7, text="'Gəldi' felində hansı zaman var?", opts=list(A="indiki",B="keçmiş",C="gələcək",D="şərt",E="əmr"), ans="B", diff="asan", p=0.78, d=0.40),
  list(area=7, text="Saitlərin neçə növü var?", opts=list(A="4",B="6",C="8",D="9",E="10"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=7, text="'Evə' sözündə hansı hal şəkilçisi var?", opts=list(A="yiyəlik",B="təsirlik",C="yönlük",D="çıxışlıq",E="yerlik"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=7, text="Hansı söz düzgün kökdən alınıb?", opts=list(A="oxucu-oxu",B="yazıcı-yazmaq",C="gəlmə-gəl",D="açma-aç",E="hamısı"), ans="E", diff="orta", p=0.55, d=0.48),
  list(area=7, text="'Yaz-ı-n' sözündə neçə şəkilçi var?", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="B", diff="orta", p=0.62, d=0.44),
  list(area=7, text="Hansı cümlə əmr cümləsidir?", opts=list(A="Gəldi",B="Gələcək",C="Gəl",D="Gəlir",E="Gəlmişdi"), ans="C", diff="asan", p=0.72, d=0.42),
  list(area=7, text="'Məktəb' sözü hansı dilə aiddir?", opts=list(A="türk",B="ərəb",C="fars",D="rus",E="alman"), ans="B", diff="çətin", p=0.42, d=0.54),
  list(area=7, text="Hansı şəkilçi sifət düzəldir?", opts=list(A="-lı/-li",B="-dan/-dən",C="-maq/-mək",D="-ıb/-ib",E="-sa/-sə"), ans="A", diff="orta", p=0.58, d=0.46),
  list(area=7, text="'Azərbaycanca' sözündə hansı şəkilçi var?", opts=list(A="-ca/-cə",B="-dan/-dən",C="-lı/-li",D="-aq/-ək",E="-daş/-dəş"), ans="A", diff="orta", p=0.55, d=0.48),
  list(area=7, text="Qarışıq sait uyğunluğuna nümunə hansıdır?", opts=list(A="ev-ə",B="top-a",C="maşın-a",D="uşaq-a",E="ata-ya"), ans="C", diff="çətin", p=0.38, d=0.56),
  list(area=7, text="'Gəl-mə-di' sözündə neçə heca var?", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="C", diff="asan", p=0.75, d=0.40),
  list(area=7, text="Hansı ədat xəbərlik ədat deyil?", opts=list(A="imiş",B="idi",C="dır",D="dir",E="üçün"), ans="E", diff="çətin", p=0.40, d=0.54),
  list(area=7, text="'Yaxşılıq' sözü necə düzəlib?", opts=list(A="yaxşı+lıq",B="yax+şılıq",C="yaxşılı+q",D="ya+xşılıq",E="yaxşı+lı+q"), ans="A", diff="orta", p=0.60, d=0.46),
  list(area=7, text="Hansı söz təkrardır?", opts=list(A="tez-tez",B="evlər",C="gəlmək",D="yazmaq",E="böyük"), ans="A", diff="asan", p=0.78, d=0.38),
  list(area=7, text="'Mən gələn-də sən getdin' cümləsində hansı şəkilçi var?", opts=list(A="hal",B="zaman",C="şəxs",D="mənsubiyyət",E="say"), ans="B", diff="çətin", p=0.35, d=0.58),
  list(area=7, text="Hansı söz ikimənalıdır?", opts=list(A="qız (uşaq və hava)",B="ev",C="kitab",D="ağac",E="masa"), ans="A", diff="orta", p=0.52, d=0.50),
  
  # YAZI (12 tapşırıq: 10 MC + 2 ESSE)
  list(area=8, text="Hansı durğu işarəsi cümlənin sonunda qoyulur?", opts=list(A="vergül",B="nöqtə",C="tire",D="nida",E="dırnaq"), ans="B", diff="asan", p=0.82, d=0.36),
  list(area=8, text="Sitat gətirəndə hansı işarə işlənir?", opts=list(A="vergül",B="nöqtə",C="tire",D="dırnaq",E="mötərizə"), ans="D", diff="asan", p=0.75, d=0.40),
  list(area=8, text="'Amma', 'lakin', 'ancaq' sözlərindən əvvəl hansı işarə qoyulur?", opts=list(A="nöqtə",B="vergül",C="tire",D="iki nöqtə",E="nida"), ans="B", diff="orta", p=0.58, d=0.46),
  list(area=8, text="İnşada giriş hissəsinin məqsədi nədir?", opts=list(A="nəticə vermək",B="mövzuya giriş",C="əsas fikri yazmaq",D="bitirmək",E="sitat gətirmək"), ans="B", diff="orta", p=0.62, d=0.44),
  list(area=8, text="Məktub yazanda hansı ifadə işlənir?", opts=list(A="Hörmətli müəllim",B="Salam",C="Hey",D="Necəsən",E="Yaxşı"), ans="A", diff="asan", p=0.72, d=0.42),
  list(area=8, text="İnşanın neçə əsas hissəsi var?", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="C", diff="asan", p=0.78, d=0.38),
  list(area=8, text="Müraciətdə hansı durğu işarəsi işlənir?", opts=list(A="vergül",B="nöqtə",C="nida",D="tire",E="iki nöqtə"), ans="A", diff="orta", p=0.55, d=0.48),
  list(area=8, text="Hansı cümlə düzgün yazılıb?", opts=list(A="Mən gəldim evə.",B="mən gəldim evə",C="Mən gəldim evə",D="mən gəldim evə.",E="MƏN GƏLDİM EVƏ"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=8, text="Bildiriş cümləsinin sonunda hansı işarə qoyulur?", opts=list(A="?",B="!",C=".",D=",",E="-"), ans="C", diff="asan", p=0.80, d=0.38),
  list(area=8, text="Plan tərtib edərkən hansı sıra düzgündür?", opts=list(A="nəticə-giriş-əsas",B="giriş-əsas-nəticə",C="əsas-giriş-nəticə",D="nəticə-əsas-giriş",E="əsas-nəticə-giriş"), ans="B", diff="orta", p=0.65, d=0.44)
)

for (i in 1:length(azl_items)) {
  item <- azl_items[[i]]
  irt <- classical_to_irt(item$p, item$d, 0.2)
  
  insert_test_item(
    con = con,
    item_code = sprintf("AZL_%03d", i+1),
    subject_id = azl_id,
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

# ESSE tapşırıqları
insert_test_item(con, "AZL_ESSAY_001", azl_id, 8, essay_type,
  "Esse: 'Mənim ən yaxşı dostum' mövzusunda 150-200 söz həcmində inşa yazın.",
  list(), "", "orta", 0.65, 0.50, 1.2, 0, 0.1, 2.5)

insert_test_item(con, "AZL_ESSAY_002", azl_id, 8, essay_type,
  "Esse: 'Kitabın həyatımızdakı rolu' mövzusunda öz fikirlə rinizi əsaslandırın.",
  list(), "", "çətin", 0.55, 0.55, 1.4, 0.3, 0.1, 3.2)

cat("✅ Azərbaycan dili: 50 tapşırıq\n\n")

# ==============================================================================
# İNGİLİS DİLİ - 50 TAPŞIRIQ
# ==============================================================================

cat("🌍 İNGİLİS DİLİ tapşırıqları...\n")

# Area IDs: READ=9, GRAM=10, WRIT=11

eng_items <- list(
  # READING COMPREHENSION (20 tapşırıq)
  list(area=9, text="What is the capital of the UK?", opts=list(A="Paris",B="London",C="Berlin",D="Rome",E="Madrid"), ans="B", diff="asan", p=0.85, d=0.35),
  list(area=9, text="'The sun rises in the ___'", opts=list(A="west",B="north",C="east",D="south",E="center"), ans="C", diff="asan", p=0.80, d=0.38),
  list(area=9, text="What does 'library' mean?", opts=list(A="kitabxana",B="məktəb",C="bazar",D="restoran",E="park"), ans="A", diff="asan", p=0.78, d=0.40),
  list(area=9, text="'I ___ to school every day.' (go/goes)", opts=list(A="go",B="goes",C="going",D="gone",E="went"), ans="A", diff="asan", p=0.75, d=0.40),
  list(area=9, text="What is the opposite of 'big'?", opts=list(A="large",B="huge",C="small",D="tall",E="wide"), ans="C", diff="asan", p=0.82, d=0.36),
  list(area=9, text="'She ___ a book yesterday.' (read)", opts=list(A="read",B="reads",C="reading",D="readed",E="will read"), ans="A", diff="orta", p=0.60, d=0.46),
  list(area=9, text="How many days are in a week?", opts=list(A="5",B="6",C="7",D="8",E="10"), ans="C", diff="asan", p=0.88, d=0.32),
  list(area=9, text="'Beautiful' is a/an ___", opts=list(A="noun",B="verb",C="adjective",D="adverb",E="pronoun"), ans="C", diff="orta", p=0.62, d=0.44),
  list(area=9, text="What season comes after winter?", opts=list(A="autumn",B="summer",C="spring",D="fall",E="winter"), ans="C", diff="asan", p=0.72, d=0.42),
  list(area=9, text="'I have been studying for 2 hours.' This is ___ tense.", opts=list(A="simple present",B="present continuous",C="present perfect",D="present perfect continuous",E="past simple"), ans="D", diff="çətin", p=0.35, d=0.58),
  list(area=9, text="What is a synonym for 'happy'?", opts=list(A="sad",B="angry",C="joyful",D="tired",E="hungry"), ans="C", diff="orta", p=0.68, d=0.42),
  list(area=9, text="'Can you ___ me?' (help)", opts=list(A="help",B="helps",C="helping",D="helped",E="to help"), ans="A", diff="asan", p=0.75, d=0.40),
  list(area=9, text="How do you spell 'necessary'?", opts=list(A="neccesary",B="necesary",C="neccessary",D="necessary",E="nessesary"), ans="D", diff="çətin", p=0.40, d=0.54),
  list(area=9, text="'He is ___ than his brother.' (tall)", opts=list(A="tall",B="taller",C="tallest",D="more tall",E="most tall"), ans="B", diff="orta", p=0.58, d=0.46),
  list(area=9, text="What does 'fascinating' mean?", opts=list(A="boring",B="interesting",C="difficult",D="easy",E="simple"), ans="B", diff="orta", p=0.55, d=0.48),
  list(area=9, text="'I wish I ___ rich.' (be)", opts=list(A="am",B="was",C="were",D="be",E="been"), ans="C", diff="çətin", p=0.38, d=0.56),
  list(area=9, text="What is the plural of 'child'?", opts=list(A="childs",B="childes",C="children",D="childrens",E="child"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=9, text="'She has ___ finished her homework.' (just)", opts=list(A="just",B="yet",C="already",D="still",E="never"), ans="A", diff="orta", p=0.52, d=0.50),
  list(area=9, text="Which word is an adverb?", opts=list(A="quick",B="quickly",C="quickness",D="quicker",E="quickest"), ans="B", diff="orta", p=0.58, d=0.46),
  list(area=9, text="'The book ___ by millions.' (read - passive)", opts=list(A="read",B="reads",C="is read",D="was read",E="has been read"), ans="C", diff="çətin", p=0.42, d=0.54),
  
  # GRAMMAR & VOCABULARY (18 tapşırıq)
  list(area=10, text="'I ___ my homework.' (do)", opts=list(A="do",B="does",C="doing",D="done",E="did"), ans="A", diff="asan", p=0.78, d=0.40),
  list(area=10, text="'She ___ to the park.' (go - past)", opts=list(A="go",B="goes",C="went",D="gone",E="going"), ans="C", diff="asan", p=0.75, d=0.40),
  list(area=10, text="What is the past participle of 'eat'?", opts=list(A="eat",B="ate",C="eaten",D="eating",E="eats"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=10, text="'There ___ many students in class.' (be)", opts=list(A="is",B="are",C="am",D="be",E="was"), ans="B", diff="asan", p=0.72, d=0.42),
  list(area=10, text="'I have ___ been to Paris.' (never)", opts=list(A="never",B="ever",C="always",D="sometimes",E="often"), ans="A", diff="orta", p=0.62, d=0.44),
  list(area=10, text="What is the comparative of 'good'?", opts=list(A="gooder",B="more good",C="better",D="best",E="goodest"), ans="C", diff="orta", p=0.60, d=0.46),
  list(area=10, text="'If I ___ you, I would study.' (be)", opts=list(A="am",B="was",C="were",D="be",E="been"), ans="C", diff="çətin", p=0.40, d=0.54),
  list(area=10, text="'She can swim, ___?' (question tag)", opts=list(A="can she",B="can't she",C="does she",D="doesn't she",E="is she"), ans="B", diff="çətin", p=0.38, d=0.56),
  list(area=10, text="'The cat is ___ the table.' (preposition)", opts=list(A="in",B="on",C="at",D="by",E="with"), ans="B", diff="asan", p=0.75, d=0.40),
  list(area=10, text="'I look forward to ___ you.' (see)", opts=list(A="see",B="sees",C="seeing",D="seen",E="saw"), ans="C", diff="orta", p=0.55, d=0.48),
  list(area=10, text="What is the superlative of 'beautiful'?", opts=list(A="beautifuler",B="more beautiful",C="beautifulest",D="most beautiful",E="beautifullest"), ans="D", diff="orta", p=0.58, d=0.46),
  list(area=10, text="'He has been working ___ 3 hours.' (for/since)", opts=list(A="for",B="since",C="at",D="in",E="on"), ans="A", diff="orta", p=0.52, d=0.50),
  list(area=10, text="'The house ___ built in 1990.' (be - passive)", opts=list(A="is",B="was",C="were",D="be",E="been"), ans="B", diff="çətin", p=0.42, d=0.54),
  list(area=10, text="'Neither he ___ I am going.' (nor/or)", opts=list(A="or",B="nor",C="and",D="but",E="so"), ans="B", diff="çətin", p=0.35, d=0.58),
  list(area=10, text="'She made me ___ my homework.' (do)", opts=list(A="do",B="to do",C="doing",D="done",E="did"), ans="A", diff="çətin", p=0.38, d=0.56),
  list(area=10, text="'I am used to ___ early.' (get up)", opts=list(A="get up",B="gets up",C="getting up",D="got up",E="to get up"), ans="C", diff="çətin", p=0.40, d=0.54),
  list(area=10, text="What is the past tense of 'bring'?", opts=list(A="bringed",B="brought",C="brang",D="brung",E="bringed"), ans="B", diff="orta", p=0.60, d=0.46),
  list(area=10, text="'The movie was so boring ___ I fell asleep.' (that/then)", opts=list(A="that",B="then",C="than",D="this",E="these"), ans="A", diff="orta", p=0.55, d=0.48),
  
  # WRITING (12 tapşırıq: 10 MC + 2 ESSE)
  list(area=11, text="What punctuation mark ends a question?", opts=list(A=".",B="!",C="?",D=",",E=";"), ans="C", diff="asan", p=0.85, d=0.35),
  list(area=11, text="A paragraph should start with ___", opts=list(A="conclusion",B="topic sentence",C="example",D="ending",E="comma"), ans="B", diff="asan", p=0.75, d=0.40),
  list(area=11, text="Which is a complete sentence?", opts=list(A="Running fast",B="The dog",C="I am happy.",D="Very beautiful",E="In the park"), ans="C", diff="asan", p=0.78, d=0.38),
  list(area=11, text="What should you do before writing an essay?", opts=list(A="write conclusion",B="make a plan",C="write quickly",D="use difficult words",E="write a lot"), ans="B", diff="orta", p=0.62, d=0.44),
  list(area=11, text="'Dear Sir/Madam' is used in ___ letters.", opts=list(A="friendly",B="formal",C="casual",D="personal",E="family"), ans="B", diff="orta", p=0.68, d=0.42),
  list(area=11, text="An essay has ___ main parts.", opts=list(A="1",B="2",C="3",D="4",E="5"), ans="C", diff="asan", p=0.72, d=0.42),
  list(area=11, text="Which sentence is correct?", opts=list(A="He dont like it",B="He doesn't like it",C="He don't likes it",D="He doesn't likes it",E="He doesnt like it"), ans="B", diff="orta", p=0.60, d=0.46),
  list(area=11, text="'However', 'therefore', 'moreover' are ___", opts=list(A="nouns",B="verbs",C="linking words",D="adjectives",E="pronouns"), ans="C", diff="orta", p=0.58, d=0.46),
  list(area=11, text="Where does a comma go? 'I like apples___ oranges and bananas.'", opts=list(A="nowhere",B="after apples",C="after oranges",D="after and",E="after bananas"), ans="B", diff="orta", p=0.55, d=0.48),
  list(area=11, text="What is a topic sentence?", opts=list(A="last sentence",B="any sentence",C="main idea sentence",D="example sentence",E="short sentence"), ans="C", diff="orta", p=0.65, d=0.44)
)

for (i in 1:length(eng_items)) {
  item <- eng_items[[i]]
  irt <- classical_to_irt(item$p, item$d, 0.2)
  
  insert_test_item(
    con = con,
    item_code = sprintf("ENG_%03d", i+1),
    subject_id = eng_id,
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

# ESSE tapşırıqları
insert_test_item(con, "ENG_ESSAY_001", eng_id, 11, essay_type,
  "Essay: Write about 'My favorite hobby' in 150-200 words.",
  list(), "", "orta", 0.60, 0.52, 1.3, 0.1, 0.1, 2.8)

insert_test_item(con, "ENG_ESSAY_002", eng_id, 11, essay_type,
  "Essay: 'The importance of learning English' - Give your opinion with examples.",
  list(), "", "çətin", 0.50, 0.56, 1.5, 0.4, 0.1, 3.5)

cat("✅ İngilis dili: 50 tapşırıq\n\n")

# ==============================================================================
# FİNAL STATİSTİKA
# ==============================================================================

stats <- get_db_statistics(con)
print_db_statistics(stats)

dbDisconnect(con)
cat("\n✅ 100 tapşırıq (AZL + ENG) əlavə edildi!\n")
cat("📊 CƏMİ: 151 tapşırıq database-də\n\n")

