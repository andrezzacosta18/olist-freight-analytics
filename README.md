# Olist | Freight Analytics & Machine Learning

![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge)
![R](https://img.shields.io/badge/R-276DC3?style=for-the-badge&logo=r&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-174D44?style=for-the-badge)
![Deneb](https://img.shields.io/badge/Deneb-339D88?style=for-the-badge)
![Vega-Lite](https://img.shields.io/badge/Vega_Lite-4C78A8?style=for-the-badge)
![Tabular Editor](https://img.shields.io/badge/Tabular_Editor-555555?style=for-the-badge)
![ETL](https://img.shields.io/badge/ETL-336791?style=for-the-badge)
![Machine Learning](https://img.shields.io/badge/Machine_Learning-276DC3?style=for-the-badge)

---

## Project Overview

An end-to-end data analytics project focused on understanding
and predicting freight costs using the Brazilian Olist
e-commerce dataset.

The project combines ETL, data quality, statistical analysis,
Machine Learning and interactive Business Intelligence
to support decision-making.

The main objective was to go beyond traditional dashboards
and explore how different analytical techniques and
technologies can work together to solve a business problem.

## Dashboard & Demonstration

[![View Dashboard](https://img.shields.io/badge/View_Dashboard-PDF-174D44?style=for-the-badge)](powerbi/Olist_Freight_Analytics.pdf)

[![Watch Demo](https://img.shields.io/badge/Watch_Demo-Video-339D88?style=for-the-badge)](media/dashboard-demo.mp4)

The Power BI dashboard consists of five pages:

| Page | Purpose |
|---|---|
| Home | Project overview and navigation |
| Exploratory Analysis | Freight distribution and statistical relationships |
| Clustering & PCA | Product segmentation and dimensionality reduction |
| Predictive Models | Model comparison and prediction error analysis |
| Freight Simulation | Interactive freight cost estimation |

---

## Business Objectives

- Understand the relationship between product characteristics and freight costs.
- Identify patterns and relevant statistical relationships.
- Identify product profiles through clustering.
- Evaluate the performance of different predictive models.
- Develop an interactive freight cost simulator.
- Compare estimated freight with historical data from similar products.
- Support data-driven decision-making.

---

## Project Architecture

<img width="1672" height="941" alt="Olist Freight Analytics Project Architecture" src="https://github.com/user-attachments/assets/946bb79e-d697-46ff-92d1-2537dd8fb399" />

This architecture shows the end-to-end workflow of the project,
from data extraction and preparation to statistical analysis,
machine learning and Power BI dashboard development.

---

## Dataset

The project uses the Brazilian Olist e-commerce dataset,
which contains information about orders, products,
customers, sellers, payments and deliveries.

**Original data source:**

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The analytical dataset contains **112,624 records**.

### Main Analytical Variables

| Variable | Description | Unit |
|---|---|---|
| price | Product price | BRL |
| product_weight_g | Product weight | g |
| volume_cm3 | Product volume | cm³ |
| freight_value | Historical freight cost | BRL |

---

## Methodology

### 1. Data Extraction & ETL

- Data inventory.
- SQL Server integration.
- Data extraction and transformation.
- Relational integrity assessment.
- Data cleaning.
- Data quality assessment.
- Feature engineering.
- Preparation of analytical datasets.

SQL queries are embedded within the R scripts,
allowing direct integration with SQL Server.

### 2. Exploratory Data Analysis

- Descriptive statistics.
- Missing value analysis.
- Outlier identification.
- Freight distribution and cumulative frequency.
- Product characteristics analysis.
- Pearson and Spearman correlation.
- Dynamic Pearson correlation in Power BI.

### 3. Unsupervised Learning

- K-means clustering.
- Cluster validation.
- Silhouette analysis.
- Product profile analysis.
- Principal Component Analysis (PCA).
- Variable contribution analysis.

The results are presented in Power BI through
custom visualisations, including radar charts,
heatmaps and lollipop charts.

### 4. Supervised Learning

Six predictive approaches were evaluated:

| Model | MAE | RMSE | R² |
|---|---:|---:|---:|
| Baseline | 8.60 | 15.72 | 0.0000 |
| Decision Tree | 6.70 | 11.75 | 0.4413 |
| Linear Regression | 6.74 | 11.56 | 0.4595 |
| **Random Forest** | **6.15** | **10.75** | **0.5322** |
| Ridge | 6.72 | 11.56 | 0.4588 |
| Lasso | 6.73 | 11.56 | 0.4594 |

Random Forest achieved the best predictive performance
among the evaluated models, with the lowest MAE and RMSE
and the highest R².

The Power BI dashboard also includes actual versus
predicted values and residual analysis.

### 5. Freight Simulation

An interactive simulation tool was developed by
integrating the Linear Regression model trained
in R into Power BI using DAX.

Users can adjust:

- Product weight (kg).
- Product volume (cm³).
- Product price (R$).

The simulator provides:

- Estimated freight costs.
- Historical average for comparable products.
- Difference between predicted and historical freight.
- Dynamic sensitivity analysis.
- Simulation summary.
- Reset simulation functionality.

#### Prediction Equation

The original regression coefficients obtained in R
were implemented directly in DAX.

```text
Estimated Freight =
    12.1261763061466
    + 0.0196329001894356 × Price
    + 0.00138185903568966 × Weight (g)
    + 0.000171121966774669 × Volume (cm³)
```

Product weight is entered in kilograms and converted
to grams before the prediction is calculated.

Although Random Forest achieved better predictive
performance, Linear Regression was selected for
the interactive simulator because its coefficients
can be directly implemented in DAX, providing
a transparent and interpretable prediction.

---

## Advanced Power BI Features

- Semantic modelling.
- DAX measures.
- Field Parameters.
- What-if Parameters.
- Dynamic titles and subtitles.
- Dynamic statistical indicators.
- Interactive predictive analytics.
- Dynamic sensitivity analysis.
- Historical comparison.
- Bookmarks and page navigation.
- Reset simulation functionality.
- 11 custom visualisations using Deneb and Vega-Lite.

---

## Project Structure

```text
olist-freight-analytics/
│
├── documentation/
│   ├── methodology.md
│   ├── data_dictionary.md
│   ├── freight_simulation.md
│   └── reproducibility.md
│
├── media/
│   └── dashboard-demo.mp4
│
├── powerbi/
│   ├── dax/
│   ├── deneb/
│   └── Olist_Freight_Analytics.pdf
│
├── r/
│   └── R analytical scripts
│
├── results/
│   └── Analytical CSV outputs
│
└── README.md
```

---

## Technical Resources

| Resource | Description |
|---|---|
| [R Scripts](r/) | Data preparation, statistical analysis and Machine Learning |
| [Analytical Results](results/) | Analytical outputs generated in R |
| [DAX Measures](powerbi/dax/) | KPIs, statistical calculations and freight prediction |
| [Deneb Specifications](powerbi/deneb/) | Custom Vega-Lite JSON visualisations |
| [Dashboard PDF](powerbi/Olist_Freight_Analytics.pdf) | Complete dashboard preview |
| [Video Demonstration](media/dashboard-demo.mp4) | Interactive dashboard demonstration |

---

## Technical Documentation

- [Project Methodology](documentation/methodology.md)
- [Data Dictionary](documentation/data_dictionary.md)
- [Freight Simulation](documentation/freight_simulation.md)
- [Reproducibility Guide](documentation/reproducibility.md)

---

## Technologies

| Technology | Application |
|---|---|
| SQL Server | Data extraction and integration |
| R | Statistical analysis and Machine Learning |
| Power BI | Business Intelligence and reporting |
| DAX | Analytical calculations and prediction |
| Deneb | Advanced custom visualisations |
| Vega-Lite | Visual specifications |
| Tabular Editor | Semantic model organisation |
| Git & GitHub | Version control and documentation |

### Core Competencies

- ETL and data integration
- Data quality and validation
- Feature engineering
- Exploratory data analysis
- Statistical analysis
- Supervised and unsupervised learning
- Dimensionality reduction
- Predictive model evaluation
- Business Intelligence
- Advanced data visualisation
- Sensitivity and scenario analysis
- Technical documentation

---

## Limitations

The predictive models provide statistical estimates
rather than actual shipping quotations.

Additional variables, such as transportation distance,
carrier, delivery region and logistics conditions,
could improve predictive performance.

The comparable historical average depends on the
availability of historical records with similar
product characteristics.

Predictions outside the range of the training data
should be interpreted with caution.

Standalone Data Warehouse creation scripts are not
included in this repository. Full automated end-to-end
reproducibility has not been verified.

---

## Conclusion

The main objective of this project was to explore how
different analytical techniques and technologies can
work together to transform data into an interactive
decision-support solution.

By combining statistical analysis, Machine Learning
and Business Intelligence, the project goes beyond
descriptive analytics and explores the practical
application of predictive and prescriptive insights
through interactive scenario analysis.

---

## Author

**Andreza Silva**

Data Analyst Trainee | Data Analytics | Business Intelligence

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Andreza_Silva-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/andrezacosta-data/)

[![GitHub](https://img.shields.io/badge/GitHub-Portfolio-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/andrezzacosta18)
