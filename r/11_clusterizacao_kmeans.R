source("r/00_configuracao.R")

# SCRIPT 11 - CLUSTERIZACAO K-MEANS
# PROJETO OLIST - PERFIS DE PRODUTOS

# 0. BIBLIOTECAS E CONFIGURACOES

library(dplyr)
library(ggplot2)
library(cluster)
library(tidyr)
library(ggrepel)

cores_clusters <- c(
  "#339D88",
  "#E6A23C",
  "#6478B8",
  "#D66A76",
  "#8C70B8",
  "#6499B8",
  "#8AA64B",
  "#B58A59"
)

if (!dir.exists(pasta_projeto)) {
  stop("Pasta principal do projeto nao encontrada.")
}

pasta_resultados <- file.path(
  pasta_projeto,
  "resultados",
  "OLIST"
)

pasta_graficos <- file.path(
  pasta_resultados,
  "graficos"
)

dir.create(
  pasta_graficos,
  recursive = TRUE,
  showWarnings = FALSE
)

# 1. PREPARACAO DOS DADOS

if (!exists("dados_ml")) {
  stop("Execute primeiro o Script 06 para criar dados_ml.")
}

variaveis_cluster <- c(
  "price",
  "product_weight_g",
  "volume_cm3"
)

colunas_necessarias <- c(
  variaveis_cluster,
  "freight_value"
)

if (!all(colunas_necessarias %in% names(dados_ml))) {
  stop("Existem colunas necessarias em falta em dados_ml.")
}

dados_cluster <- dados_ml[, variaveis_cluster]

if (
  anyNA(dados_cluster) ||
  any(!is.finite(as.matrix(dados_cluster)))
) {
  stop("Existem valores ausentes ou infinitos.")
}

if (
  anyNA(dados_ml$freight_value) ||
  any(!is.finite(dados_ml$freight_value))
) {
  stop("Existem valores invalidos em freight_value.")
}

if (any(sapply(dados_cluster, sd) == 0)) {
  stop("Existem variaveis com desvio-padrao igual a zero.")
}

cat("\n===== DADOS DA CLUSTERIZACAO =====\n")
cat("Registos:", nrow(dados_cluster), "\n")
cat("Variaveis:", ncol(dados_cluster), "\n")

print(summary(dados_cluster))

# 2. PADRONIZACAO DAS VARIAVEIS

dados_padronizados <- scale(dados_cluster)

cat("\n===== VERIFICACAO DA PADRONIZACAO =====\n")

cat("\nMedias:\n")
print(round(colMeans(dados_padronizados), 4))

cat("\nDesvios-padrao:\n")
print(round(
  apply(dados_padronizados, 2, sd),
  4
))

# 3. METODO DA SILHUETA

set.seed(42)

indices <- sample(
  seq_len(nrow(dados_padronizados)),
  size = min(3000, nrow(dados_padronizados))
)

amostra_cluster <- dados_padronizados[
  indices, ,
  drop = FALSE
]

distancias <- dist(amostra_cluster)

valores_k <- 2:8

silhueta_media <- numeric(length(valores_k))

set.seed(42)

for (i in seq_along(valores_k)) {

  k <- valores_k[i]

  modelo <- kmeans(
    amostra_cluster,
    centers = k,
    nstart = 20,
    iter.max = 100,
    algorithm = "Lloyd"
  )

  resultado <- silhouette(
    modelo$cluster,
    distancias
  )

  silhueta_media[i] <- mean(
    resultado[, "sil_width"]
  )
}

resultado_silhueta <- data.frame(
  K = valores_k,
  Silhueta = silhueta_media
)

melhor_k <- resultado_silhueta$K[
  which.max(resultado_silhueta$Silhueta)
]

melhor_valor <- max(resultado_silhueta$Silhueta)

cat("\n===== RESULTADO DA SILHUETA =====\n")

print(resultado_silhueta)

cat("Melhor K:", melhor_k, "\n")
cat("Silhueta media:", round(melhor_valor, 4), "\n")

# 4. GRAFICO DA SILHUETA

resultado_silhueta$Destaque <- ifelse(
  resultado_silhueta$K == melhor_k,
  "Melhor K",
  "Outros"
)

