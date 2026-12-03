source("r/00_configuracao.R")

# PROJETO BUSINESS INTELLIGENCE - OLIST
# SCRIPT 02 - AUDITORIA RELACIONAL E INTEGRIDADE
# Linguagem: R

# OBJETIVOS:

# 01. CONFIGURACAO

library(data.table)

pasta_base <- pasta_projeto

pasta_originais <- file.path(
  pasta_base, "dados", "originais"
)

pasta_resultados <- file.path(
  pasta_base, "resultados", "OLIST"
)

dir.create(
  pasta_resultados,
  recursive = TRUE,
  showWarnings = FALSE
)

# Localizar ficheiros, incluindo subpastas do ZIP
localizar_csv <- function(nome) {

  caminhos <- list.files(
    pasta_originais,
    pattern = "\\.csv$",
    full.names = TRUE,
    recursive = TRUE,
    ignore.case = TRUE
  )

  encontrados <- caminhos[
    basename(caminhos) == nome
  ]

  if (length(encontrados) != 1) {
    stop(
      "Esperado exatamente um ficheiro: ",
      nome,
      ". Encontrados: ",
      length(encontrados)
    )
  }

  encontrados
}

ler_tabela <- function(nome) {
  fread(
    localizar_csv(nome),
    encoding = "UTF-8",
    showProgress = FALSE
  )
}

# 02. IMPORTAR AS NOVE TABELAS

cat("\n===== IMPORTACAO DAS TABELAS =====\n")

clientes <- ler_tabela(
  "olist_customers_dataset.csv"
)

geo <- ler_tabela(
  "olist_geolocation_dataset.csv"
)

itens <- ler_tabela(
  "olist_order_items_dataset.csv"
)

pagamentos <- ler_tabela(
  "olist_order_payments_dataset.csv"
)

avaliacoes <- ler_tabela(
  "olist_order_reviews_dataset.csv"
)

encomendas <- ler_tabela(
  "olist_orders_dataset.csv"
)

produtos <- ler_tabela(
  "olist_products_dataset.csv"
)

vendedores <- ler_tabela(
  "olist_sellers_dataset.csv"
)

categorias <- ler_tabela(
  "product_category_name_translation.csv"
)

cat("As nove tabelas foram importadas.\n")

# 03. FUNCOES DE AUDITORIA

# Verificar unicidade de uma chave simples ou composta

# Verificar unicidade de chaves simples ou compostas
verificar_chave <- function(dt, tabela, colunas) {

  total <- nrow(dt)

  # Identificar linhas com chaves ausentes
  incompleta <- rep(FALSE, total)

  for (nome_coluna in colunas) {

    x <- dt[[nome_coluna]]

    incompleta <- incompleta | is.na(x)

    if (is.character(x)) {
      incompleta <- incompleta | trimws(x) == ""
    }
  }

  # Considerar apenas chaves completas
  validos <- dt[!incompleta]

  n_incompletas <- sum(incompleta)

  # Contar combinacoes distintas
  distintos <- uniqueN(
    validos,
    by = colunas
  )

  # Contar repeticoes
  duplicadas <- nrow(validos) - distintos

  # Verificar se a chave e valida
  chave_valida <- (
    total > 0 &&
      n_incompletas == 0 &&
      duplicadas == 0
  )

  # Devolver resultado
  data.table(
    Tabela = tabela,
    Chave = paste(colunas, collapse = " + "),
    Total_Registos = total,
    Chaves_Incompletas = n_incompletas,
    Chaves_Distintas = distintos,
    Chaves_Duplicadas = duplicadas,
    Chave_Valida = chave_valida
  )

  data.table(
    Tabela = tabela,
    Chave = paste(colunas, collapse = " + "),
    Total_Registos = total,
    Chaves_Incompletas = n_incompletas,
    Chaves_Distintas = distintos,
    Chaves_Duplicadas = duplicadas,
    Chave_Valida = chave_valida
  )
}

# Contar referencias sem correspondencia
verificar_referencia <- function(
    origem, destino,
    tabela_origem, tabela_destino,
    coluna_origem, coluna_destino) {

  valores_origem <- origem[[coluna_origem]]
  valores_destino <- destino[[coluna_destino]]

  sem_referencia <- !is.na(valores_origem) &
    !(valores_origem %in% valores_destino)

  data.table(
    Origem = tabela_origem,
    Destino = tabela_destino,
    Chave_Origem = coluna_origem,
    Chave_Destino = coluna_destino,
    Total_Origem = length(valores_origem),
    Sem_Correspondencia = sum(sem_referencia),
    Percentual_Sem_Correspondencia = round(
      100 * mean(sem_referencia),
      2
    )
  )
}

