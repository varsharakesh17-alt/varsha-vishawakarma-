# HR Analytics: Data Cleaning, Outlier Capping & Managerial Analysis

An end-to-end HR Analytics and Relational Database Engineering project that processes, cleans, standardizes, and analyzes enterprise workforce data containing 161 employee records. 

This repository contains the full SQL pipeline used to transform unformatted raw data into a relational schema, perform dynamic statistical outlier capping (IQR method), and execute managerial business intelligence queries.

---

## 📌 Project Overview

Operational HR datasets often contain unformatted data types (such as text-formatted currency strings, non-standard dates, and numeric anomalies) that prevent efficient querying. 

This project demonstrates a production-ready SQL workflow:
1. *Data Cleaning & Type Standardization:* Converting text-formatted currency fields into numeric values and standardizing date formats.
2. *Outlier Detection & Capping:* Applying the Interquartile Range (IQR) method using SQL window functions (PERCENTILE_CONT) to dynamically cap extreme values.
3. *Managerial Query Suite:* Executing targeted SQL queries to answer critical workforce management questions regarding headcount, pay parity, hiring trends, and leave balances.

---

## 📊 Executive Key Metrics

| Metric | Findings |
| :--- | :--- |
| *Total Workforce Headcount* | *161 active employees* |
| *Average Organization Salary* | *$54,231.06* (Range: $28,900.00 – $85,000.00) |
| *Gender Distribution* | *Female:* 88 (54.66%) \| *Male:* 73 (45.34%) |
| *Highest Paid Job Title* | *Product Manager* ($82,825.00 Average Salary) |
| *Lowest Headcount Roles* | *Marketing Manager* & *Marketing Specialist* (10 employees each) |
| *Average Leave Balance* | *16.42 days* per employee |
| *Peak Joining Month* | *September* (19 new hires) |

---

## 🛠️ Data Pipeline & Pipeline Steps

### 1. Data Cleaning & Type Standardization
* *emp_id / name:* Stripped leading and trailing whitespace.
* *date_of_join:* Converted text dates into standard ISO 8601 (YYYY-MM-DD) format.
* *salary:* Cleaned currency formatting ($ symbols and commas) and cast to DECIMAL(10,2).
* *Data Quality Check:* *0 null values* and *0 duplicate rows* across all 161 records.

### 2. Outlier Management (IQR & Winsorization Capping)
Outliers were identified using the $1.5 \times \text{IQR}$ rule ($\text{Bounds} = [Q_1 - 1.5 \times \text{IQR}, Q_3 + 1.5 \times \text{IQR}]$):
* *Salary:* No statistical outliers found.
* *Age:* 18 senior employees identified above the upper bound ($> 43.7$ years).
* *Leave Balance:* 4 employees identified outside the valid statistical range ($< 5$ or $> 29$ days).

---

## 💻 SQL Scripts & Queries

### 1. Table Schema Creation (DDL)

```sql
CREATE TABLE hr_analytics (
    emp_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    gender VARCHAR(10),
    education_qualification VARCHAR(50),
    date_of_join DATE,
    job_title VARCHAR(50),
    salary DECIMAL(10, 2),
    age DECIMAL(4, 1),
    leave_balance INT
);
