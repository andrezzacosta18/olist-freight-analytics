# Data Dictionary

[Back to project](../README.md)

## Analytical dataset (`olist_dados_ml.csv`)

The original exported CSV contains the following ten fields. Identifiers represent warehouse keys; records correspond to sales observations, not necessarily distinct products or orders.

| Field | Role | Description / unit |
|---|---|---|
| `VendaKey` | Identifier | Sales record key |
| `EncomendaKey` | Identifier | Order key; grouping variable for holdout split |
| `ProdutoKey` | Identifier | Product key; join to product dimension |
| `price` | Predictor | Product price, BRL (R$) |
| `freight_value` | Target | Observed freight charge, BRL (R$) |
| `product_weight_g` | Predictor | Weight, grams |
| `product_length_cm` | Feature source | Length, centimetres |
| `product_height_cm` | Feature source | Height, centimetres |
| `product_width_cm` | Feature source | Width, centimetres |
| `volume_cm3` | Derived predictor | Length × height × width, cubic centimetres |

The modelling formula uses only price, weight and volume as predictors. Power BI displays weight in kg (grams divided by 1000). Identifiers are not model inputs.

## SQL Server warehouse inventory

The connection script checks `dim.clientes`, `dim.encomendas`, `dim.produtos`, `dim.tempo`, `dim.vendedores`, `fact.avaliacoes`, `fact.encomendas`, `fact.pagamentos` and `fact.vendas`. The freight analysis uses `fact.vendas` and `dim.produtos`, joined by `ProdutoKey`. Full warehouse column definitions and DDL are not included in the supplied archive.

## Model and clustering exports

| File | Fields / meaning |
|---|---|
| `09_comparacao_modelos.csv` | `Modelo`, `MAE`, `RMSE`, `R2`: baseline, linear regression, tree and Random Forest test metrics |
| `10_comparacao_ridge_lasso.csv` | Same metric fields for Ridge and Lasso |
| `09_resultados_rf_powerbi.csv` | `Frete_Real`, `Frete_Previsto`, `Erro` (actual − predicted), all BRL |
| `11_perfil_clusters.csv` | `Cluster`, `Registos`, `Percentual` (0–100), `Preco_Medio`, `Peso_Medio_g`, `Volume_Medio_cm3`, `Frete_Medio` |
| `11_validacao_clusters.csv` | Cluster counts, median and maximum price, weight and volume, median freight |
| `11_resultados_silhueta.csv` | `K`, `Silhueta`, `Destaque`: candidate count, mean silhouette and selection label |
| `11_contribuicoes_pca.csv` | Variable names and signed PC1–PC3 loadings |
| `11_participacao_pca.csv` | Variable names and PC1–PC3 squared loading contributions (0–100%) |

Cluster percentages use record counts, not counts of distinct products. PCA contributions sum to approximately 100% within each component; they are not component-level explained variance.

## Simulation inputs and outputs

| Field / measure | Unit / meaning |
|---|---|
| `Simulation Weight` | kg, converted to g for prediction |
| `Simulation Volume` | cm³ |
| `Simulation Price` | BRL |
| `Estimated Freight` | Linear-regression prediction, BRL |
| `Comparable Historical Average` | Mean observed freight for records within the proposed ±20% feature windows, BRL |
| `Freight Difference` | Predicted minus comparable observed mean, BRL |

These reporting measures are documented from the dashboard development; the final PBIX was not re-inspected to verify their deployed state.
