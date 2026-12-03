source("r/00_configuracao.R")

# SCRIPT 04 - ANALISE EXPLORATORIA DE DADOS (EDA)
# Projeto: Brazilian E-Commerce - Olist
# Fonte: Modelo dimensional DW_OLIST
# Linguagem: R

# 1. CARREGAR PACOTES
# Instalar apenas uma vez, se necessario:
# install.packages(c("DBI", "odbc", "dplyr", "dbplyr"))

library(DBI)
library(odbc)
library(dplyr)
library(dbplyr)

# 2. DEFINIR PASTAS DO PROJETO

pasta_resultados <- file.path(
  pasta_projeto, "resultados", "OLIST"
)

pasta_graficos <- file.path(
  pasta_resultados, "graficos"
)

dir.create(
  pasta_graficos,
  recursive = TRUE,
  showWarnings = FALSE
)

# 3. VERIFICAR CONEXAO COM SQL SERVER

if (!exists("con") || !DBI::dbIsValid(con)) {
  source(file.path(
    pasta_projeto, "r", "03_conexao_sql_server.R"
  ))
}

cat("\n===== CONEXAO =====\n")
cat("Conexao ativa:", DBI::dbIsValid(con), "\n")

# 4. IMPORTAR DADOS DE VENDAS

vendas <- tbl(
  con,
  in_schema("fact", "vendas")
) |>
  collect()

cat("\n===== IMPORTACAO =====\n")
cat("Total de registos:", nrow(vendas), "\n")
cat("Total de variaveis:", ncol(vendas), "\n")

# 5. EXPLORACAO INICIAL

cat("\n===== PRIMEIROS REGISTOS =====\n")
print(head(vendas))

cat("\n===== ESTRUTURA DOS DADOS =====\n")
str(vendas)

cat("\n===== NOMES DAS VARIAVEIS =====\n")
print(names(vendas))

# 6. VERIFICAR VALORES AUSENTES

cat("\n===== VALORES AUSENTES =====\n")

valores_ausentes <- data.frame(
  Variavel = names(vendas),
  Total_Ausentes = colSums(is.na(vendas))
)

print(valores_ausentes)

write.csv(
  valores_ausentes,
  file.path(pasta_resultados, "04_valores_ausentes.csv"),
  row.names = FALSE
)

# 7. ESTATISTICAS DESCRITIVAS

cat("\n===== RESUMO ESTATISTICO =====\n")

print(summary(vendas[, c("price", "freight_value")]))

# 8. ESTATISTICAS DETALHADAS

estatisticas <- vendas |>
  summarise(
    Total_Itens = n(),
    Preco_Medio = mean(price, na.rm = TRUE),
    Preco_Mediano = median(price, na.rm = TRUE),
    Preco_Minimo = min(price, na.rm = TRUE),
    Preco_Maximo = max(price, na.rm = TRUE),
    Desvio_Padrao_Preco = sd(price, na.rm = TRUE),
    Frete_Medio = mean(freight_value, na.rm = TRUE),
    Frete_Mediano = median(freight_value, na.rm = TRUE),
    Frete_Minimo = min(freight_value, na.rm = TRUE),
    Frete_Maximo = max(freight_value, na.rm = TRUE),
    Desvio_Padrao_Frete = sd(freight_value, na.rm = TRUE)
  )

cat("\n===== ESTATISTICAS DETALHADAS =====\n")
print(estatisticas)

write.csv(
  estatisticas,
  file.path(pasta_resultados, "04_estatisticas_descritivas.csv"),
  row.names = FALSE
)

# 9. ANALISE DOS PERCENTIS

cat("\n===== PERCENTIS DOS PRECOS =====\n")

percentis_preco <- quantile(
  vendas$price,
  probs = c(0, 0.25, 0.50, 0.75, 0.90, 0.95, 0.99, 1),
  na.rm = TRUE
)

print(percentis_preco)

cat("\n===== PERCENTIS DOS FRETES =====\n")

percentis_frete <- quantile(
  vendas$freight_value,
  probs = c(0, 0.25, 0.50, 0.75, 0.90, 0.95, 0.99, 1),
  na.rm = TRUE
)

