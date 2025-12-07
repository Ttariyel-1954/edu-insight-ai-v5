# 🚀 SÜRƏTLI BAŞLANĞIC - MacOS

## 5 dəqiqədə EDU-INSIGHT AI-ni işə salın!

### ADDIM 1: Terminal açın
```bash
# Spotlight Search ilə (⌘ + Space)
# "Terminal" yazın və Enter basın
```

### ADDIM 2: Layihə qovluğu yaradın
```bash
cd ~/Desktop
mkdir EDU-INSIGHT-AI
cd EDU-INSIGHT-AI
```

### ADDIM 3: R qovluğu yaradın
```bash
mkdir R
```

### ADDIM 4: Faylları yerləşdirin

Yüklədiyiniz faylları aşağıdakı strukturda yerləşdirin:

```
~/Desktop/EDU-INSIGHT-AI/
├── app.R              ← Əsas fayl
├── R/
│   ├── claude_api.R   ← API funksiyaları
│   └── news_scraper.R ← Xəbər funksiyaları
└── README.md          ← Təlimatlar
```

### ADDIM 5: API açarını əlavə edin

Terminal-da:
```bash
# .zshrc faylını açın
nano ~/.zshrc

# Faylın SONUNA bu sətri əlavə edin (öz açarınızla):
export ANTHROPIC_API_KEY="sk-ant-api03-XXXXXXX"

# Faylı yadda saxlayın:
# Ctrl + O (saxla)
# Enter (təsdiq)
# Ctrl + X (çıx)

# Dəyişikliyi tətbiq edin
source ~/.zshrc

# Yoxlayın (açarınız görsənməlidir)
echo $ANTHROPIC_API_KEY
```

### ADDIM 6: R paketlərini quraşdırın

Terminal-da R açın:
```bash
R
```

R-da aşağıdakı əmrləri daxil edin:
```r
install.packages(c(
  "shiny", 
  "bslib", 
  "httr", 
  "jsonlite", 
  "DT", 
  "shinyWidgets", 
  "plotly", 
  "shinydashboard"
))

# Quraşdırma bitdikdən sonra çıxın
q()
```

### ADDIM 7: RStudio-da açın

1. RStudio-nu açın
2. File → Open File → app.R seçin
3. Yuxarı sağda "Run App" düyməsinə basın
4. HƏZZ ALIN! 🎉

---

## ⚡ Və ya Terminal-dan birbaşa:

```bash
cd ~/Desktop/EDU-INSIGHT-AI
R -e "shiny::runApp('app.R')"
```

---

## ✅ YOXLANDİ? İşə salın!

Tətbiq açıldıqdan sonra:
- ✅ Sol sidebar-da API Status "Aktiv" olmalıdır
- ✅ "AI Köməkçi" bölməsində sual yazın
- ✅ "AI Modellər" bölməsinə baxın
- ✅ IRT kalkulyatoru test edin

---

## 🆘 PROBLEM?

### "API açarı tapılmadı"
```bash
echo $ANTHROPIC_API_KEY
# Əgər boşdursa, ADDIM 5-i təkrar edin
```

### "Paket tapılmır"
```r
# R-da
install.packages("paket_adi")
```

### Başqa problem
- README.md faylını oxuyun
- MACOX_SETUP.md-də ətraflı təlimatlar var
- Email: talibov.tariyel@gmail.com

---

**UĞURLAR! 🎊**

🇦🇿 Made in Azerbaijan with ❤️