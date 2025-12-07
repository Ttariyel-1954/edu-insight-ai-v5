# ==============================================================================
# GITHUB AGENT - Repository Management
# ==============================================================================

generate_readme <- function(project_name = "EDU-INSIGHT AI v5.0") {
  cat("Generating README.md...\n")
  
  readme <- sprintf('# 🤖 %s

Full AI-powered educational management system.

## Features
- AI Integration (Claude + GPT-5.1)
- 22 School Management
- Automated Agents

## Quick Start
```r
shiny::runApp()
```
', project_name)
  
  writeLines(readme, "README.md")
  cat("✅ README.md created!\n")
  
  return("README.md")
}