# Cardinalidade por chave
analisar_cardinalidade <- function(dt, tabela, chave) {

  contagens <- dt[
    ,
    .N,
    by = chave
  ]

  data.table(
    Tabela = tabela,
    Chave = chave,
    Valores_Distintos = nrow(contagens),
    Chaves_Repetidas = sum(contagens$N > 1),
    Max_Registos_Por_Chave = max(contagens$N),
    Media_Registos_Por_Chave = round(
      mean(contagens$N),
      2
    )
  )
}

# 04. AUDITORIA DAS CHAVES

cat("\n===== AUDITORIA DAS CHAVES =====\n")

auditoria_chaves <- rbindlist(
  list(
    verificar_chave(
      clientes, "Clientes", "customer_id"
    ),
    verificar_chave(
      encomendas, "Encomendas", "order_id"
    ),
    verificar_chave(
      produtos, "Produtos", "product_id"
    ),
    verificar_chave(
      vendedores, "Vendedores", "seller_id"
    ),
    verificar_chave(
      itens, "Itens",
      c("order_id", "order_item_id")
    ),
    verificar_chave(
      pagamentos, "Pagamentos",
      c("order_id", "payment_sequential")
    ),
    verificar_chave(
      avaliacoes, "Avaliacoes", "review_id"
    ),
    verificar_chave(
      categorias, "Categorias",
      "product_category_name"
    )
  ),
  fill = TRUE
)

print(auditoria_chaves)

fwrite(
  auditoria_chaves,
  file.path(
    pasta_resultados,
    "02_Auditoria_Chaves.csv"
  )
)

# 05. INTEGRIDADE REFERENCIAL

cat("\n===== INTEGRIDADE REFERENCIAL =====\n")

auditoria_referencias <- rbindlist(
  list(
    verificar_referencia(
      encomendas, clientes,
      "Encomendas", "Clientes",
      "customer_id", "customer_id"
    ),
    verificar_referencia(
      itens, encomendas,
      "Itens", "Encomendas",
      "order_id", "order_id"
    ),
    verificar_referencia(
      itens, produtos,
      "Itens", "Produtos",
      "product_id", "product_id"
    ),
    verificar_referencia(
      itens, vendedores,
      "Itens", "Vendedores",
      "seller_id", "seller_id"
    ),
    verificar_referencia(
      pagamentos, encomendas,
      "Pagamentos", "Encomendas",
      "order_id", "order_id"
    ),
    verificar_referencia(
      avaliacoes, encomendas,
      "Avaliacoes", "Encomendas",
      "order_id", "order_id"
    ),
    verificar_referencia(
      produtos, categorias,
      "Produtos", "Categorias",
      "product_category_name",
      "product_category_name"
    )
  ),
  fill = TRUE
)

print(auditoria_referencias)

fwrite(
  auditoria_referencias,
  file.path(
    pasta_resultados,
    "02_Integridade_Referencial.csv"
  )
)

# 06. CARDINALIDADE

cat("\n===== CARDINALIDADE =====\n")

auditoria_cardinalidade <- rbindlist(
  list(
    analisar_cardinalidade(
      clientes, "Clientes", "customer_unique_id"
    ),
    analisar_cardinalidade(
      itens, "Itens", "order_id"
    ),
    analisar_cardinalidade(
      pagamentos, "Pagamentos", "order_id"
    ),
    analisar_cardinalidade(
      avaliacoes, "Avaliacoes", "order_id"
    ),
    analisar_cardinalidade(
      geo, "Geolocalizacao",
      "geolocation_zip_code_prefix"
    )
  ),
  fill = TRUE
)

print(auditoria_cardinalidade)

fwrite(
  auditoria_cardinalidade,
  file.path(
    pasta_resultados,
    "02_Cardinalidade.csv"
  )
)

# 07. ENCOMENDAS SEM REGISTOS ASSOCIADOS

cat("\n===== ENCOMENDAS SEM ASSOCIACOES =====\n")

ids_itens <- unique(itens$order_id)
ids_pagamentos <- unique(pagamentos$order_id)
ids_avaliacoes <- unique(avaliacoes$order_id)

encomendas_auditoria <- copy(encomendas)

encomendas_auditoria[
  ,
  Tem_Itens := order_id %in% ids_itens
]

encomendas_auditoria[
  ,
  Tem_Pagamentos := order_id %in% ids_pagamentos
]

encomendas_auditoria[
  ,
  Tem_Avaliacoes := order_id %in% ids_avaliacoes
]

resumo_associacoes <- data.table(
  Indicador = c(
    "Encomendas sem itens",
    "Encomendas sem pagamentos",
    "Encomendas sem avaliacoes"
  ),
  Total = c(
    sum(!encomendas_auditoria$Tem_Itens),
    sum(!encomendas_auditoria$Tem_Pagamentos),
    sum(!encomendas_auditoria$Tem_Avaliacoes)
  )
)

print(resumo_associacoes)

fwrite(
  resumo_associacoes,
  file.path(
    pasta_resultados,
    "02_Encomendas_Sem_Associacoes.csv"
  )
)

# 08. ESTADOS E DATAS DE ENTREGA