grafico_silhueta <- ggplot(
  resultado_silhueta,
  aes(x = K, y = Silhueta)
) +
  geom_line(
    color = "#339D88",
    linewidth = 1.2
  ) +
  geom_point(
    aes(color = Destaque),
    size = 4
  ) +
  geom_text(
    aes(label = sprintf("%.3f", Silhueta)),
    vjust = -1.2,
    size = 4,
    fontface = "bold",
    color = "#334155"
  ) +
  scale_color_manual(
    values = c(
      "Melhor K" = "#E6A23C",
      "Outros" = "#339D88"
    )
  ) +
  scale_x_continuous(
    breaks = valores_k
  ) +
  scale_y_continuous(
    expand = expansion(mult = c(0.1, 0.2))
  ) +
  labs(
    title = "Avaliacao do Numero de Clusters",
    subtitle = paste0(
      "Metodo da Silhueta | Melhor K = ",
      melhor_k
    ),
    x = "Numero de clusters (K)",
    y = "Silhueta media",
    caption = paste0(
      "Olist | Amostra de ",
      nrow(amostra_cluster),
      " registos"
    )
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 18,
      color = "#172B3A"
    ),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    legend.position = "none",
    plot.margin = margin(20, 25, 20, 25)
  )

print(grafico_silhueta)

ggsave(
  filename = file.path(
    pasta_graficos,
    "11_silhueta_kmeans.png"
  ),
  plot = grafico_silhueta,
  width = 11,
  height = 6,
  dpi = 300,
  bg = "white"
)

# 5. MODELO FINAL K-MEANS

set.seed(42)

modelo_kmeans <- kmeans(
  dados_padronizados,
  centers = melhor_k,
  nstart = 20,
  iter.max = 100,
  algorithm = "Lloyd"
)

dados_clusters_final <- dados_ml

dados_clusters_final$Cluster <- factor(
  modelo_kmeans$cluster
)

cat("\n===== DISTRIBUICAO DOS CLUSTERS =====\n")

print(table(dados_clusters_final$Cluster))

# 6. PERFIL DOS CLUSTERS

perfil_clusters <- dados_clusters_final |>
  group_by(Cluster) |>
  summarise(
    Registos = n(),
    Percentual = round(
      100 * n() / nrow(dados_clusters_final),
      2
    ),
    Preco_Medio = round(mean(price), 2),
    Peso_Medio_g = round(mean(product_weight_g), 2),
    Volume_Medio_cm3 = round(mean(volume_cm3), 2),
    Frete_Medio = round(mean(freight_value), 2),
    .groups = "drop"
  )

cat("\n===== PERFIL DOS CLUSTERS =====\n")

print(perfil_clusters, width = Inf)

# 7. VALIDACAO DOS PERFIS

validacao_clusters <- dados_clusters_final |>
  group_by(Cluster) |>
  summarise(
    Registos = n(),
    Preco_Mediano = round(median(price), 2),
    Preco_Maximo = round(max(price), 2),
    Peso_Mediano = round(median(product_weight_g), 2),
    Peso_Maximo = round(max(product_weight_g), 2),
    Volume_Mediano = round(median(volume_cm3), 2),
    Volume_Maximo = round(max(volume_cm3), 2),
    Frete_Mediano = round(median(freight_value), 2),
    .groups = "drop"
  )

cat("\n===== VALIDACAO DOS CLUSTERS =====\n")

print(validacao_clusters, width = Inf)

# 8. ANALISE PCA

modelo_pca <- prcomp(
  dados_padronizados,
  center = FALSE,
  scale. = FALSE
)

variancia <- 100 * modelo_pca$sdev^2 /
  sum(modelo_pca$sdev^2)

cat("\n===== VARIANCIA EXPLICADA =====\n")

print(round(variancia, 2))

contribuicoes_pca <- round(
  modelo_pca$rotation,
  4
)

cat("\n===== COMPONENTES PCA =====\n")

print(contribuicoes_pca)

participacao_pca <- round(
  100 * modelo_pca$rotation^2,
  2
)

cat("\n===== PARTICIPACAO DAS VARIAVEIS (%) =====\n")

print(participacao_pca)

# 9. PREPARAR DADOS PARA O GRAFICO PCA

