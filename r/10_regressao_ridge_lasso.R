source("r/00_configuracao.R")

# SCRIPT 10 - REGRESSAO RIDGE E LASSO
# PROJETO OLIST - PREVISAO DO FRETE

library(glmnet)

# 1. PREPARACAO DOS DADOS

# Utilizar os conjuntos criados no Script 06
if (!exists("treino") || !exists("teste")) {
  stop("Execute primeiro o Script 06 para criar treino e teste.")
}

# Selecionar as variaveis explicativas
variaveis <- c(
  "price",
  "product_weight_g",
  "volume_cm3"
)

# Preparar as matrizes
x_treino <- as.matrix(treino[, variaveis])
x_teste <- as.matrix(teste[, variaveis])

# Variavel dependente
y_treino <- treino$freight_value
y_teste <- teste$freight_value

cat("===== DIMENSOES DOS DADOS =====\n")
cat("Treino:", nrow(x_treino), "registos\n")
cat("Teste:", nrow(x_teste), "registos\n")
cat("Variaveis explicativas:", ncol(x_treino), "\n\n")

# 2. TREINO DO MODELO RIDGE

set.seed(42)

modelo_ridge <- cv.glmnet(
  x = x_treino,
  y = y_treino,
  alpha = 0,
  nfolds = 5,
  standardize = TRUE
)

# 3. TREINO DO MODELO LASSO

set.seed(42)

modelo_lasso <- cv.glmnet(
  x = x_treino,
  y = y_treino,
  alpha = 1,
  nfolds = 5,
  standardize = TRUE
)

# 4. COMPARACAO DOS LAMBDAS

comparacao_lambda <- data.frame(
  Modelo = c("Ridge", "Lasso"),
  Lambda_Min = c(
    modelo_ridge$lambda.min,
    modelo_lasso$lambda.min
  ),
  Lambda_1SE = c(
    modelo_ridge$lambda.1se,
    modelo_lasso$lambda.1se
  )
)

cat("===== LAMBDAS SELECIONADOS =====\n")
print(comparacao_lambda)
cat("\n")

# 5. PREVISOES DOS MODELOS

# Ridge
previsoes_ridge <- as.numeric(
  predict(
    modelo_ridge,
    newx = x_teste,
    s = "lambda.min"
  )
)

# Lasso
previsoes_lasso <- as.numeric(
  predict(
    modelo_lasso,
    newx = x_teste,
    s = "lambda.min"
  )
)

# 6. AVALIACAO DOS MODELOS

# Funcao para calcular as metricas
avaliar_modelo <- function(real, previsto) {

  erros <- real - previsto

  MAE <- mean(abs(erros))
  RMSE <- sqrt(mean(erros^2))
  R2 <- 1 - sum(erros^2) /
    sum((real - mean(real))^2)

  return(c(
    MAE = MAE,
    RMSE = RMSE,
    R2 = R2
  ))
}

# Avaliar Ridge e Lasso
resultado_ridge <- avaliar_modelo(
  y_teste,
  previsoes_ridge
)

resultado_lasso <- avaliar_modelo(
  y_teste,
  previsoes_lasso
)

# Comparacao
comparacao_regularizacao <- data.frame(
  Modelo = c("Ridge", "Lasso"),
  MAE = round(c(
    resultado_ridge["MAE"],
    resultado_lasso["MAE"]
  ), 2),
  RMSE = round(c(
    resultado_ridge["RMSE"],
    resultado_lasso["RMSE"]
  ), 2),
  R2 = round(c(
    resultado_ridge["R2"],
    resultado_lasso["R2"]
  ), 4)
)

cat("===== COMPARACAO RIDGE E LASSO =====\n")
print(comparacao_regularizacao)
cat("\n")

# 7. ANALISE DOS COEFICIENTES

# Extrair coeficientes
coef_ridge <- as.matrix(
  coef(modelo_ridge, s = "lambda.min")
)

coef_lasso <- as.matrix(
  coef(modelo_lasso, s = "lambda.min")
)

# Criar tabela comparativa
comparacao_coeficientes <- data.frame(
  Variavel = rownames(coef_ridge),
  Ridge = as.numeric(coef_ridge[, 1]),
  Lasso = as.numeric(coef_lasso[, 1])
)

cat("===== COEFICIENTES DOS MODELOS =====\n")
print(comparacao_coeficientes)
cat("\n")

# Contar variaveis mantidas pelo Lasso
# Excluir o intercepto da contagem
variaveis_lasso <- sum(
  coef_lasso[-1, 1] != 0
)

cat(
  "Variaveis mantidas pelo Lasso:",
  variaveis_lasso,
  "de",
  length(variaveis),
  "\n\n"
)

# 8. CRIAR PASTAS DE RESULTADOS

pasta_resultados <- file.path(pasta_projeto, "resultados", "OLIST")
pasta_graficos <- file.path(
  pasta_resultados,
  "graficos"
)

dir.create(
  pasta_graficos,
  recursive = TRUE,
  showWarnings = FALSE
)

# 9. GRAFICOS DE VALIDACAO CRUZADA

png(
  file.path(
    pasta_graficos,
    "10_validacao_ridge_lasso.png"
  ),
  width = 1600,
  height = 850,
  res = 130
)

# Dois graficos lado a lado
# Margem superior reservada para os numeros
# de coeficientes exibidos pelo glmnet
par(
  mfrow = c(1, 2),
  mar = c(5, 5, 5, 2),
  oma = c(0, 0, 2, 0)
)

# Grafico Ridge
plot(modelo_ridge)

# Grafico Lasso
plot(modelo_lasso)

# Titulo geral fora da area dos graficos
mtext(
  "Validacao Cruzada - Ridge e Lasso",
  outer = TRUE,
  side = 3,
  line = 0.5,
  cex = 1.2,
  font = 2
)

dev.off()

# 10. EXPORTAR RESULTADOS

write.csv(
  comparacao_regularizacao,
  file.path(
    pasta_resultados,
    "10_comparacao_ridge_lasso.csv"
  ),
  row.names = FALSE
)

write.csv(
  comparacao_lambda,
  file.path(
    pasta_resultados,
    "10_comparacao_lambda.csv"
  ),
  row.names = FALSE
)

write.csv(
  comparacao_coeficientes,
  file.path(
    pasta_resultados,
    "10_coeficientes_ridge_lasso.csv"
  ),
  row.names = FALSE
)

# 11. FINALIZACAO

cat("\n============================================\n")
cat("SCRIPT 10 EXECUTADO COM SUCESSO\n")
cat("============================================\n")

cat("\nFicheiros gerados:\n")
cat("- 10_comparacao_ridge_lasso.csv\n")
cat("- 10_comparacao_lambda.csv\n")
cat("- 10_coeficientes_ridge_lasso.csv\n")
cat("- graficos/10_validacao_ridge_lasso.png\n")
