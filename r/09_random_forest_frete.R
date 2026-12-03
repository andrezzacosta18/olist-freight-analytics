
source("r/00_configuracao.R")

# ==========================================
# SCRIPT 09 - RANDOM FOREST
# ==========================================

library(randomForest)

# 1. TREINAR OU CARREGAR O MODELO

arquivo_modelo <- file.path(
  pasta_resultados,
  "09_modelo_random_forest.rds"
)

if (file.exists(arquivo_modelo)) {
  
  modelo_rf <- readRDS(arquivo_modelo)
  cat("Modelo carregado do ficheiro RDS.\n")
  
} else {
  
  set.seed(42)
  
  inicio <- Sys.time()
  
  modelo_rf <- randomForest(
    freight_value ~ price + product_weight_g + volume_cm3,
    data = treino,
    ntree = 100,
    importance = TRUE,
    do.trace = 20
  )
  
  fim <- Sys.time()
  
  cat(
    "Tempo de treino:",
    round(as.numeric(difftime(fim, inicio, units = "mins")), 2),
    "minutos\n"
  )
  
  saveRDS(modelo_rf, arquivo_modelo)
}

print(modelo_rf)


# ==========================================
# 2. FAZER PREVISOES
# ==========================================

previsoes_rf <- predict(
  modelo_rf,
  newdata = teste
)

erros_rf <- teste$freight_value - previsoes_rf


# ==========================================
# 3. AVALIAR O MODELO
# ==========================================

MAE_rf <- mean(abs(erros_rf))

RMSE_rf <- sqrt(mean(erros_rf^2))

R2_rf <- 1 - sum(erros_rf^2) / SST

cat("\nRESULTADOS RANDOM FOREST\n")
cat("MAE:", round(MAE_rf, 2), "\n")
cat("RMSE:", round(RMSE_rf, 2), "\n")
cat("R2:", round(R2_rf, 4), "\n")


# ==========================================
# 4. COMPARAR OS MODELOS
# ==========================================

comparacao_modelos <- data.frame(
  Modelo = c(
    "Baseline",
    "Regressao Linear",
    "Arvore de Decisao",
    "Random Forest"
  ),
  MAE = round(c(
    MAE_baseline, MAE, MAE_arvore, MAE_rf
  ), 2),
  RMSE = round(c(
    RMSE_baseline, RMSE, RMSE_arvore, RMSE_rf
  ), 2),
  R2 = round(c(
    R2_baseline, R2, R2_arvore, R2_rf
  ), 4)
)

print(comparacao_modelos)

write.csv(
  comparacao_modelos,
  file.path(pasta_resultados, "09_comparacao_modelos.csv"),
  row.names = FALSE
)


# ==========================================
# 5. IMPORTANCIA DAS VARIAVEIS
# ==========================================

importancia <- importance(modelo_rf)

print(importancia)

varImpPlot(modelo_rf)


# ==========================================
# 6. GUARDAR GRAFICO
# ==========================================

png(
  file.path(pasta_graficos, "09_importancia_variaveis_rf.png"),
  width = 1600,
  height = 900,
  res = 140
)

par(mfrow = c(1, 2), mar = c(5, 11, 4, 3))

valores_mse <- sort(importancia[, "%IncMSE"])

barplot(
  valores_mse,
  horiz = TRUE,
  las = 1,
  col = "#339D88",
  main = "Importancia Preditiva",
  xlab = "%IncMSE"
)

valores_pureza <- sort(importancia[, "IncNodePurity"])

barplot(
  valores_pureza,
  horiz = TRUE,
  las = 1,
  col = "#339D88",
  main = "Reducao do Erro",
  xlab = "IncNodePurity"
)

dev.off()

# EXPORTAR RESULTADOS PARA O POWER BI

resultados_rf <- data.frame(
  Frete_Real = teste$freight_value,
  Frete_Previsto = previsoes_rf,
  Erro = teste$freight_value - previsoes_rf
)

write.csv(
  resultados_rf,
  file.path(pasta_resultados, "09_resultados_rf_powerbi.csv"),
  row.names = FALSE
)

cat("Resultados exportados para o Power BI!\n")

cat("\nScript 09 concluido!\n")