dados_pca <- data.frame(
  PC1 = modelo_pca$x[, 1],
  PC2 = modelo_pca$x[, 2],
  Cluster = dados_clusters_final$Cluster
)

set.seed(42)

indices_grafico <- sample(
  seq_len(nrow(dados_pca)),
  size = min(15000, nrow(dados_pca))
)

dados_pca_grafico <- dados_pca[
  indices_grafico, ,
  drop = FALSE
]

centros_pca <- aggregate(
  cbind(PC1, PC2) ~ Cluster,
  data = dados_pca,
  FUN = mean
)

cat("\n===== CENTROIDES NO PCA =====\n")

print(centros_pca)

# 10. GRAFICO PCA CORRIGIDO

cores_ativas <- setNames(
  rep(
    cores_clusters,
    length.out = melhor_k
  ),
  as.character(seq_len(melhor_k))
)

grafico_pca <- ggplot(
  dados_pca_grafico,
  aes(
    x = PC1,
    y = PC2,
    color = Cluster
  )
) +
  geom_point(
    alpha = 0.35,
    size = 0.8
  ) +
  geom_point(
    data = centros_pca,
    aes(x = PC1, y = PC2),
    inherit.aes = FALSE,
    shape = 4,
    size = 5,
    stroke = 1.8,
    color = "#172B3A"
  ) +
  ggrepel::geom_text_repel(
    data = centros_pca,
    aes(
      x = PC1,
      y = PC2,
      label = paste("Cluster", Cluster)
    ),
    inherit.aes = FALSE,
    size = 4.5,
    fontface = "bold",
    color = "#172B3A",
    box.padding = 0.8,
    point.padding = 0.5,
    max.overlaps = Inf,
    seed = 42
  ) +
  scale_color_manual(
    values = cores_ativas
  ) +
  labs(
    title = "Segmentacao de Produtos - Olist",
    subtitle = paste0(
      "K-Means com ",
      melhor_k,
      " clusters | Visualizacao por PCA"
    ),
    x = paste0(
      "Componente Principal 1 (",
      round(variancia[1], 1),
      "%)"
    ),
    y = paste0(
      "Componente Principal 2 (",
      round(variancia[2], 1),
      "%)"
    ),
    color = "Clusters",
    caption = paste0(
      "Amostra visual: ",
      nrow(dados_pca_grafico),
      " registos | Centroides calculados com todos os dados"
    )
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 18,
      color = "#172B3A"
    ),
    plot.subtitle = element_text(
      color = "#64748B",
      margin = margin(b = 15)
    ),
    axis.title = element_text(
      face = "bold",
      color = "#334155"
    ),
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    plot.margin = margin(25, 35, 25, 35)
  )

print(grafico_pca)

ggsave(
  filename = file.path(
    pasta_graficos,
    "11_clusters_pca.png"
  ),
  plot = grafico_pca,
  width = 13,
  height = 8,
  dpi = 300,
  bg = "white"
)

# 11. GRAFICO FINAL - COMPARACAO DOS CLUSTERS

dados_comparacao <- perfil_clusters |>
  mutate(
    Peso_Medio_kg = Peso_Medio_g / 1000,
    Volume_Medio_mil_cm3 = Volume_Medio_cm3 / 1000
  ) |>
  select(
    Cluster,
    Preco_Medio,
    Peso_Medio_kg,
    Volume_Medio_mil_cm3,
    Frete_Medio
  ) |>
  tidyr::pivot_longer(
    cols = -Cluster,
    names_to = "Indicador",
    values_to = "Valor"
  )

dados_comparacao$Indicador <- factor(
  dados_comparacao$Indicador,
  levels = c(
    "Preco_Medio",
    "Peso_Medio_kg",
    "Volume_Medio_mil_cm3",
    "Frete_Medio"
  ),
  labels = c(
    "Preco medio (R$)",
    "Peso medio (kg)",
    "Volume medio (mil cm3)",
    "Frete medio (R$)"
  )
)

dados_comparacao$Rotulo <- ifelse(
  dados_comparacao$Indicador %in% c(
    "Preco medio (R$)",
    "Frete medio (R$)"
  ),
  paste0(
    "R$ ",
    format(
      round(dados_comparacao$Valor, 2),
      decimal.mark = ",",
      nsmall = 2,
      trim = TRUE
    )
  ),
  format(
    round(dados_comparacao$Valor, 2),
    decimal.mark = ",",
    nsmall = 2,
    trim = TRUE
  )
)

