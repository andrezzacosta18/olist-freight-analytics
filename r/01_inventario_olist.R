source("r/00_configuracao.R")

# PROJETO BUSINESS INTELLIGENCE - OLIST
# SCRIPT 01 - INVENTARIO E DIAGNOSTICO INICIAL
# Linguagem: R

# OBJETIVOS:

# 01. CONFIGURACAO INICIAL

library(data.table)

# Caminho principal do projeto
pasta_base <- pasta_projeto

# ZIP localizado diretamente em dados
pasta_zip <- file.path(
  pasta_base, "dados", "olist.zip"
)

# Diretorios de trabalho
pasta_originais <- file.path(
  pasta_base, "dados", "originais"
)

pasta_tratados <- file.path(
  pasta_base, "dados", "tratados"
)

pasta_finais <- file.path(
  pasta_base, "dados", "finais"
)

pasta_resultados <- file.path(
  pasta_base, "resultados", "OLIST"
)

# Criar diretorios
pastas <- c(
  pasta_originais,
  pasta_tratados,
  pasta_finais,
  pasta_resultados
)

for (pasta in pastas) {
  dir.create(
    pasta,
    recursive = TRUE,
    showWarnings = FALSE
  )
}

# 02. VERIFICACAO DO AMBIENTE

cat("\n========================================\n")
cat("       PROJETO BI - OLIST\n")
cat("========================================\n")

cat("\nPasta principal:\n", pasta_base, "\n")

