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

select * from hr_analytics

-- Check total row count, distinct employee IDs, and null values
SELECT 
    COUNT(*) AS total_records,
    COUNT(emp_id) - COUNT(DISTINCT emp_id) AS duplicate_emp_ids,
    SUM(CASE WHEN salary IS NULL THEN 1 ELSE 0 END) AS null_salary_count,
    SUM(CASE WHEN date_of_join IS NULL THEN 1 ELSE 0 END) AS null_join_date_count,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS null_age_count
FROM hr_analytics;

-- Calculate Quartiles, IQR Bounds, and Cap Outliers for Age and Leave Balance
WITH stats AS (
    SELECT 
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY age) AS age_q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY age) AS age_q3,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY leave_balance) AS leave_q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY leave_balance) AS leave_q3
    FROM hr_analytics
),
bounds AS (
    SELECT 
        age_q1 - 1.5 * (age_q3 - age_q1) AS age_lower,
        age_q3 + 1.5 * (age_q3 - age_q1) AS age_upper,
        leave_q1 - 1.5 * (leave_q3 - leave_q1) AS leave_lower,
        leave_q3 + 1.5 * (leave_q3 - leave_q1) AS leave_upper
    FROM stats
)
SELECT 
    h.emp_id,
    h.name,
    h.age AS original_age,
    -- Cap Age to Upper Bound (43.7)
    CASE 
        WHEN h.age < b.age_lower THEN b.age_lower
        WHEN h.age > b.age_upper THEN b.age_upper
        ELSE h.age 
    END AS capped_age,
    h.leave_balance AS original_leave_balance,
    -- Cap Leave Balance to Lower Bound (5.0) and Upper Bound (29.0)
    CASE 
        WHEN h.leave_balance < b.leave_lower THEN b.leave_lower
        WHEN h.leave_balance > b.leave_upper THEN b.leave_upper
        ELSE h.leave_balance 
    END AS capped_leave_balance,
    -- Outlier Flag Indicators
    CASE WHEN h.age < b.age_lower OR h.age > b.age_upper THEN 1 ELSE 0 END AS is_age_outlier,
    CASE WHEN h.leave_balance < b.leave_lower OR h.leave_balance > b.leave_upper THEN 1 ELSE 0 END AS is_leave_outlier
FROM hr_analytics h
CROSS JOIN bounds b;

SELECT 
    COUNT(*) AS total_employees,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    ROUND(AVG(age), 2) AS avg_age,
    ROUND(AVG(leave_balance), 2) AS avg_leave_balance
FROM hr_analytics;

SELECT 
    gender,
    COUNT(*) AS employee_count,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(leave_balance), 1) AS avg_leave_balance
FROM hr_analytics
GROUP BY gender
ORDER BY employee_count DESC;

SELECT 
    job_title,
    COUNT(*) AS headcount,
    ROUND(AVG(salary), 2) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    ROUND(AVG(age), 1) AS avg_age
FROM hr_analytics
GROUP BY job_title
ORDER BY avg_salary DESC;

SELECT 
    EXTRACT(YEAR FROM date_of_join) AS join_year,
    COUNT(*) AS cohort_headcount,
    ROUND(AVG(salary), 2) AS avg_salary,
    ROUND(AVG(age), 1) AS avg_age
FROM hr_analytics
GROUP BY EXTRACT(YEAR FROM date_of_join)
ORDER BY join_year ASC;

SELECT 
    job_title,
    ROUND(AVG(CASE WHEN gender = 'Female' THEN salary END), 2) AS avg_female_salary,
    ROUND(AVG(CASE WHEN gender = 'Male' THEN salary END), 2) AS avg_male_salary,
    ROUND(
        AVG(CASE WHEN gender = 'Male' THEN salary END) - 
        AVG(CASE WHEN gender = 'Female' THEN salary END), 2
    ) AS pay_gap_male_minus_female
FROM hr_analytics
GROUP BY job_title
ORDER BY pay_gap_male_minus_female DESC;