print(percentis_frete)

tabela_percentis <- data.frame(
  Percentil = names(percentis_preco),
  Preco = as.numeric(percentis_preco),
  Frete = as.numeric(percentis_frete)
)

write.csv(
  tabela_percentis,
  file.path(pasta_resultados, "04_percentis.csv"),
  row.names = FALSE
)

# 10. HISTOGRAMA DOS PRECOS

# 10. HISTOGRAMA DOS PRECOS

png(
  file.path(pasta_graficos, "04_histograma_precos.png"),
  width = 2400,
  height = 1600,
  res = 300
)

hist(
  vendas$price,
  breaks = 60,
  xlim = c(0, 1000),
  main = "Distribuicao dos precos - Olist",
  xlab = "Preco (R$)",
  ylab = "Frequencia",
  col = "#339D88",
  border = "white"
)

dev.off()

# 11. HISTOGRAMA DOS FRETES

# 11. HISTOGRAMA DOS FRETES

png(
  file.path(pasta_graficos, "04_histograma_fretes.png"),
  width = 2400,
  height = 1600,
  res = 300
)

hist(
  vendas$freight_value,
  breaks = 60,
  xlim = c(0, 100),
  main = "Distribuicao dos valores de frete",
  xlab = "Frete (R$)",
  ylab = "Frequencia",
  col = "#339D88",
  border = "white"
)

dev.off()

# HISTOGRAMAS COM FOCO NO PERCENTIL 99

limite_preco <- quantile(vendas$price, 0.99, na.rm = TRUE)
limite_frete <- quantile(vendas$freight_value, 0.99, na.rm = TRUE)

# Precos
png(
  file.path(pasta_graficos, "04_precos_p99.png"),
  width = 2400, height = 1600, res = 300
)

hist(
  vendas$price[vendas$price <= limite_preco],
  breaks = 50,
  main = "Distribuicao dos precos - Ate P99",
  xlab = "Preco (R$)",
  col = "#339D88",
  border = "white"
)

dev.off()

# Fretes
png(
  file.path(pasta_graficos, "04_fretes_p99.png"),
  width = 2400, height = 1600, res = 300
)

hist(
  vendas$freight_value[vendas$freight_value <= limite_frete],
  breaks = 50,
  main = "Distribuicao dos fretes - Ate P99",
  xlab = "Frete (R$)",
  col = "#339D88",
  border = "white"
)

dev.off()

# 12. BOXPLOTS DOS PRECOS

# Boxplot completo, com todos os valores
png(
  file.path(pasta_graficos, "04_boxplot_completo.png"),
  width = 2400, height = 1600, res = 300
)

boxplot(
  vendas$price,
  horizontal = TRUE,
  main = "Distribuicao completa dos precos - Olist",
  xlab = "Preco (R$)",
  col = "#339D88",
  border = "#245F55",
  outpch = 16,
  outcex = 0.4
)

dev.off()

# Boxplot com foco ate ao percentil 99
limite_p99 <- quantile(
  vendas$price, 0.99, na.rm = TRUE
)

precos_foco <- vendas$price[
  !is.na(vendas$price) &
    vendas$price <= limite_p99
]

png(
  file.path(pasta_graficos, "04_boxplot_precos_p99.png"),
  width = 2400, height = 1600, res = 300
)

boxplot(
  precos_foco,
  horizontal = TRUE,
  main = "Distribuicao dos precos - Ate P99",
  xlab = "Preco (R$)",
  col = "#339D88",
  border = "#245F55",
  outpch = 16,
  outcex = 0.4
)

dev.off()

# Estatisticas para interpretacao
cat("\n===== INTERPRETACAO DO BOXPLOT =====\n")

print(quantile(
  vendas$price,
  probs = c(0.25, 0.50, 0.75, 0.99),
  na.rm = TRUE
))

# 13. CORRELACAO ENTRE PRECO E FRETE

correlacao <- cor(
  vendas$price,
  vendas$freight_value,
  use = "complete.obs",
  method = "pearson"
)

