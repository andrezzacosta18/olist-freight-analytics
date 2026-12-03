source("r/00_configuracao.R")

# SCRIPT 05 - FATORES ASSOCIADOS AO FRETE
# Projeto: Brazilian E-Commerce - Olist
# Fonte: DW_OLIST | SQL Server
# Analise estatistica: R

# 1. CARREGAR PACOTES

library(DBI)
library(odbc)
library(dplyr)
library(dbplyr)
library(corrplot)
library(ggplot2)
library(tidyr)

# 2. DEFINIR PASTAS E VERIFICAR CONEXAO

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

# Verificar se a conexao existe e esta valida
conexao_valida <- exists("con") &&
  inherits(con, "DBIConnection") &&
  isTRUE(tryCatch(
    DBI::dbIsValid(con),
    error = function(e) FALSE
  ))

if (!conexao_valida) {

  source(file.path(
    pasta_projeto,
    "r",
    "03_conexao_sql_server.R"
  ))

}

if (!exists("con") || !DBI::dbIsValid(con)) {
  stop("Nao foi possivel estabelecer a conexao SQL Server.")
}

# 3. IMPORTAR TABELAS DO MODELO DIMENSIONAL

vendas <- tbl(
  con,
  in_schema("fact", "vendas")
) |>
  collect()

produtos <- tbl(
  con,
  in_schema("dim", "produtos")
) |>
  collect()

cat("\n===== TABELAS IMPORTADAS =====\n")

cat("Vendas:", nrow(vendas), "\n")
cat("Produtos:", nrow(produtos), "\n")

# 4. VALIDAR CHAVE E RELACIONAR TABELAS

if (anyDuplicated(produtos$ProdutoKey) > 0) {
  stop("ProdutoKey duplicada em dim.produtos.")
}

dados_frete <- vendas |>
  left_join(
    produtos,
    by = "ProdutoKey",
    relationship = "many-to-one"
  )

if (nrow(dados_frete) != nrow(vendas)) {
  stop("JOIN alterou a quantidade de registos.")
}

cat("\n===== VALIDACAO DO JOIN =====\n")

cat("Registos originais:", nrow(vendas), "\n")
cat("Registos apos JOIN:", nrow(dados_frete), "\n")

cat("JOIN validado: quantidade de linhas preservada.\n")

# 5. CRIAR VARIAVEL VOLUME

dados_frete <- dados_frete |>
  mutate(
    volume_cm3 = product_length_cm *
      product_height_cm *
      product_width_cm
  )

# 6. SELECIONAR VARIAVEIS

dados_frete <- dados_frete |>
  select(
    VendaKey,
    EncomendaKey,
    ProdutoKey,
    price,
    freight_value,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm,
    volume_cm3
  )

# 7. ANALISE INICIAL DOS DADOS

cat("\n===== DIMENSAO DOS DADOS =====\n")

cat("Registos:", nrow(dados_frete), "\n")
cat("Variaveis:", ncol(dados_frete), "\n")

cat("\n===== PRIMEIROS REGISTOS =====\n")

print(head(dados_frete))

cat("\n===== ESTRUTURA =====\n")

str(dados_frete)

cat("\n===== VALORES AUSENTES =====\n")

print(colSums(is.na(dados_frete)))

cat("\n===== RESUMO ESTATISTICO =====\n")

print(summary(
  dados_frete |>
    select(
      price,
      freight_value,
      product_weight_g,
      volume_cm3
    )
))

# 8. VERIFICAR VALORES POTENCIALMENTE PROBLEMATICOS

cat("\n===== VERIFICACAO DE QUALIDADE =====\n")

cat(
  "Peso igual a zero:",
  sum(dados_frete$product_weight_g == 0, na.rm = TRUE),
  "\n"
)

cat(
  "Frete igual a zero:",
  sum(dados_frete$freight_value == 0, na.rm = TRUE),
  "\n"
)

