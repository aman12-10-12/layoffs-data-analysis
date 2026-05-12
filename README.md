# Global Tech Layoffs Analytics Pipeline

An end-to-end SQL analytics project focused on cleaning, transforming, validating, and analyzing global tech layoff data using MySQL.

This project explores layoff trends across companies, industries, countries, startup stages, and funding categories to generate meaningful business insights from raw data.

---

# Project Overview

The project follows a structured analytics engineering workflow:

1. Raw Data Ingestion  
2. Data Cleaning & Transformation  
3. Data Validation & Quality Checks  
4. Exploratory Data Analysis (EDA)  
5. Business Insights & Strategic Analysis  

The dataset contains real-world tech layoff records including:
- Company names
- Industries
- Countries
- Startup stages
- Total layoffs
- Layoff percentages
- Funding raised
- Layoff dates

---

# Dataset Source

Dataset used from Alex The Analyst SQL Project Dataset:

https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv

---

# Tech Stack

- MySQL
- SQL Window Functions
- Common Table Expressions (CTEs)
- Aggregate Functions
- Data Cleaning Techniques
- Exploratory Data Analysis (EDA)

---

# Project Structure

```text
layoffs-data-analysis/

│
├── data/
│   └── layoffs.csv
│
├── sql/
│   ├── 01_raw_data_ingestion.sql
│   ├── 02_data_cleaning.sql
│   ├── 03_data_validation.sql
│   ├── 04_exploratory_data_analysis.sql
│   └── 05_business_insights.sql
│
└── README.md

# 📊 Global Tech Layoffs Analytics Pipeline

An end-to-end SQL analytics project focused on cleaning, transforming, validating, and analyzing global tech layoff data using MySQL.

This project explores layoff trends across companies, industries, countries, startup stages, and funding categories to generate meaningful business insights from raw-world data.

---

# 🧹 Data Cleaning Tasks Performed

- Removed duplicate records
- Standardized inconsistent company and country names
- Handled NULL and blank values
- Converted text dates into DATE datatype
- Applied data constraints and integrity checks
- Populated missing industry values using self joins
- Trimmed unnecessary whitespaces
- Standardized Crypto industry naming

---

# ✅ Data Validation Checks

- Checked for duplicate records
- Checked for negative layoffs
- Checked for invalid percentage values
- Checked for future dates
- Applied constraints for data integrity

---

# 📈 Exploratory Data Analysis Performed

- Total layoffs by company
- Total layoffs by country
- Total layoffs by industry
- Yearly layoff trends
- Monthly layoff trends
- Rolling layoff totals
- Company-wise yearly rankings
- Top 5 companies by layoffs each year
- 100% workforce layoff analysis

---

# 💡 Business Insights Generated

- Industry contribution to global layoffs
- Funding vs layoffs analysis
- Startup stage impact analysis
- Year-over-Year layoff growth
- Country-wise company rankings
- Pre vs Post 2022 layoff comparison
- Average layoffs across funding categories

---

# 🛠 Key SQL Concepts Used

- `ROW_NUMBER()`
- `DENSE_RANK()`
- `LAG()`
- Window Functions
- CTEs (Common Table Expressions)
- CASE Statements
- Aggregate Functions
- Self Joins
- Date Functions
- Data Constraints

---

# ❓ Sample Business Questions Answered

- Which companies had the highest layoffs?
- Which industries were most affected?
- Did late-stage startups lay off more employees?
- Which countries experienced the highest layoffs?
- How did layoffs change over time?
- Which companies had repeated layoff events?
- What was the year-over-year growth in layoffs?

---

# 🚀 Future Improvements

- Build interactive Power BI dashboard
- Add Tableau visualizations
- Create KPI reporting dashboard
- Automate SQL pipeline
- Add stored procedures and views

> **Note:**  
> The Power BI dashboard part is currently under development and will be added in future updates.

---

# How to Run the Project

## 1️. Clone the Repository

```bash
git clone https://github.com/aman12-10-12/layoffs-data-analysis.git

# 2. mport the Dataset into MySQL
- Import the layoffs.csv file into MySQL.

# 3. Run SQL Files in Sequence
- 00_raw_data_ingestion.sql
- 01_data_cleaning.sql
- 02_data_validation.sql
- 03_exploratory_data_analysis.sql
- 04_business_insights.sql

# AUTHOR
- Aman Raj
Aspiring Data Analyst | SQL Developer | Analytics Enthusiast
