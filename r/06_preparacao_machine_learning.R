source("r/00_configuracao.R")

# SCRIPT 06 - PREPARACAO PARA MACHINE LEARNING

library(dplyr)

# Registos com caracteristicas fisicas ausentes
dados_ausentes <- dados_frete |>
  filter(
    if_any(
      c(
        product_weight_g,
        product_length_cm,
        product_height_cm,
        product_width_cm
      ),
      is.na
    )
  )

# Registos com peso igual a zero
dados_peso_zero <- dados_frete |>
  filter(product_weight_g == 0)

# Registos com frete igual a zero
dados_frete_zero <- dados_frete |>
  filter(freight_value == 0)

cat("Dados ausentes:", nrow(dados_ausentes), "\n")
cat("Peso zero:", nrow(dados_peso_zero), "\n")
cat("Frete zero:", nrow(dados_frete_zero), "\n")

print(dados_peso_zero)
print(head(dados_frete_zero, 10))

# SCRIPT 06 - PREPARACAO PARA MACHINE LEARNING
# ETAPA 2 - TRATAMENTO DOS DADOS

total_original <- nrow(dados_frete)

dados_ml <- dados_frete |>
  filter(
    !is.na(product_weight_g),
    !is.na(product_length_cm),
    !is.na(product_height_cm),
    !is.na(product_width_cm),
    !is.na(volume_cm3),

    product_weight_g > 0,

    product_length_cm > 0,
    product_height_cm > 0,
    product_width_cm > 0,

    price >= 0,
    freight_value >= 0
  )

cat("\n===== TRATAMENTO DOS DADOS =====\n")

cat("Registos originais:", total_original, "\n")
cat("Registos tratados:", nrow(dados_ml), "\n")
cat("Registos excluidos:",
    total_original - nrow(dados_ml), "\n")

cat("\n===== VALORES AUSENTES =====\n")
print(colSums(is.na(dados_ml)))

cat("\n===== FRETES IGUAIS A ZERO =====\n")
cat(
  "Fretes gratuitos:",
  sum(dados_ml$freight_value == 0),
  "\n"
)

cat("\n===== RESUMO DA BASE TRATADA =====\n")

print(summary(
  dados_ml |>
    select(
      price,
      freight_value,
      product_weight_g,
      volume_cm3
    )
))

# SCRIPT 06 - ETAPA 3
# DIVISAO ENTRE TREINO E TESTE

set.seed(42)

encomendas <- unique(dados_ml$EncomendaKey)

n_treino <- floor(length(encomendas) * 0.80)

encomendas_treino <- sample(
  encomendas,
  size = n_treino,
  replace = FALSE
)

treino <- dados_ml |>
  filter(EncomendaKey %in% encomendas_treino)

teste <- dados_ml |>
  filter(!EncomendaKey %in% encomendas_treino)

cat("\n===== DIVISAO TREINO / TESTE =====\n")

cat("Base completa:", nrow(dados_ml), "\n")
cat("Treino:", nrow(treino), "\n")
cat("Teste:", nrow(teste), "\n")

cat(
  "Percentual treino:",
  round(nrow(treino) / nrow(dados_ml) * 100, 2),
  "%\n"
)

cat(
  "Percentual teste:",
  round(nrow(teste) / nrow(dados_ml) * 100, 2),
  "%\n"
)

stopifnot(
  nrow(treino) + nrow(teste) == nrow(dados_ml)
)

encomendas_repetidas <- intersect(
  unique(treino$EncomendaKey),
  unique(teste$EncomendaKey)
)

cat(
  "Encomendas presentes nos dois conjuntos:",
  length(encomendas_repetidas),
  "\n"
)

stopifnot(length(encomendas_repetidas) == 0)

comparacao_frete <- data.frame(
  Conjunto = c("Treino", "Teste"),
  Registos = c(nrow(treino), nrow(teste)),
  Frete_Medio = c(
    mean(treino$freight_value),
    mean(teste$freight_value)
  ),
  Frete_Mediano = c(
    median(treino$freight_value),
    median(teste$freight_value)
  ),
  Frete_Maximo = c(
    max(treino$freight_value),
    max(teste$freight_value)
  )
)

cat("\n===== COMPARACAO DOS CONJUNTOS =====\n")

print(comparacao_frete)

# Guardar a base tratada utilizada no Machine Learning

pasta_tratados <- file.path(pasta_projeto, "dados", "tratados")

dir.create(
  pasta_tratados,
  recursive = TRUE,
  showWarnings = FALSE
)

saveRDS(
  dados_ml,
  file.path(pasta_tratados, "olist_dados_ml.rds")
)

write.csv(
  dados_ml,
  file.path(pasta_tratados, "olist_dados_ml.csv"),
  row.names = FALSE
)

cat("Base tratada exportada com sucesso!\n")