cat(
  "Preco negativo:",
  sum(dados_frete$price < 0, na.rm = TRUE),
  "\n"
)

cat(
  "Frete negativo:",
  sum(dados_frete$freight_value < 0, na.rm = TRUE),
  "\n"
)

# Nesta etapa nao removemos outliers.
# Apenas identificamos situacoes para investigacao.

# 9. CALCULAR CORRELACOES

variaveis <- dados_frete |>
  select(
    freight_value,
    price,
    product_weight_g,
    volume_cm3,
    product_length_cm,
    product_height_cm,
    product_width_cm
  )

# Pearson: associacao linear
cor_pearson <- cor(
  variaveis,
  use = "pairwise.complete.obs",
  method = "pearson"
)

# Spearman: associacao monotônica
cor_spearman <- cor(
  variaveis,
  use = "pairwise.complete.obs",
  method = "spearman"
)

cat("\n===== CORRELACAO DE PEARSON =====\n")
print(round(cor_pearson, 3))

cat("\n===== CORRELACAO DE SPEARMAN =====\n")
print(round(cor_spearman, 3))

# 10. COMPARAR CORRELACOES COM O FRETE

variaveis_explicativas <- setdiff(
  names(variaveis),
  "freight_value"
)

comparacao <- data.frame(
  Variavel = variaveis_explicativas,
  Pearson = as.numeric(
    cor_pearson[
      variaveis_explicativas,
      "freight_value"
    ]
  ),
  Spearman = as.numeric(
    cor_spearman[
      variaveis_explicativas,
      "freight_value"
    ]
  )
)

comparacao <- comparacao |>
  arrange(desc(abs(Pearson)))

cat("\n===== COMPARACAO COM O FRETE =====\n")

print(comparacao)

# 11. EXPORTAR RESULTADOS NUMERICOS

write.csv(
  comparacao,
  file.path(
    pasta_resultados,
    "05_correlacoes_frete.csv"
  ),
  row.names = FALSE
)

write.csv(
  round(cor_pearson, 4),
  file.path(
    pasta_resultados,
    "05_matriz_pearson.csv"
  )
)

write.csv(
  round(cor_spearman, 4),
  file.path(
    pasta_resultados,
    "05_matriz_spearman.csv"
  )
)

# 12. PREPARAR MATRIZES PARA OS GRAFICOS

nomes_variaveis <- c(
  freight_value = "Frete",
  price = "Preco",
  product_weight_g = "Peso",
  volume_cm3 = "Volume",
  product_length_cm = "Comprimento",
  product_height_cm = "Altura",
  product_width_cm = "Largura"
)

# Criar os objetos antes de gerar os graficos
pearson_plot <- cor_pearson
spearman_plot <- cor_spearman

# Substituir nomes tecnicos por nomes legiveis
colnames(pearson_plot) <- unname(
  nomes_variaveis[colnames(pearson_plot)]
)

rownames(pearson_plot) <- unname(
  nomes_variaveis[rownames(pearson_plot)]
)

colnames(spearman_plot) <- unname(
  nomes_variaveis[colnames(spearman_plot)]
)

rownames(spearman_plot) <- unname(
  nomes_variaveis[rownames(spearman_plot)]
)

# 13. GRAFICO 1 - MATRIZ DE PEARSON

graphics.off()

dir.create(
  pasta_graficos,
  recursive = TRUE,
  showWarnings = FALSE
)

arquivo_pearson <- file.path(
  pasta_graficos,
  "05_matriz_pearson_corrigida.png"
)
png(
  filename = arquivo_pearson,
  width = 2400,
  height = 2000,
  res = 250,
  bg = "white"
)

corrplot::corrplot(
  pearson_plot,
  method = "color",
  type = "upper",
  order = "original",
  col = colorRampPalette(
    c("#B94B4B", "#FFFFFF", "#339D88")
  )(200),
  tl.col = "#263238",
  tl.srt = 45,
  tl.cex = 0.9,
  addCoef.col = "#263238",
  number.cex = 0.8,
  diag = FALSE,
  title = "Correlacoes de Pearson - Olist",
  mar = c(0, 0, 3, 0)
)

