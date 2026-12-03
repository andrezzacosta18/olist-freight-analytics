source("r/00_configuracao.R")

# SCRIPT 08 - ARVORE DE DECISAO
# Projeto: Brazilian E-Commerce - Olist

# Instalar somente se necessario
# install.packages("rpart")

library(rpart)

modelo_arvore <- rpart(
  freight_value ~ price + product_weight_g + volume_cm3,
  data = treino,
  method = "anova"
)

print(modelo_arvore)

previsoes_arvore <- predict(
  modelo_arvore,
  newdata = teste
)

erros_arvore <- teste$freight_value - previsoes_arvore

MAE_arvore <- mean(abs(erros_arvore))
RMSE_arvore <- sqrt(mean(erros_arvore^2))
R2_arvore <- 1 - sum(erros_arvore^2) / SST

comparacao_modelos <- data.frame(
  Modelo = c(
    "Baseline",
    "Regressao Linear",
    "Arvore de Decisao"
  ),
  MAE = round(c(
    MAE_baseline, MAE, MAE_arvore
  ), 2),
  RMSE = round(c(
    RMSE_baseline, RMSE, RMSE_arvore
  ), 2),
  R2 = round(c(
    R2_baseline, R2, R2_arvore
  ), 4)
)

print(comparacao_modelos)

# SCRIPT 08 - ETAPA 2
# VISUALIZACAO DA ARVORE

pasta_graficos <- file.path(pasta_projeto, "resultados", "OLIST", "graficos")

dir.create(
  pasta_graficos,
  recursive = TRUE,
  showWarnings = FALSE
)

png(
  filename = file.path(
    pasta_graficos,
    "08_arvore_decisao.png"
  ),
  width = 2400,
  height = 1600,
  res = 200
)

plot(
  modelo_arvore,
  uniform = TRUE,
  margin = 0.12
)

text(
  modelo_arvore,
  use.n = TRUE,
  cex = 0.7
)

dev.off()

file.exists(
  file.path(pasta_graficos, "08_arvore_decisao.png")
)
