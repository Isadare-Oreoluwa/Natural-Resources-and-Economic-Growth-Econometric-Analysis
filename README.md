# 📊 Are Natural Resources a Blessing or a Curse? An Econometric Analysis

## 📌 Overview

This project investigates the **resource curse hypothesis**: the idea that countries with greater dependence on natural resource revenues may experience slower economic growth than countries with fewer natural resources.

Using data from the World Bank's World Development Indicators (WDI) and Worldwide Governance Indicators (WGI), the study examines the relationship between natural resource rents and GDP per capita growth across **193 economies between 2000 and 2020**.

The analysis applies econometric techniques to investigate whether resource rents are associated with economic growth and whether institutional quality influences this relationship. It also examines within-country changes over time and compares the experiences of Norway, Botswana, and Venezuela.

The project demonstrates the application of cross-country econometric analysis, regression modelling, robustness testing, and institutional analysis to an important question in development economics.

---

## 📂 Dataset

The analysis uses data obtained from the World Bank's World Development Indicators and Worldwide Governance Indicators.

**Data Sources:**
- [World Development Indicators (WDI)](https://databank.worldbank.org/source/world-development-indicators)
- [Worldwide Governance Indicators (WGI)](https://databank.worldbank.org/source/worldwide-governance-indicators)

### Dataset Summary

- **Initial Sample:** 208 economies
- **Final Baseline Sample:** 193 economies
- **Period:** 2000–2020
- **Unit of Analysis:** Country-level observations
- **Data Structure:** Country-year panel data, also aggregated into country-level averages for the baseline analysis.

### Key Variables

**Dependent Variable**
- GDP per Capita Growth (%)

**Main Explanatory Variable**
- Total Natural Resource Rents (% of GDP)

**Control Variables**
- Initial GDP per Capita
- Gross Secondary School Enrolment (%)
- Gross Capital Formation (% of GDP)

**Institutional Quality Indicators**
- Control of Corruption
- Rule of Law
- Government Effectiveness

---

## 📈 Econometric Methodology

The project uses several econometric specifications to investigate the relationship between natural resource rents and economic growth.

### Analytical Models

- **Ordinary Least Squares (OLS):** Examines the relationship between resource rents and average GDP per capita growth across countries, controlling for initial income and schooling.
- **Interaction Models:** Introduces interaction terms between natural resource rents and governance indicators to test whether institutional quality moderates the relationship.
- **Country Fixed Effects:** Examines how changes in resource rents within individual countries relate to changes in economic growth over time, while controlling for country-specific characteristics.
- **Robustness Checks:** Tests whether the results change under alternative variable definitions, sample restrictions, and time periods.
- **Comparative Case Studies:** Examines Norway, Botswana, and Venezuela against the growth predicted by the baseline econometric model.

### Statistical Evaluation

The analysis includes:

- Heteroskedasticity-robust standard errors (HC1)
- t-tests and F-tests
- Joint significance tests
- 95% confidence intervals
- Country fixed-effects specifications
- Robustness and sensitivity checks

---

## 📊 Key Results

### Main Finding

The baseline regression finds no statistically significant relationship between natural resource rents and economic growth after controlling for initial income and schooling.

- **Resource Rents Coefficient:** Approximately −0.001
- **95% Confidence Interval:** −0.028 to 0.027
- **Baseline Sample:** 193 economies

### Key Insights

- The initially negative relationship between natural resource rents and economic growth disappears after controlling for initial income and schooling.
- There is no statistically significant evidence that governance quality changes the relationship between resource rents and economic growth.
- Robustness checks consistently find a small and statistically insignificant relationship in the cross-country analysis.
- Country fixed-effects models produce positive and statistically significant coefficients in most specifications, suggesting that countries tend to grow faster during periods when their resource rents are higher.
- This positive within-country relationship may reflect commodity price cycles rather than a long-term growth effect.
- Venezuela records the largest negative deviation from the growth predicted by the baseline model, while Norway performs slightly better than predicted and Botswana remains relatively close to its predicted outcome.

### Conclusion

The findings provide no evidence of an average resource curse across the 193 economies examined between 2000 and 2020. However, the results do not establish that natural resources cause higher or lower economic growth.

The study highlights the importance of distinguishing between cross-country differences and within-country changes over time when evaluating the economic effects of natural resource dependence.

---

## 🛠️ Tools & Technologies

- **R:** Data preparation, econometric modelling, statistical testing, regression analysis, and visualisation.
- **Microsoft Excel:** Data organisation, review, and supporting analysis.
- **World Bank DataBank:** Data collection from WDI and WGI.

### R Packages

- `tidyverse`
- `readxl`
- `sandwich`
- `lmtest`
- `car`
- `modelsummary`
- `patchwork`

---

## 📁 Repository Structure

```text
Natural-Resources-and-Economic-Growth-Econometric-Analysis/
│
├── Data/
│   ├── Project9_Resource_Curse_Data.xlsx
│   ├── Project_data.csv
│   └── WGI_Data.csv
│
├── Code/
│   └── project9_analysis.R
│
├── Report/
│   └── Resource_Curse_Econometric_Analysis_Report.pdf
│
└── README.md
```

---

## 🚀 Getting Started

### Clone the Repository

```bash
git clone https://github.com/Isadare-Oreoluwa/Natural-Resources-and-Economic-Growth-Econometric-Analysis.git
```

### Install Required R Packages

Open R or RStudio and run:

```r
install.packages(c(
  "tidyverse",
  "readxl",
  "sandwich",
  "lmtest",
  "car",
  "modelsummary",
  "patchwork"
))
```

### Run the Project

1. Clone or download the repository.
2. Ensure the Excel dataset and R script are in the appropriate project directories.
3. Open the R script in RStudio.
4. Set the working directory to the location of the project files, or update the file path in the script.
5. Run the script to reproduce the data preparation, econometric models, statistical tables, and figures.

---

## 📄 Report

The comprehensive research report covers:

- Introduction and Theoretical Background
- Data Sources and Variable Definitions
- Sample Construction and Data Preparation
- Baseline OLS Regression
- Governance and Interaction Models
- Robustness Checks
- Comparative Country Case Studies
- Country Fixed-Effects Analysis
- Discussion and Conclusion

📄 **View Report:** [Resource Curse Report](https://github.com/Isadare-Oreoluwa/Natural-Resources-and-Economic-Growth-Econometric-Analysis/blob/main/Resource%20Curse%20Project.docx)

---

## 💻 Code & Data

The repository contains the R script, supporting dataset, and files required to reproduce the econometric analysis.

📂 **Browse Repository:**  
https://github.com/Isadare-Oreoluwa/Natural-Resources-and-Economic-Growth-Econometric-Analysis

---

## ⚠️ Disclaimer

This project was completed for academic and research purposes as part of ECON 312 – Introduction to Econometrics.

The results represent statistical relationships observed in the dataset and should not be interpreted as proof of causation. The analysis is subject to limitations associated with data availability, variable measurement, omitted factors, and potential reverse causality.

---

## 📫 Contact

For questions, feedback, or collaboration opportunities:

- **Email:** isadare.ore@gmail.com
- **LinkedIn:** https://www.linkedin.com/in/oreoluwa-isadare
