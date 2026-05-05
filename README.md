# historical_etl_pipeline.py
Automated ETL pipeline using Python and Pandas to extract, transform, and load legacy booking data into a PostgreSQL database for BI analysis.
# 📊 Data Pipeline & SQL Analytics (Instrument Repair Shop)

This repository demonstrates Data Engineering and Advanced SQL skills, built as an extension to a custom e-commerce booking platform. It handles the extraction, transformation, and analytical reporting of booking data.

## 🚀 Key Technologies & Concepts Demonstrated
* **Python (Pandas):** Data cleaning, type casting, handling missing variables, and data transformation.
* **SQLAlchemy:** Secure database connections and bulk data loading (Chunking).
* **Advanced SQL (PostgreSQL):** 
  * Complex multi-table `JOIN`s.
  * Common Table Expressions (`CTE`s) for readable and modular logic.
  * **Window Functions:** `RANK() OVER` for performance leaderboards and `LAG()` for calculating Month-over-Month (MoM) revenue growth.
  * Stored Procedures / Functions.

## 📂 Repository Structure

### 1. `historical_etl_pipeline.py`
A robust ETL script designed to migrate legacy CSV booking data into a modern relational database. Features professional logging, `try/except` error handling, and robust data sanitization (standardizing emails, safely parsing dates, creating boolean flags).

### 2. `analytics_procedures.sql`
A PostgreSQL stored function (`generate_luthier_performance_report`) that acts as the analytical brain for the business dashboard. It calculates total repairs, revenue rankings, and safely computes MoM growth percentages for each technician.

## 💡 Example Output from SQL Procedure

Calling `SELECT * FROM generate_luthier_performance_report('2024-05-01');` yields:

| luthier_id | luthier_name  | total_repairs | monthly_revenue | revenue_rank | mom_growth_percentage |
|------------|---------------|---------------|-----------------|--------------|-----------------------|
| 102        | Mikael Niemi  | 45            | 4500.00         | 1            | 12.50                 |
| 105        | Linnea Salo   | 38            | 3800.00         | 2            | 5.25                  |
| 101        | Jari Virtanen | 12            | 1200.00         | 3            | -15.00                |