dev.off()

file.info(arquivo_pearson)[, c("size", "mtime")]

shell.exec(normalizePath(arquivo_pearson))

# 14. GRAFICO 2 - MATRIZ DE SPEARMAN

png(
  filename = file.path(
    pasta_graficos,
    "05_matriz_spearman.png"
  ),
  width = 3000,
  height = 2400,
  res = 300,
  bg = "white"
)

corrplot::corrplot(
  spearman_plot,
  method = "circle",
  type = "upper",
  order = "original",
  col = colorRampPalette(
    c("#B94B4B", "#FFFFFF", "#339D88")
  )(200),
  tl.col = "#263238",
  tl.srt = 45,
  tl.cex = 0.85,
  addCoef.col = "#263238",
  number.cex = 0.75,
  diag = FALSE,
  title = "Correlacoes de Spearman - Olist",
  mar = c(0, 0, 3, 0)
)

dev.off()

# 15. GRAFICO 3 - COMPARACAO COM O FRETE

comparacao_plot <- comparacao |>
  mutate(
    Variavel = unname(
      nomes_variaveis[Variavel]
    )
  ) |>
  tidyr::pivot_longer(
    cols = c(Pearson, Spearman),
    names_to = "Metodo",
    values_to = "Correlacao"
  )

# Ordenar variaveis por correlacao absoluta de Pearson
ordem <- comparacao |>
  arrange(desc(abs(Pearson))) |>
  pull(Variavel)

ordem <- unname(nomes_variaveis[ordem])

comparacao_plot$Variavel <- factor(
  comparacao_plot$Variavel,
  levels = rev(ordem)
)

grafico_comparacao <- ggplot(
  comparacao_plot,
  aes(
    x = Correlacao,
    y = Variavel,
    fill = Metodo
  )
) +
  geom_col(
    position = position_dodge(width = 0.75),
    width = 0.65
  ) +
  geom_vline(
    xintercept = 0,
    color = "#263238",
    linewidth = 0.4
  ) +
  scale_fill_manual(
    values = c(
      Pearson = "#339D88",
      Spearman = "#245F55"
    )
  ) +
  scale_x_continuous(
    limits = c(-1, 1),
    breaks = seq(-1, 1, 0.25)
  ) +
  labs(
    title = "Fatores associados ao frete",
    subtitle = "Correlacoes de Pearson e Spearman",
    x = "Coeficiente de correlacao",
    y = NULL,
    fill = "Metodo",
    caption = "Fonte: Olist | Analise estatistica em R"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(
      face = "bold",
      color = "#263238"
    ),
    panel.grid.major.y = element_blank(),
    legend.position = "bottom",
    plot.caption = element_text(
      color = "#607D8B"
    )
  )

ggsave(
  filename = file.path(
    pasta_graficos,
    "05_comparacao_correlacoes_frete.png"
  ),
  plot = grafico_comparacao,
  width = 11,
  height = 7,
  dpi = 300,
  bg = "white"
)

print(grafico_comparacao)

# 16. CONCLUSAO DA EXECUCAO

cat("\n============================================\n")
cat("SCRIPT 05 EXECUTADO COM SUCESSO\n")
cat("============================================\n")

cat("\nResultados guardados em:\n")
cat(pasta_resultados, "\n")

cat("\nGraficos guardados em:\n")
cat(pasta_graficos, "\n")

cat("\nFicheiros gerados:\n")
cat("- 05_correlacoes_frete.csv\n")
cat("- 05_matriz_pearson.csv\n")
cat("- 05_matriz_spearman.csv\n")
cat("- 05_matriz_pearson.png\n")
cat("- 05_matriz_spearman.png\n")
cat("- 05_comparacao_correlacoes_frete.png\n")