cat("\n===== CORRELACAO DE PEARSON =====\n")
cat("Correlacao:", round(correlacao, 4), "\n")

resultado_correlacao <- data.frame(
  Variavel_1 = "price",
  Variavel_2 = "freight_value",
  Metodo = "Pearson",
  Correlacao = correlacao
)

write.csv(
  resultado_correlacao,
  file.path(pasta_resultados, "04_correlacao.csv"),
  row.names = FALSE
)

# 14. REGRESSAO LINEAR SIMPLES

modelo <- lm(
  freight_value ~ price,
  data = vendas
)

cat("\n===== REGRESSAO LINEAR =====\n")
print(summary(modelo))

# 15. GRAFICO DE DISPERSAO COM LINHA DE TENDENCIA

png(
  filename = file.path(
    pasta_graficos, "04_dispersao_preco_frete.png"
  ),
  width = 2400,
  height = 1600,
  res = 300
)

plot(
  vendas$price,
  vendas$freight_value,
  main = "Relacao entre preco e frete - Olist",
  xlab = "Preco (R$)",
  ylab = "Frete (R$)",
  pch = 16,
  cex = 0.35,
  col = rgb(0.0, 0.45, 0.55, 0.15)
)

abline(
  modelo,
  col = "#D9534F",
  lwd = 2
)

legend(
  "topright",
  legend = paste0(
    "Pearson r = ", round(correlacao, 3)
  ),
  bty = "n"
)

dev.off()

# 16. IDENTIFICAR POSSIVEIS OUTLIERS PELO IQR

q1 <- quantile(vendas$price, 0.25, na.rm = TRUE)
q3 <- quantile(vendas$price, 0.75, na.rm = TRUE)

iqr_preco <- IQR(vendas$price, na.rm = TRUE)

limite_inferior <- q1 - 1.5 * iqr_preco
limite_superior <- q3 + 1.5 * iqr_preco

outliers_preco <- vendas |>
  filter(
    price < limite_inferior |
      price > limite_superior
  )

cat("\n===== POSSIVEIS OUTLIERS =====\n")
cat("Limite inferior:", limite_inferior, "\n")
cat("Limite superior:", limite_superior, "\n")
cat("Total de outliers:", nrow(outliers_preco), "\n")
cat(
  "Percentual de outliers:",
  round(100 * nrow(outliers_preco) / nrow(vendas), 2),
  "%\n"
)

# Guardar apenas um resumo, sem excluir registos
resumo_outliers <- data.frame(
  Limite_Inferior = limite_inferior,
  Limite_Superior = limite_superior,
  Total_Outliers = nrow(outliers_preco),
  Percentual_Outliers = 100 * nrow(outliers_preco) / nrow(vendas)
)

write.csv(
  resumo_outliers,
  file.path(pasta_resultados, "04_resumo_outliers.csv"),
  row.names = FALSE
)

# Estatisticas dos precos
summary(vendas$price)

# Estatisticas dos fretes
summary(vendas$freight_value)

# Percentis dos precos
quantile(
  vendas$price,
  probs = c(0.25, 0.50, 0.75, 0.90, 0.95, 0.99),
  na.rm = TRUE
)

# Percentis dos fretes
quantile(
  vendas$freight_value,
  probs = c(0.25, 0.50, 0.75, 0.90, 0.95, 0.99),
  na.rm = TRUE
)

quantile(
  vendas$price,
  probs = c(0.25, 0.50, 0.75, 0.90, 0.95, 0.99),
  na.rm = TRUE
)

# Correlacao de Pearson
cor(
  vendas$price,
  vendas$freight_value,
  use = "complete.obs",
  method = "pearson"
)

# Correlacao de Spearman
cor(
  vendas$price,
  vendas$freight_value,
  use = "complete.obs",
  method = "spearman"
)
# 17. FINALIZACAO

cat("\n========================================\n")
cat("SCRIPT 04 - ANALISE EXPLORATORIA CONCLUIDA\n")
cat("========================================\n")

cat("\nGraficos guardados em:\n")
cat(pasta_graficos, "\n")

cat("\nRelatorios CSV guardados em:\n")
cat(pasta_resultados, "\n")
