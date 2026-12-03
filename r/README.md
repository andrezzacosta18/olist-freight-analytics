# R analysis

Run from the repository root in an R session. Scripts retain the original Portuguese names and comments.

## Requirements

R 4.1+ and packages: `data.table`, `DBI`, `odbc`, `dplyr`, `dbplyr`, `corrplot`, `ggplot2`, `tidyr`, `rpart`, `randomForest`, `glmnet`, `cluster`, `ggrepel`.

Place the original Olist CSV files in `dados/originais/`. Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Scripts 03–05 require the existing SQL Server `DW_OLIST` database with the original `dim` and `fact` tables. Install ODBC Driver 18 and configure `OLIST_SQL_SERVER` in your local environment. The original connection uses Windows integrated authentication and trusts the server certificate (local development only; configure certificate validation for production). No database creation script is included.

Run scripts 00–11 in order within the same R session, because later scripts depend on objects produced earlier. Generated output is written to `dados/tratados/` and `resultados/OLIST/`. Raw data, trained models and IDE histories are excluded.

The scripts were reviewed statically and adapted for repository-relative paths; execution against SQL Server was not tested.
