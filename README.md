
# Kimia Farma Business Performance Analysis (2020–2023)

![SQL](https://img.shields.io/badge/SQL-Data%20Analysis-00549F)
![BigQuery](https://img.shields.io/badge/Google-BigQuery-4285F4)
![Looker Studio](https://img.shields.io/badge/Google-Looker%20Studio-FBBC04)
![Status](https://img.shields.io/badge/Status-Completed-success)

## 1. Project Overview

This project was developed as part of the Kimia Farma Big Data Analyst Project-Based Virtual Internship program by Rakamin Academy.

The project focuses on an end-to-end business performance analysis of Kimia Farma from 2020 to 2023, covering sales performance, profitability, geographic distribution, product performance, inventory, and customer experience.

The analysis was conducted using SQL in Google BigQuery and presented through an interactive business intelligence dashboard in Google Looker Studio.

## 2. Business Objectives

- Evaluate overall sales and profitability performance.
- Identify annual, quarterly, and monthly business trends.
- Analyze geographic performance across Indonesian provinces and cities.
- Evaluate branch and product performance.
- Identify gaps between branch ratings and transaction ratings.
- Assess discount effectiveness and negative-profit transactions.
- Explore inventory characteristics and their relationship with sales.
- Provide actionable, data-driven business recommendations.

## 3. Tools and Technologies

| Tool | Purpose |
|---|---|
| Google Cloud Platform | Cloud infrastructure |
| Google BigQuery | Data storage, processing, and analysis |
| SQL | Data validation, transformation, and exploratory analysis |
| Google Looker Studio | Interactive dashboard development |
| Visual Studio Code | SQL script development |
| GitHub | Version control and project documentation |

## 4. Dataset Overview

The project uses four datasets provided through the virtual internship program.

| Dataset | Number of Records |
|---|---:|
| kf_final_transaction | 672,458 |
| kf_inventory | 1,035,000 |
| kf_kantor_cabang | 1,725 |
| kf_product | 150 |
| **Total** | **1,709,333** |

### Analytical Dataset Coverage

- Analysis period: 2020–2023
- Transactions: 672,458
- Branches: 1,725
- Products: 150
- Provinces: 31
- Cities: 70
- Branch categories: 3
- Product categories: 8
- Final analytical variables: 40

Raw datasets are not included in this repository to protect data privacy and respect data-sharing restrictions.

## 5. Project Workflow

```mermaid
flowchart TD
    A[Data Collection] --> B[BigQuery Data Import]
    B --> C[Data Understanding]
    C --> D[Data Quality Assessment]
    D --> E[Data Cleaning and Validation]
    E --> F[Data Integration]
    F --> G[Feature Engineering]
    G --> H[Final Analytical Table]
    H --> I[Exploratory Data Analysis]
    I --> J[Interactive Dashboard]
    J --> K[Business Insights and Recommendations]
```

## 6. Data Preparation and Methodology

### 6.1 Data Quality Assessment

The initial datasets were evaluated through several data quality checks:

- Dataset structure and record counts
- Missing values
- Duplicate records
- Text consistency
- Numerical range validation
- Date range validation
- Referential integrity
- Cross-table consistency

### 6.2 Data Cleaning and Integration

The transaction, branch, product, and inventory datasets were integrated into a transaction-level analytical table.

Inventory records were aggregated by branch and product before integration to prevent row duplication caused by one-to-many relationships.

The final analytical table retained all 672,458 original transactions.

### 6.3 Feature Engineering

Additional analytical variables were developed across four dimensions:

- Financial features
- Temporal features
- Customer rating features
- Inventory features

### Financial and Analytical Metrics

| Metric | Calculation |
|---|---|
| Discount Amount | Actual Price × Discount Percentage |
| Net Sales | Actual Price × (1 − Discount Percentage) |
| Estimated COGS | Actual Price × (1 − Gross Profit Percentage) |
| Estimated Net Profit | Net Sales − Estimated COGS |
| Profit Margin | Total Estimated Net Profit / Total Net Sales |
| Average Transaction Value | Total Net Sales / Total Transactions |
| Rating Gap | Branch Rating − Transaction Rating |

Estimated net profit is calculated using an analytical assumption based on the gross profit percentage tiers provided in the project guidelines. It does not represent audited accounting net income.

### 6.4 Analytical Table Validation

| Validation Metric | Result |
|---|---:|
| Original Transactions | 672,458 |
| Final Transactions | 672,458 |
| Unique Transactions | 672,458 |
| Duplicate Transactions | 0 |
| Transaction Retention | 100% |
| Final Analytical Variables | 40 |
| Inventory Matching Coverage | 98.17% |

Unmatched inventory records were retained as missing inventory attributes rather than removing valid transactions or replacing missing stock values with zero.

## 7. Exploratory Data Analysis

The exploratory analysis covers the following business dimensions:

| Analysis | Focus |
|---|---|
| Overall Business Performance | Revenue, profit, transactions, and margin |
| Temporal Analysis | Annual, quarterly, and monthly performance |
| Geographic Analysis | Provincial and city-level performance |
| Branch Performance | Branch categories and individual branches |
| Product Performance | Product categories and portfolio segmentation |
| Customer Satisfaction | Rating distribution and rating gaps |
| Profitability Analysis | Discount performance and negative-profit transactions |
| Inventory Analysis | Stock characteristics and sales relationships |

## 8. Interactive Dashboard

### Dashboard Preview

![Kimia Farma Business Performance Dashboard](./05_Dashbord/03_Dashboard_Preview.png)

### Dashboard Access

- [Interactive Looker Studio Dashboard](https://datastudio.google.com/reporting/22a5c504-c2ea-4929-8cb0-9b24fd528157)
- [Download Dashboard PDF](./05_Dashbord/01_Kimia_Farma_Business_Performance_Dashboard.pdf)
- [Dashboard Access Documentation](./05_Dashbord/02_Dashboard_Link.txt)

### Dashboard Features

- 6 key performance indicators
- 7 business performance visualizations
- 4 interactive filter controls
- Cross-filter interactivity
- Executive summary
- Geographic profit distribution
- Customer experience analysis

### Dashboard Visualizations

| Visualization | Business Purpose |
|---|---|
| Donut Chart | Net sales contribution by branch category |
| Scatter Plot | Relationship between branch sales and profit margin |
| Horizontal Bar Chart | Top 10 provinces by net sales |
| Horizontal Bar Chart | Top 10 provinces by transactions |
| Line Chart | Annual revenue comparison |
| Table | Top 5 branches with high branch ratings and low transaction ratings |
| Geographic Map | Estimated profit distribution across Indonesia |

### Interactive Filters

- Year
- Province
- Branch Category
- Product Category

The dashboard uses Indonesian regional number formatting, where M represents billion, jt represents million, and rb represents thousand.

## 9. Key Business Results

| Key Performance Indicator | Result |
|---|---:|
| Total Net Sales | IDR 321.17 Billion |
| Estimated Net Profit | IDR 72.56 Billion |
| Total Transactions | 672,458 |
| Profit Margin | 22.59% |
| Average Transaction Value | IDR 477,608 |
| Average Transaction Rating | 4.00 / 5.00 |

### Annual Revenue Performance

| Year | Net Sales |
|---|---:|
| 2020 | IDR 80.44 Billion |
| 2021 | IDR 80.04 Billion |
| 2022 | IDR 80.58 Billion |
| 2023 | IDR 80.12 Billion |

## 10. Key Business Insights

### 10.1 Stable Annual Revenue

Annual net sales remained relatively stable throughout the analysis period, with 2022 recording the highest annual revenue of approximately IDR 80.58 billion.

### 10.2 Geographic Revenue Concentration

West Java generated approximately IDR 94.87 billion in net sales, representing around 29.5% of total revenue.

This highlights the importance of West Java as a major market within the observed branch network.

### 10.3 Balanced Branch Category Contribution

The three branch categories contributed relatively evenly to overall net sales.

| Branch Category | Sales Contribution |
|---|---:|
| Apotek | 33.9% |
| Klinik & Apotek | 33.1% |
| Klinik-Apotek-Laboratorium | 33.0% |

### 10.4 Branch Performance Variation

The relationship between branch revenue and profit margin highlights opportunities to improve both sales performance and profitability across individual branches.

Branch-level benchmarking can support the identification of relatively high-performing and underperforming branches.

### 10.5 Customer Experience Gap

The average transaction rating was 4.00, compared with an average branch rating of approximately 4.45.

Several branches with a perfect branch rating of 5.00 recorded considerably lower transaction ratings, indicating potential customer experience improvement opportunities.

### 10.6 Profitability and Discount Management

A total of 8,017 transactions generated negative estimated profit, highlighting the importance of evaluating discount policies against estimated product profitability.

### 10.7 Product Portfolio Performance

Revenue-based ABC segmentation identified 85 products contributing approximately 80% of total net sales.

This segmentation provides a basis for prioritizing product performance monitoring while considering clinical importance and customer needs.

## 11. Business Recommendations

| Priority | Recommendation |
|---|---|
| Revenue Growth | Evaluate regional growth opportunities while maintaining performance in major markets. |
| Geographic Strategy | Protect West Java's revenue contribution while exploring opportunities in other provinces. |
| Branch Optimization | Benchmark high-performing branches and investigate underperforming branches. |
| Customer Experience | Prioritize service evaluations at branches with substantial rating gaps. |
| Discount Management | Review discount policies to reduce negative estimated-profit transactions. |
| Product Strategy | Use revenue-based product segmentation to support portfolio decisions while considering clinical importance. |
| Inventory Management | Improve inventory data coverage and evaluate stock availability alongside sales demand. |

## 12. Repository Structure

```text
kimia-farma-business-performance-analysis/
│
├── 03_SQL_Scripts/
│   ├── 01_Data_Quality_Assessment/
│   ├── 02_Data_Cleaning_Transformation/
│   └── 03_Exploratory_Data_Analysis/
│
├── 05_Dashbord/
│   ├── 01_Kimia_Farma_Business_Performance_Dashboard.pdf
│   ├── 02_Dashboard_Link.txt
│   └── 03_Dashboard_Preview.png
│
└── README.md
```

### SQL Scripts

- [Data Quality Assessment](./03_SQL_Scripts/01_Data_Quality_Assessment/)
- [Data Cleaning and Transformation](./03_SQL_Scripts/02_Data_Cleaning_Transformation/)
- [Exploratory Data Analysis](./03_SQL_Scripts/03_Exploratory_Data_Analysis/)

## 13. Project Limitations

- Financial profitability is estimated using assumptions based on the provided gross profit percentage tiers.
- Estimated net profit does not account for all operating expenses, taxes, or other accounting adjustments.
- Inventory data does not contain a time dimension, limiting historical stock analysis.
- Unmatched inventory attributes are retained as missing values.
- Inventory attributes attached to transaction records should not be summed across transactions as independent stock quantities.
- Observed relationships are descriptive and do not establish causality.
- The dashboard uses Indonesian regional number formatting.
- BigQuery Sandbox tables are subject to expiration policies.

## 14. Conclusion

This project demonstrates an end-to-end business intelligence workflow, from raw data preparation and SQL-based analysis to interactive dashboard development and business recommendations.

The results provide a comprehensive overview of Kimia Farma's business performance during 2020–2023 and highlight opportunities in regional strategy, profitability management, branch optimization, product portfolio management, and customer experience.

By integrating multiple datasets and transforming raw information into actionable insights, this project demonstrates the application of data analytics and business intelligence to support data-driven decision-making.

## 15. Author

**Ully Artha Veronica Sirait**

Statistics Undergraduate — Universitas Airlangga

Data Analytics | Business Intelligence | SQL | Data Visualization

GitHub: [verronica12](https://github.com/verronica12)

---

### Acknowledgments

Kimia Farma and Rakamin Academy for providing the learning opportunity and project materials through the Big Data Analyst Project-Based Virtual Internship program.

*This project was developed for educational and professional portfolio purposes.*

---

**From zero become one by data.**
