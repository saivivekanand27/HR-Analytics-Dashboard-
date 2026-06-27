# HR Analytics Project: Employee Attrition & Compensation Analysis

This project is an end-to-end HR Analytics solution designed to clean, analyze, and visualize workforce data. It demonstrates a complete data analytics pipeline using SQL (data loading, cleaning, and querying), Excel (exploratory analysis, formula setup, and validation), and Power BI (star-schema modeling, DAX measures, and interactive reporting).

---

## 🏗️ Project Architecture

```
┌─────────────────────────────────┐
│     Relational SQL Database     │ (Schema & 50 Sample Records)
└────────────────┬────────────────┘
                 │ SQL Query Extraction
                 ▼
┌─────────────────────────────────┐
│         Flat CSV Export         │ (Intermediate cleaning & validation)
└────────────────┬────────────────┘
                 │ Data import & model link
                 ▼
┌─────────────────────────────────┐
│     Power BI Desktop Model      │ (Star-schema, DAX, Interactive Dashboard)
└─────────────────────────────────┘
```

---

## 📂 Repository Structure

The files in this project are organized as follows:

*   **Phase 1: SQL Schema & Data** ➔ [phase1_schema_and_data.sql](file:///c:/sales/hr-analytics/phase1_schema_and_data.sql) — SQL table creation script and 50 realistic employee records across 5 departments.
*   **Phase 2: SQL Analytical Queries** ➔ [phase2_analytical_queries.sql](file:///c:/sales/hr-analytics/phase2_analytical_queries.sql) — 8 advanced analytical queries covering attrition rate, salary ranges, headcount growth, at-risk employees, and YoY changes.
*   **Phase 3: Excel Data Preparation**
    *   Flat Export Data: [hr_data_export.csv](file:///c:/sales/hr-analytics/hr_data_export.csv) — Cleansed flat CSV file containing all seeded records.
    *   Formulas Manual: [phase3_excel_formulas.md](file:///c:/sales/hr-analytics/phase3_excel_formulas.md) — Documentation for calculated columns (`DATEDIF`, `IFS`), pivot tables, and conditional formatting rules.
*   **Phase 4: Power BI Dashboard** ➔ [phase4_powerbi_dashboard.md](file:///c:/sales/hr-analytics/phase4_powerbi_dashboard.md) — 3-page interactive dashboard blueprint, detailing imports, relationship models, visualization layout, and DAX calculations.
*   **Phase 5: Insights & Write-up** ➔ [phase5_insights_writeup.md](file:///c:/sales/hr-analytics/phase5_insights_writeup.md) — Executive summary business report, recommendations for retention, social media posting templates, and resume statements.
*   **Runner Script** ➔ [run_local.py](file:///c:/sales/hr-analytics/run_local.py) — Python script to test and verify the SQL queries on an in-memory SQLite database locally.
*   **Query Results** ➔ [query_results_output.txt](file:///c:/sales/hr-analytics/query_results_output.txt) — Direct output of the validated SQL queries.

---

## 🚀 How to Run the Project

### 1. Run the SQL Queries Locally (In-Memory Database)
To test and view the results of all 8 analytical queries in your console immediately, run the python validation script:
```powershell
python c:\sales\hr-analytics\run_local.py
```

### 2. Set Up a Relational Database
1. Open your database management tool (e.g., pgAdmin for PostgreSQL or MySQL Workbench).
2. Execute the commands in [phase1_schema_and_data.sql](file:///c:/sales/hr-analytics/phase1_schema_and_data.sql) to create the schema and load the data.
3. Open [phase2_analytical_queries.sql](file:///c:/sales/hr-analytics/phase2_analytical_queries.sql) to execute and test queries against your database engine.

### 3. Build the Excel Analytics Sheet
1. Import [hr_data_export.csv](file:///c:/sales/hr-analytics/hr_data_export.csv) into Microsoft Excel (**Data** ➔ **From Text/CSV**).
2. Follow [phase3_excel_formulas.md](file:///c:/sales/hr-analytics/phase3_excel_formulas.md) to add calculated columns for Tenure, Salary Bands, validation rules, and color scales.

### 4. Build the Power BI Dashboard
1. Open Power BI Desktop.
2. Load [hr_data_export.csv](file:///c:/sales/hr-analytics/hr_data_export.csv) or connect directly to your SQL server.
3. Configure the relationships and DAX measures as described in [phase4_powerbi_dashboard.md](file:///c:/sales/hr-analytics/phase4_powerbi_dashboard.md) to build the dashboard visuals.

---

## 📈 Key Project Insights

*   **Turnover rate:** The organization has a **30% overall attrition rate**, with the IT department reporting the highest turnover (33%).
*   **Voluntary exits:** **87% of all exits are voluntary** (Better Opportunity, Low Compensation, and Work-Life Balance are top exit reasons).
*   **Compensation gaps:** Average salary gaps between departments reach over **$13,000** (Operations and HR are compensated lowest).
*   **Recommended actions:** Conduct salary benchmark studies for roles under $50,000, implement stay interviews for employees with < 2 years tenure, and introduce flexible work options.