grafico_comparacao <- ggplot(
  dados_comparacao,
  aes(
    x = Cluster,
    y = Valor,
    fill = Cluster
  )
) +
  geom_col(
    width = 0.58
  ) +
  geom_text(
    aes(label = Rotulo),
    vjust = -0.5,
    size = 3.8,
    fontface = "bold",
    color = "#172B3A"
  ) +
  facet_wrap(
    ~ Indicador,
    scales = "free_y",
    ncol = 2
  ) +
  scale_fill_manual(
    values = cores_ativas
  ) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.22))
  ) +
  labs(
    title = "Comparacao dos Perfis de Produtos - Olist",
    subtitle = paste0(
      "K-Means | ",
      melhor_k,
      " clusters | Indicadores medios"
    ),
    x = "Cluster",
    y = NULL,
    caption = paste0(
      "Base: ",
      nrow(dados_clusters_final),
      " registos | Fonte: DW_OLIST"
    )
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      face = "bold",
      size = 19,
      color = "#172B3A"
    ),
    plot.subtitle = element_text(
      size = 11,
      color = "#64748B",
      margin = margin(b = 20)
    ),
    strip.text = element_text(
      face = "bold",
      size = 12,
      color = "#172B3A"
    ),
    axis.text.x = element_text(
      size = 11,
      face = "bold"
    ),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),
    panel.grid = element_blank(),
    legend.position = "none",
    panel.spacing = grid::unit(2, "lines"),
    plot.caption = element_text(
      color = "#64748B",
      size = 9,
      margin = margin(t = 15)
    ),
    plot.margin = margin(25, 30, 20, 25)
  )

print(grafico_comparacao)

ggsave(
  filename = file.path(
    pasta_graficos,
    "11_comparacao_final_clusters.png"
  ),
  plot = grafico_comparacao,
  width = 14,
  height = 9,
  dpi = 300,
  bg = "white"
)

# 12. EXPORTAR RESULTADOS

write.csv(
  perfil_clusters,
  file.path(
    pasta_resultados,
    "11_perfil_clusters.csv"
  ),
  row.names = FALSE
)

write.csv(
  validacao_clusters,
  file.path(
    pasta_resultados,
    "11_validacao_clusters.csv"
  ),
  row.names = FALSE
)

write.csv(
  resultado_silhueta,
  file.path(
    pasta_resultados,
    "11_resultados_silhueta.csv"
  ),
  row.names = FALSE
)

write.csv(
  contribuicoes_pca,
  file.path(
    pasta_resultados,
    "11_contribuicoes_pca.csv"
  )
)

write.csv(
  participacao_pca,
  file.path(
    pasta_resultados,
    "11_participacao_pca.csv"
  )
)

saveRDS(
  modelo_kmeans,
  file.path(
    pasta_resultados,
    "11_modelo_kmeans.rds"
  )
)

saveRDS(
  dados_clusters_final,
  file.path(
    pasta_resultados,
    "11_dados_clusters.rds"
  )
)

# 13. RESUMO FINAL

cat("\n============================================\n")
cat("SCRIPT 11 - CLUSTERIZACAO FINALIZADA\n")
cat("============================================\n")

cat(
  "Registos:",
  nrow(dados_clusters_final),
  "\n"
)

cat(
  "Numero de clusters:",
  melhor_k,
  "\n"
)

cat(
  "Silhueta media na amostra:",
  round(melhor_valor, 4),
  "\n"
)

cat(
  "Variancia explicada PC1 + PC2:",
  round(sum(variancia[1:2]), 2),
  "%\n"
)

cat("\n===== PERFIL FINAL DOS CLUSTERS =====\n")

print(perfil_clusters, width = Inf)

cat("\n===== FICHEIROS GERADOS =====\n")

ficheiros_gerados <- list.files(
  pasta_resultados,
  recursive = TRUE,
  pattern = "^11_",
  full.names = TRUE
)

print(ficheiros_gerados)

cat(
  "\nTotal de ficheiros:",
  length(ficheiros_gerados),
  "\n"
)

cat("\nPROCESSO CONCLUIDO!\n")
