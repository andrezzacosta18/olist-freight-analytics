source("r/00_configuracao.R")

# SCRIPT 03 - CONEXAO COM SQL SERVER
# Projeto: DW_OLIST

library(DBI)
library(odbc)

if (!nzchar(Sys.getenv("OLIST_SQL_SERVER"))) stop("Configure OLIST_SQL_SERVER antes de conectar.")

con <- dbConnect(
  odbc(),
  Driver = "ODBC Driver 18 for SQL Server",
  Server = Sys.getenv("OLIST_SQL_SERVER"),
  Database = "DW_OLIST",
  Trusted_Connection = "Yes",
  TrustServerCertificate = "Yes"
)

if (dbIsValid(con)) {
  print("Conexao com SQL Server realizada com sucesso!")
}

tabelas <- dbGetQuery(con, "
  SELECT
    TABLE_SCHEMA AS Esquema,
    TABLE_NAME AS Tabela
  FROM INFORMATION_SCHEMA.TABLES
  WHERE TABLE_SCHEMA IN ('dim', 'fact')
    AND TABLE_TYPE = 'BASE TABLE'
  ORDER BY TABLE_SCHEMA, TABLE_NAME
")

print(tabelas)

# 4. VALIDACAO DAS TABELAS

contagem <- dbGetQuery(con, "
    SELECT 'dim.clientes' AS Tabela, COUNT(*) AS Total
    FROM dim.clientes

    UNION ALL
    SELECT 'dim.encomendas', COUNT(*)
    FROM dim.encomendas

    UNION ALL
    SELECT 'dim.produtos', COUNT(*)
    FROM dim.produtos

    UNION ALL
    SELECT 'dim.tempo', COUNT(*)
    FROM dim.tempo

    UNION ALL
    SELECT 'dim.vendedores', COUNT(*)
    FROM dim.vendedores

    UNION ALL
    SELECT 'fact.avaliacoes', COUNT(*)
    FROM fact.avaliacoes

    UNION ALL
    SELECT 'fact.encomendas', COUNT(*)
    FROM fact.encomendas

    UNION ALL
    SELECT 'fact.pagamentos', COUNT(*)
    FROM fact.pagamentos

    UNION ALL
    SELECT 'fact.vendas', COUNT(*)
    FROM fact.vendas
")

print(contagem)
