# 🤖 EDU-INSIGHT AI AGENT - Agentic Workflow

## SİSTEM ARXITEKTURASI

### 1. CODE ANALYZER AGENT
- R Shiny kodunu oxuyur
- Struktur təhlili
- Dependency-lər
- Xəta axtarışı
- Performance bottlenecks

### 2. AUTO-FIX AGENT  
- Xətaları düzəldir
- Best practices tətbiq edir
- Kod optimallaşdırması
- Test yazır

### 3. DOCKER AGENT
- Dockerfile yaradır
- docker-compose.yml
- .dockerignore
- Production-ready setup

### 4. GITHUB AGENT
- Repo yaradır
- README.md generasiya edir
- .gitignore
- GitHub Actions (CI/CD)
- Automated deployment

### 5. MASTER ORCHESTRATOR
- Bütün agentləri idarə edir
- Task pipeline
- Error handling
- Progress reporting

## İSTİFADƏ
```r
# Sadə tapşırıq
deploy_agent(
  project_path = "~/Desktop/edu-insight-ai",
  target = "production",
  platform = "docker"
)

# Agent özü:
# 1. ✅ Kodu analiz edir
# 2. ✅ Xətaları düzəldir  
# 3. ✅ Docker files yaradır
# 4. ✅ GitHub-a push edir
# 5. ✅ Deploy edir
```

## TEXNOLOGİYALAR

- **AI Models:** GPT-5 Pro (code), O1-Pro (reasoning)
- **R Packages:** reticulate, gh, httr
- **Docker:** Multi-stage builds
- **GitHub:** REST API v3