SELECT 
    CASE 
        WHEN salary < 40000 THEN '1. Below $40k (Entry Level)'
        WHEN salary BETWEEN 40000 AND 60000 THEN '2. $40k - $60k (Mid Level)'
        WHEN salary BETWEEN 60001 AND 80000 THEN '3. $60k - $80k (Senior Level)'
        ELSE '4. Above $80k (Executive / Lead)'
    END AS salary_bracket,
    COUNT(*) AS employee_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM hr_analytics), 2) AS percentage_of_total
FROM hr_analytics
GROUP BY 1
ORDER BY salary_bracket ASC;

SELECT 
    emp_id,
    name,
    job_title,
    salary,
    leave_balance,
    -- Estimated Accrued Leave Value
    ROUND((salary / 260.0) * leave_balance, 2) AS estimated_leave_liability_usd
FROM hr_analytics
WHERE leave_balance > 20 AND salary > (SELECT AVG(salary) FROM hr_analytics)
ORDER BY estimated_leave_liability_usd DESC;

SELECT 
    ROUND(AVG(EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM date_of_join)), 1) AS avg_tenure_years,
    ROUND(CORR(salary, EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM date_of_join))::numeric, 3) AS salary_tenure_correlation,
    ROUND(CORR(salary, age)::numeric, 3) AS salary_age_correlation,
    ROUND(CORR(leave_balance, salary)::numeric, 3) AS leave_salary_correlation
FROM hr_analytics;

-- Question 1: What is the total number of employees in the organization?
-- SQL Query:
SELECT 
    COUNT(*) AS total_employees 
FROM hr_analytics;

-- Question 2: What is the gender distribution across the workforce?
-- SQL Query:
SELECT 
    gender,
    COUNT(*) AS employee_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM hr_analytics), 2) AS percentage
FROM hr_analytics
GROUP BY gender
ORDER BY employee_count DESC;

-- Question 3: How many employees joined each year?
-- SQL Query:

SELECT 
    EXTRACT(YEAR FROM date_of_join) AS join_year,
    COUNT(*) AS employees_joined
FROM hr_analytics
GROUP BY EXTRACT(YEAR FROM date_of_join)
ORDER BY join_year ASC;

-- Question 4: Which month has the highest number of joinings?
-- SQL Query:
SELECT 
    TO_CHAR(date_of_join, 'Month') AS join_month,
    EXTRACT(MONTH FROM date_of_join) AS month_number,
    COUNT(*) AS total_joinings
FROM hr_analytics
GROUP BY TO_CHAR(date_of_join, 'Month'), EXTRACT(MONTH FROM date_of_join)
ORDER BY total_joinings DESC
LIMIT 1;

-- Question 5: What is the average salary across the organization?
-- SQL Query:
SELECT 
    ROUND(AVG(salary), 2) AS average_organization_salary,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary
FROM hr_analytics;

-- Question 6: Which job title has the highest average salary?
-- SQL Query:
SELECT 
    job_title,
    ROUND(AVG(salary), 2) AS avg_salary,
    MAX(salary) AS max_salary
FROM hr_analytics
GROUP BY job_title
ORDER BY avg_salary DESC
LIMIT 1;

-- Question 7: Which job title has the lowest number of employees?
-- SQL Query:
SELECT 
    job_title,
    COUNT(*) AS employee_count
FROM hr_analytics
GROUP BY job_title
ORDER BY employee_count ASC, job_title ASC;

-- Question 8: What is the average leave balance per employee?
-- SQL Query:
SELECT 
    ROUND(AVG(leave_balance), 2) AS avg_leave_balance_days,
    MIN(leave_balance) AS min_leave_days,
    MAX(leave_balance) AS max_leave_days
FROM hr_analytics;

-- Question 9: What is the gender ratio across different job titles?
-- SQL Query:
SELECT 
    job_title,
    COUNT(CASE WHEN gender = 'Female' THEN 1 END) AS female_count,
    COUNT(CASE WHEN gender = 'Male' THEN 1 END) AS male_count,
    COUNT(*) AS total_employees,
    ROUND(COUNT(CASE WHEN gender = 'Female' THEN 1 END) * 100.0 / COUNT(*), 1) AS female_percentage,
    ROUND(COUNT(CASE WHEN gender = 'Male' THEN 1 END) * 100.0 / COUNT(*), 1) AS male_percentage
FROM hr_analytics
GROUP BY job_title
ORDER BY total_employees DESC;