if (file.exists(pasta_zip)) {
  cat("
ZIP encontrado.
")
} else {
  cat("
ZIP nao encontrado; utilizarei os CSV ja extraidos.
")
}

# 03. EXTRACAO DOS DADOS

cat("\n===== EXTRACAO DOS CSV =====\n")

if (file.exists(pasta_zip)) {
  unzip(zipfile = pasta_zip, exdir = pasta_originais)
}

ficheiros <- list.files(
  path = pasta_originais,
  pattern = "\\.csv$",
  recursive = TRUE,
  full.names = TRUE,
  ignore.case = TRUE
)

ficheiros_esperados <- c(
  "olist_customers_dataset.csv",
  "olist_geolocation_dataset.csv",
  "olist_order_items_dataset.csv",
  "olist_order_payments_dataset.csv",
  "olist_order_reviews_dataset.csv",
  "olist_orders_dataset.csv",
  "olist_products_dataset.csv",
  "olist_sellers_dataset.csv",
  "product_category_name_translation.csv"
)

# Considerar apenas os nove CSV esperados
ficheiros <- ficheiros[
  basename(ficheiros) %in% ficheiros_esperados
]

# Verificar ficheiros em falta
faltantes <- setdiff(
  ficheiros_esperados,
  basename(ficheiros)
)

if (length(faltantes) > 0) {
  stop(
    "Ficheiros em falta: ",
    paste(faltantes, collapse = ", ")
  )
}

if (anyDuplicated(basename(ficheiros))) {
  stop("Existem CSV duplicados em subpastas.")
}

cat(
  "\nFicheiros encontrados:",
  length(ficheiros), "\n"
)

print(basename(ficheiros))

# 04. CRIAR ESTRUTURAS DOS RELATORIOS

inventario_tabelas <- data.table()
inventario_colunas <- data.table()
inventario_qualidade <- data.table()
inventario_identificadores <- data.table()

# 05. ANALISE DE CADA TABELA

for (ficheiro in ficheiros) {

  nome_tabela <- basename(ficheiro)

  cat("\n----------------------------------------\n")
  cat("Tabela:", nome_tabela, "\n")

  # Importar ficheiro CSV
  dados <- fread(
    ficheiro,
    encoding = "UTF-8",
    showProgress = FALSE
  )

  total_registos <- nrow(dados)
  total_colunas <- ncol(dados)

  # Duplicados de linhas completas
  total_duplicados <- sum(duplicated(dados))

  # ----------------------------------------------------------
  # 05.1 INVENTARIO DAS TABELAS
  # ----------------------------------------------------------

  inventario_tabelas <- rbind(
    inventario_tabelas,
    data.table(
      Tabela = nome_tabela,
      Registos = total_registos,
      Colunas = total_colunas,
      Duplicados_Linha = total_duplicados,
      Tamanho_MB = round(
        file.info(ficheiro)$size / 1024^2,
        2
      )
    )
  )

  cat("Registos:", total_registos, "\n")
  cat("Colunas:", total_colunas, "\n")
  cat("Linhas duplicadas:", total_duplicados, "\n")

  # ----------------------------------------------------------
  # 05.2 ANALISE DE CADA COLUNA
  # ----------------------------------------------------------

  for (variavel in names(dados)) {

    coluna <- dados[[variavel]]

    # Tipo de dados
    tipo <- paste(
      class(coluna),
      collapse = "/"
    )

    # Valores ausentes e textos vazios
    ausentes <- if (is.character(coluna)) {
      sum(is.na(coluna) | trimws(coluna) == "")
    } else {
      sum(is.na(coluna))
    }

    # Quantidade de valores distintos
    distintos <- uniqueN(coluna)

    # Percentagem de ausentes
    percentual_ausentes <- if (total_registos > 0) {
      round(
        100 * ausentes / total_registos,
        2
      )
    } else {
      NA_real_
    }

    # Identificar nomes de colunas com ID
    possivel_id <- grepl(
      "(^id$|_id$|^id_|_id_)",
      variavel,
      ignore.case = TRUE
    )

    # --------------------------------------------------------
    # INVENTARIO DAS COLUNAS
    # --------------------------------------------------------

    inventario_colunas <- rbind(
      inventario_colunas,
      data.table(
        Tabela = nome_tabela,
        Variavel = variavel,
        Tipo = tipo,
        Valores_Distintos = distintos,
        Possivel_ID = possivel_id
      )
    )

    # --------------------------------------------------------
    # QUALIDADE DOS DADOS
    # --------------------------------------------------------

    inventario_qualidade <- rbind(
      inventario_qualidade,
      data.table(
        Tabela = nome_tabela,
        Variavel = variavel,
        Total_Registos = total_registos,
        Valores_Ausentes = ausentes,
        Percentual_Ausentes = percentual_ausentes,
        Valores_Distintos = distintos,
        Variavel_Constante = distintos <= 1
      )
    )

    # --------------------------------------------------------
    # ANALISE DOS IDENTIFICADORES
    # --------------------------------------------------------

    if (possivel_id) {

      # Excluir valores ausentes
      valores_validos <- coluna[!is.na(coluna)]

      if (is.character(valores_validos)) {
        valores_validos <- valores_validos[
          trimws(valores_validos) != ""
        ]
      }

      total_validos <- length(valores_validos)

      distintos_validos <- uniqueN(
        valores_validos
      )

      taxa_unicidade <- if (total_validos > 0) {
        round(
          100 * distintos_validos / total_validos,
          2
        )
      } else {
        NA_real_
      }

      # Chave primaria candidata:
      # sem ausentes e sem repeticoes
      chave_candidata <- (
        total_registos > 0 &&
          total_validos == total_registos &&
          distintos_validos == total_registos
      )

      inventario_identificadores <- rbind(
        inventario_identificadores,
        data.table(
          Tabela = nome_tabela,
          Variavel = variavel,
          Total_Registos = total_registos,
          Valores_Validos = total_validos,
          Valores_Distintos = distintos_validos,
          Taxa_Unicidade = taxa_unicidade,
          Candidato_Chave_Primaria = chave_candidata
        )
      )
    }
  }

  rm(dados)
  gc(verbose = FALSE)
}

# 06. ORGANIZAR OS RESULTADOS

setorder(
  inventario_tabelas,
  Tabela
)

setorder(
  inventario_colunas,
  Tabela,
  Variavel
)

setorder(
  inventario_qualidade,
  Tabela,
  -Percentual_Ausentes
)

setorder(
  inventario_identificadores,
  Tabela,
  -Taxa_Unicidade
)

# 07. EXPORTAR RELATORIOS CSV

fwrite(
  inventario_tabelas,
  file.path(
    pasta_resultados,
    "01_Inventario_Tabelas.csv"
  )
)

fwrite(
  inventario_colunas,
  file.path(
    pasta_resultados,
    "01_Inventario_Colunas.csv"
  )
)

fwrite(
  inventario_qualidade,
  file.path(
    pasta_resultados,
    "01_Qualidade_Inicial.csv"
  )
)

fwrite(
  inventario_identificadores,
  file.path(
    pasta_resultados,
    "01_Identificadores_Candidatos.csv"
  )
)

# 08. RESUMO FINAL

cat("\n========================================\n")
cat("        RESULTADO DO INVENTARIO\n")
cat("========================================\n")

cat(
  "\nTotal de tabelas:",
  nrow(inventario_tabelas)
)

cat(
  "\nTotal de registos:",
  format(
    sum(inventario_tabelas$Registos),
    big.mark = ".",
    decimal.mark = ",",
    scientific = FALSE
  )
)

cat(
  "\nTotal de colunas analisadas:",
  nrow(inventario_colunas)
)

cat(
  "\nLinhas duplicadas:",
  sum(inventario_tabelas$Duplicados_Linha)
)

cat(
  "\nColunas com valores ausentes:",
  sum(inventario_qualidade$Valores_Ausentes > 0)
)

cat(
  "\nIdentificadores analisados:",
  nrow(inventario_identificadores)
)

cat(
  "\nChaves primarias candidatas:",
  sum(
    inventario_identificadores$Candidato_Chave_Primaria
  ),
  "\n"
)

cat("\n===== INVENTARIO POR TABELA =====\n")
print(inventario_tabelas)

cat("\n===== IDENTIFICADORES =====\n")
print(inventario_identificadores)

cat("\n===== RELATORIOS GERADOS =====\n")
print(list.files(pasta_resultados))

cat("\nLocal dos resultados:\n")
cat(pasta_resultados, "\n")

cat("\nSCRIPT 01 CONCLUIDO COM SUCESSO!\n")