# 08. ESTADOS E DATAS DE ENTREGA

cat("\n===== ESTADOS E DATAS =====\n")

# Funcao para identificar valores ausentes
# sem converter textos para datas

contar_ausentes <- function(x) {

  if (is.character(x)) {
    return(sum(is.na(x) | trimws(x) == ""))
  }

  sum(is.na(x))
}

# Criar copia para preservar os dados originais
encomendas_datas <- copy(encomendas)

# Auditoria por estado da encomenda
auditoria_estados <- encomendas_datas[
  ,
  .(
    Total_Encomendas = .N,

    Sem_Aprovacao = contar_ausentes(
      order_approved_at
    ),

    Sem_Entrega_Transportadora = contar_ausentes(
      order_delivered_carrier_date
    ),

    Sem_Entrega_Cliente = contar_ausentes(
      order_delivered_customer_date
    )
  ),
  by = order_status
][order(-Total_Encomendas)]

print(auditoria_estados)

fwrite(
  auditoria_estados,
  file.path(
    pasta_resultados,
    "02_Estados_Datas.csv"
  )
)

# 09. AUDITORIA DA GEOLOCALIZACAO

cat("\n===== GEOLOCALIZACAO =====\n")

geo_por_prefixo <- geo[
  ,
  .(
    Total_Registos = .N,
    Coordenadas_Distintas = uniqueN(
      .SD,
      by = c(
        "geolocation_lat",
        "geolocation_lng"
      )
    ),
    Cidades_Distintas = uniqueN(
      geolocation_city
    ),
    Estados_Distintos = uniqueN(
      geolocation_state
    )
  ),
  by = geolocation_zip_code_prefix
]

resumo_geo <- data.table(
  Total_Registos = nrow(geo),
  Linhas_Duplicadas = sum(duplicated(geo)),
  Prefixos_Distintos = uniqueN(
    geo$geolocation_zip_code_prefix
  ),
  Prefixos_Com_Multiplas_Coordenadas = sum(
    geo_por_prefixo$Coordenadas_Distintas > 1
  ),
  Prefixos_Com_Multiplas_Cidades = sum(
    geo_por_prefixo$Cidades_Distintas > 1
  ),
  Prefixos_Com_Multiplos_Estados = sum(
    geo_por_prefixo$Estados_Distintos > 1
  )
)

print(resumo_geo)

fwrite(
  resumo_geo,
  file.path(
    pasta_resultados,
    "02_Resumo_Geolocalizacao.csv"
  )
)

fwrite(
  geo_por_prefixo,
  file.path(
    pasta_resultados,
    "02_Geolocalizacao_Por_Prefixo.csv"
  )
)

# 10. RISCO DE MULTIPLICACAO NOS JOINS

cat("\n===== RISCO DE DUPLICACAO NOS JOINS =====\n")

contagem_itens <- itens[
  ,
  .(N_Itens = .N),
  by = order_id
]

contagem_pagamentos <- pagamentos[
  ,
  .(N_Pagamentos = .N),
  by = order_id
]

risco_joins <- merge(
  contagem_itens,
  contagem_pagamentos,
  by = "order_id",
  all = TRUE
)

risco_joins[
  is.na(N_Itens),
  N_Itens := 0L
]

risco_joins[
  is.na(N_Pagamentos),
  N_Pagamentos := 0L
]

risco_joins[
  ,
  Linhas_Join := as.numeric(N_Itens) *
    as.numeric(N_Pagamentos)
]

resumo_risco <- data.table(
  Encomendas_Com_Itens_E_Pagamentos = sum(
    risco_joins$N_Itens > 0 &
      risco_joins$N_Pagamentos > 0
  ),
  Encomendas_Com_Multiplos_Itens = sum(
    risco_joins$N_Itens > 1
  ),
  Encomendas_Com_Multiplos_Pagamentos = sum(
    risco_joins$N_Pagamentos > 1
  ),
  Encomendas_Com_Ambos_Multiplos = sum(
    risco_joins$N_Itens > 1 &
      risco_joins$N_Pagamentos > 1
  ),
  Linhas_Resultantes_Join_Interno = sum(
    risco_joins$Linhas_Join
  )
)

print(resumo_risco)

fwrite(
  resumo_risco,
  file.path(
    pasta_resultados,
    "02_Risco_Multiplicacao_Joins.csv"
  )
)

# 11. RESUMO FINAL

cat("\n========================================\n")
cat("      AUDITORIA RELACIONAL CONCLUIDA\n")
cat("========================================\n")

cat("\nChaves analisadas:", nrow(auditoria_chaves))
cat("\nRelacoes verificadas:", nrow(auditoria_referencias))
cat("\nCardinalidades analisadas:", nrow(auditoria_cardinalidade))

cat("\n\nRelatorios gerados em:\n")
cat(pasta_resultados, "\n")

cat("\nSCRIPT 02 CONCLUIDO!\n")
