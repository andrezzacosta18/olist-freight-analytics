# Project Methodology

[Back to project](../README.md)

## Objective and scope

Understand the association between product characteristics and freight charges, identify product profiles and estimate freight at sales-record level using the Brazilian Olist e-commerce dataset. The report supports exploration and scenario analysis, not carrier quotations.

## Data ingestion and quality

Scripts 01–02 inventory nine source CSV files and audit candidate identifiers, missing values, key uniqueness, cardinality, referential integrity and the risk of row multiplication in joins. Script 03 connects to the existing SQL Server warehouse `DW_OLIST` through DBI and ODBC and checks dimension and fact table counts. SQL queries are embedded in R; standalone warehouse creation scripts are not included.

Scripts 04–05 retrieve `fact.vendas` and `dim.produtos`, check product-key uniqueness and join on `ProdutoKey`. Descriptive statistics, percentiles, missing values, outliers and Pearson/Spearman correlations are examined. Product volume is length × width × height in cm³.

## Machine learning preparation

Script 06 excludes missing physical measurements and non-positive weights or dimensions, and requires non-negative prices and freight. Zero freight is retained. The cleaned clustering population contains 112,624 records. With seed 42, approximately 80% of distinct orders are sampled for training; remaining orders form the test set. The script checks that no order occurs in both sets. This prevents the same order crossing the holdout boundary.

## Exploratory results

| Attribute | Pearson r with freight | Spearman rho |
|---|---:|---:|
| Weight | 0.6104 | 0.4466 |
| Volume | 0.5873 | 0.3686 |
| Price | 0.4142 | 0.4342 |

These are associations from the exported analysis, not causal effects.

## Predictive modelling

Scripts 07–10 use price, weight in grams and volume in cm³ to predict `freight_value`. Baseline predicts the training mean. Linear regression uses `lm`; the decision tree uses `rpart` with ANOVA splitting; Random Forest uses `randomForest` with 100 trees when trained anew (the script can also load a cached model). Ridge and Lasso use `cv.glmnet`, five folds, standardisation and `lambda.min`. The Ridge/Lasso folds are not explicitly grouped by order.

| Approach | MAE (R$) | RMSE (R$) | Test R² |
|---|---:|---:|---:|
| Baseline | 8.60 | 15.72 | 0.0000 |
| Linear Regression | 6.74 | 11.56 | 0.4595 |
| Decision Tree | 6.70 | 11.75 | 0.4413 |
| Random Forest | 6.15 | 10.75 | 0.5322 |
| Ridge | 6.72 | 11.56 | 0.4588 |
| Lasso | 6.73 | 11.56 | 0.4594 |

Source: exported `09_comparacao_modelos.csv` and `10_comparacao_ridge_lasso.csv`. Random Forest performs best on the reported holdout metrics. MAE and RMSE measure absolute and quadratic prediction error respectively; R² is computed as 1 − SSE/SST on test data. Residuals are actual minus predicted.

## Clustering and PCA

Script 11 standardises price, weight and volume. K-means evaluates K=2–8 using average silhouette on a sample of up to 3,000 records, selecting K=3 (0.7127). The final fit uses all cleaned records, 20 starts and a maximum of 100 iterations. Freight is not a clustering feature; it is used for profiling.

| Cluster | Records | Share | Mean price (R$) | Mean weight (kg) | Mean volume (cm³) | Mean freight (R$) |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 101581 | 90.19% | 94.26 | 1.14968 | 9808.49 | 17.45 |
| 2 | 1538 | 1.37% | 1238.09 | 5.46547 | 32659.10 | 45.25 |
| 3 | 9505 | 8.44% | 221.88 | 11.63838 | 70506.44 | 43.09 |

PCA is fitted to the already standardised features. The dashboard heatmap uses squared loadings × 100, i.e. variable contributions to each component, not the percentage of total variance explained by each component.

## Reporting and reproducibility

Power BI presents exploratory analysis, cluster profiles, PCA contributions, predictive model comparison and an interactive linear-regression simulator. Deneb/Vega-Lite provide custom visuals. See [simulation](freight_simulation.md) and [data dictionary](data_dictionary.md).

To reproduce, configure the project root and SQL Server connection, provide the nine original CSVs and an existing compatible `DW_OLIST` warehouse, and run scripts 00–11 in order in the same R session. Scripts depend on objects created in earlier steps. Check that the configuration's `source()` paths match the repository's script folder (`r/` if using the prepared publication package). Required R packages include data.table, DBI, odbc, dplyr, dbplyr, corrplot, ggplot2, tidyr, rpart, randomForest, glmnet, cluster and ggrepel. Warehouse DDL and loading logic are not supplied separately; complete reproduction from raw CSV alone is therefore not guaranteed. The original source and exported metrics were reviewed statically, not rerun.

## Limitations

The models omit shipping distance, carrier and other logistics variables. The holdout is by order rather than time or unseen product. Clustering is descriptive and highly imbalanced. Predictions outside the training domain require caution. The linear model is used for the simulator for its transparent DAX implementation, not because it outperformed Random Forest.
