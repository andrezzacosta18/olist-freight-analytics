# CONFIGURACAO UNICA DO PROJETO OLIST
# Abra o projeto RStudio ou execute este ficheiro antes das analises.
pasta_projeto <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
if (!file.exists(file.path(pasta_projeto, "r", "00_configuracao.R"))) stop("Execute a partir da raiz do repositorio.")
setwd(pasta_projeto)
pasta_base <- pasta_projeto
pasta_originais <- "dados/originais"
pasta_tratados <- "dados/tratados"
pasta_finais <- "dados/finais"
pasta_resultados <- "resultados/OLIST"
pasta_graficos <- "resultados/OLIST/graficos"
for (pasta in c(pasta_originais, pasta_tratados, pasta_finais, pasta_resultados, pasta_graficos)) {
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)
}
cat("Projeto:", getwd(), "\n")
