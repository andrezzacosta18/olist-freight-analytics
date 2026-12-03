source("r/00_configuracao.R")

# SCRIPT 07 - REGRESSAO LINEAR DO FRETE
# Projeto: Brazilian E-Commerce - Olist

modelo_linear <- lm(
  freight_value ~ price + product_weight_g + volume_cm3,
  data = treino
)

summary(modelo_linear)

# SCRIPT 07 - ETAPA 2
# AVALIACAO DA REGRESSAO LINEAR

previsoes <- predict(
  modelo_linear,
  newdata = teste
)

resultados <- data.frame(
  Frete_Real = teste$freight_value,
  Frete_Previsto = previsoes
)

print(head(resultados, 10))

erros <- resultados$Frete_Real -
  resultados$Frete_Previsto

# 4. MAE - Erro Absoluto Medio
MAE <- mean(abs(erros))

# 5. RMSE - Raiz do Erro Quadratico Medio
RMSE <- sqrt(mean(erros^2))

# 6. R² - Coeficiente de determinacao no teste
SSE <- sum(erros^2)

SST <- sum(
  (resultados$Frete_Real -
     mean(resultados$Frete_Real))^2
)

R2 <- 1 - SSE / SST

cat("\n===== AVALIACAO DO MODELO =====\n")

cat("MAE:", round(MAE, 2), "\n")
cat("RMSE:", round(RMSE, 2), "\n")
cat("R²:", round(R2, 4), "\n")

cat(
  "Previsoes negativas:",
  sum(previsoes < 0),
  "\n"
)

# SCRIPT 07 - ETAPA 3
# COMPARACAO COM MODELO BASELINE

frete_medio <- mean(treino$freight_value)

previsoes_baseline <- rep(
  frete_medio,
  nrow(teste)
)

erros_baseline <- teste$freight_value -
  previsoes_baseline

MAE_baseline <- mean(abs(erros_baseline))

RMSE_baseline <- sqrt(mean(erros_baseline^2))

SSE_baseline <- sum(erros_baseline^2)

R2_baseline <- 1 - SSE_baseline / SST

comparacao_modelos <- data.frame(
  Modelo = c("Baseline", "Regressao Linear"),
  MAE = c(MAE_baseline, MAE),
  RMSE = c(RMSE_baseline, RMSE),
  R2 = c(R2_baseline, R2)
)

print(comparacao_modelos)

# SCRIPT 07 - ETAPA 4
# GRAFICO: FRETE REAL X FRETE PREVISTO

library(ggplot2)

grafico_previsao <- ggplot(
  resultados,
  aes(x = Frete_Real, y = Frete_Previsto)
) +
  geom_point(
    color = "#339D88",
    alpha = 0.15,
    size = 1
  ) +
  geom_abline(
    intercept = 0,
    slope = 1,
    color = "#B94B4B",
    linewidth = 1
  ) +
  labs(
    title = "Regressao Linear - Frete Real x Previsto",
    subtitle = "A linha vermelha representa a previsao perfeita",
    x = "Frete real (R$)",
    y = "Frete previsto (R$)"
  ) +
  theme_minimal(base_size = 13)

print(grafico_previsao)

ggsave(
  filename = file.path(
    pasta_graficos,
    "07_frete_real_vs_previsto.png"
  ),
  plot = grafico_previsao,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# SCRIPT 07 - ETAPA 5
# ANALISE DOS RESIDUOS

library(ggplot2)

resultados$Residuo <- resultados$Frete_Real -
  resultados$Frete_Previsto

grafico_residuos <- ggplot(
  resultados,
  aes(x = Frete_Previsto, y = Residuo)
) +
  geom_point(
    color = "#339D88",
    alpha = 0.15,
    size = 1
  ) +
  geom_hline(
    yintercept = 0,
    color = "#B94B4B",
    linewidth = 1
  ) +
  labs(
    title = "Analise dos Residuos - Regressao Linear",
    subtitle = "Distribuicao dos erros de previsao",
    x = "Frete previsto (R$)",
    y = "Residuo (R$)"
  ) +
  theme_minimal(base_size = 13)

print(grafico_residuos)

ggsave(
  filename = file.path(
    pasta_graficos,
    "07_analise_residuos.png"
  ),
  plot = grafico_residuos,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# SCRIPT 07 - ETAPA 6
# ERROS POR FAIXA DE FRETE

library(dplyr)

resultados$Erro_Absoluto <- abs(resultados$Residuo)

resultados$Faixa_Frete <- cut(
  resultados$Frete_Real,
  breaks = c(-Inf, 20, 50, 100, Inf),
  labels = c(
    "Ate R$ 20",
    "R$ 20 a 50",
    "R$ 50 a 100",
    "Acima de R$ 100"
  )
)

erros_por_faixa <- resultados |>
  group_by(Faixa_Frete) |>
  summarise(
    Quantidade = n(),
    MAE = mean(Erro_Absoluto),
    .groups = "drop"
  )

print(erros_por_faixa)
