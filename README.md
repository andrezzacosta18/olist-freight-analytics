# Olist | Freight Analytics & Machine Learning

## Project Overview

An end-to-end data analytics project focused on understanding and predicting freight costs using the Brazilian Olist e-commerce dataset.

The project combines data preparation, statistical analysis, Machine Learning and interactive Business Intelligence to support decision-making.

## Business Objectives

- Understand the relationship between product characteristics and freight costs.
- Identify product profiles through clustering.
- Evaluate the performance of different predictive models.
- Develop an interactive freight cost simulator.
- Compare estimated freight with historical data from similar products.

## Project Architecture

<img width="1672" height="941" alt="image" src="https://github.com/user-attachments/assets/946bb79e-d697-46ff-92d1-2537dd8fb399" />
This architecture shows the end-to-end workflow of the project, from data extraction and preparation to statistical analysis, machine learning and Power BI dashboard development.

## Methodology

### 1. Data Preparation

- Data extraction and transformation
- Data quality assessment
- Feature engineering
- Preparation of analytical datasets

### 2. Exploratory Data Analysis

- Descriptive statistics
- Freight distribution and cumulative frequency
- Product characteristics analysis
- Dynamic Pearson correlation

### 3. Unsupervised Learning

- K-means clustering
- Product profile analysis
- Principal Component Analysis (PCA)

### 4. Supervised Learning

Four predictive approaches were compared:

| Model | MAE | RMSE | R² |
|---|---:|---:|---:|
| Baseline | 8.60 | 15.72 | 0.0000 |
| Decision Tree | 6.70 | 11.75 | 0.4413 |
| Linear Regression | 6.74 | 11.56 | 0.4595 |
| Random Forest | 6.15 | 10.75 | 0.5322 |

Random Forest achieved the best predictive performance among the evaluated models.

### 5. Freight Simulation

An interactive simulation tool was developed by integrating the Linear Regression model trained in R into Power BI using DAX.

Users can adjust:

- Product weight (kg)
- Product volume (cm³)
- Product price (R$)

The simulator provides:

- Estimated freight costs
- Historical average for comparable products
- Difference between predicted and historical freight
- Dynamic sensitivity analysis
- Simulation summary

## Power BI Features

- DAX measures
- Field Parameters
- What-if Parameters
- Dynamic titles and subtitles
- Dynamic statistical indicators
- Bookmarks and page navigation
- Custom visualisations using Deneb and Vega-Lite
- Interactive predictive analytics

## Technologies

| Technology | Application |
|---|---|
| SQL Server | Data extraction and transformation |
| R | Statistical analysis and Machine Learning |
| Power BI | Business Intelligence and reporting |
| DAX | Analytical calculations and prediction |
| Deneb | Advanced custom visualisations |
| Vega-Lite | Visual specifications |
| Tabular Editor | Semantic model organisation |

## Limitations

The predictive models provide statistical estimates rather than actual shipping quotations. Additional variables, such as transportation distance, carrier, delivery region and logistics conditions, could improve predictive performance.

The simulator uses Linear Regression because its coefficients can be directly implemented in DAX.

## Conclusion

The main objective of this project was to explore how different analytical techniques and technologies can work together to transform data into an interactive decision-support solution.
