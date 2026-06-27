-- ============================================================
-- HR ANALYTICS PROJECT
-- Phase 2: Analytical Queries
-- ============================================================
-- 8 analytical queries for workforce insights
-- Compatible with PostgreSQL (uses EXTRACT, LAG, BOOLEAN)
-- ============================================================


-- ============================================================
-- QUERY 1: Attrition Rate by Department
-- ============================================================
-- Calculates the attrition rate (attrited / total × 100) for
-- each department. Filters to only show departments where the
-- attrition rate exceeds 15%.
-- ============================================================

SELECT
    d.dept_name                                         AS department,
    COUNT(e.emp_id)                                     AS total_employees,
    COUNT(CASE WHEN e.status = 'Attrited' THEN 1 END)  AS attrited_count,
    ROUND(
        COUNT(CASE WHEN e.status = 'Attrited' THEN 1 END) * 100.0
        / COUNT(e.emp_id), 2
    )                                                   AS attrition_rate_pct
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING ROUND(
    COUNT(CASE WHEN e.status = 'Attrited' THEN 1 END) * 100.0
    / COUNT(e.emp_id), 2
) > 15
ORDER BY attrition_rate_pct DESC;


-- ============================================================
-- QUERY 2: Salary Analysis by Department and Job Role
-- ============================================================
-- Provides average, minimum, and maximum salary statistics
-- grouped by department and job role. Useful for identifying
-- pay disparities and compensation benchmarking.
-- ============================================================

SELECT
    d.dept_name                     AS department,
    e.job_role,
    COUNT(e.emp_id)                 AS employee_count,
    ROUND(AVG(e.salary), 2)        AS avg_salary,
    MIN(e.salary)                   AS min_salary,
    MAX(e.salary)                   AS max_salary,
    MAX(e.salary) - MIN(e.salary)   AS salary_range
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name, e.job_role
ORDER BY d.dept_name, avg_salary DESC;


-- ============================================================
-- QUERY 3: Headcount Trend by Hiring Year
-- ============================================================
-- Counts the number of employees hired per year to identify
-- hiring trends and workforce growth patterns over time.
-- ============================================================

SELECT
    EXTRACT(YEAR FROM e.hire_date)  AS hire_year,
    COUNT(e.emp_id)                 AS employees_hired,
    SUM(COUNT(e.emp_id)) OVER (
        ORDER BY EXTRACT(YEAR FROM e.hire_date)
    )                               AS cumulative_headcount
FROM employees e
GROUP BY EXTRACT(YEAR FROM e.hire_date)
ORDER BY hire_year;


-- ============================================================
-- QUERY 4: Top 5 Exit Reasons
-- ============================================================
-- Identifies the most common reasons employees leave by
-- joining the employees and attrition tables. Limited to
-- the top 5 reasons by frequency.
-- ============================================================

SELECT
    a.reason                        AS exit_reason,
    COUNT(a.attrition_id)           AS exit_count,
    ROUND(
        COUNT(a.attrition_id) * 100.0
        / (SELECT COUNT(*) FROM attrition), 2
    )                               AS pct_of_total_exits,
    a.exit_type                     AS most_common_exit_type
FROM attrition a
JOIN employees e ON a.emp_id = e.emp_id
GROUP BY a.reason, a.exit_type
ORDER BY exit_count DESC
LIMIT 5;


-- ============================================================
-- QUERY 5: Gender-wise Attrition Breakdown
-- ============================================================
-- Analyzes attrition patterns by gender, showing total count,
-- attrited count, and attrition rate for each gender group.
-- ============================================================

SELECT
    e.gender,
    COUNT(e.emp_id)                                     AS total_employees,
    COUNT(CASE WHEN e.status = 'Attrited' THEN 1 END)  AS attrited_count,
    COUNT(CASE WHEN e.status = 'Active' THEN 1 END)    AS active_count,
    ROUND(
        COUNT(CASE WHEN e.status = 'Attrited' THEN 1 END) * 100.0
        / COUNT(e.emp_id), 2
    )                                                   AS attrition_rate_pct
FROM employees e
GROUP BY e.gender
ORDER BY attrition_rate_pct DESC;


-- ============================================================
-- QUERY 6: At-Risk Employees
-- ============================================================
-- Identifies currently active employees who may be at risk of
-- attrition based on two criteria:
--   1. Tenure less than 2 years (hired after 2024-06-27)
--   2. Salary below their department's average
-- Uses a CTE to compute department average salaries.
-- ============================================================

WITH dept_avg_salary AS (
    SELECT
        dept_id,
        ROUND(AVG(salary), 2)   AS avg_dept_salary
    FROM employees
    WHERE status = 'Active'
    GROUP BY dept_id
)
SELECT
    e.emp_id,
    e.name,
    d.dept_name                                         AS department,
    e.job_role,
    e.salary,
    das.avg_dept_salary,
    ROUND(das.avg_dept_salary - e.salary, 2)            AS salary_gap,
    e.hire_date,
    ROUND(
        (CURRENT_DATE - e.hire_date) / 365.25, 1
    )                                                   AS tenure_years
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
JOIN dept_avg_salary das ON e.dept_id = das.dept_id
WHERE e.status = 'Active'
  AND e.salary < das.avg_dept_salary
  AND (CURRENT_DATE - e.hire_date) < (2 * 365)
ORDER BY salary_gap DESC;


-- ============================================================
-- QUERY 7: Department Performance vs Attrition
-- ============================================================
-- Compares average performance rating per department with
-- the department's attrition rate. Helps identify whether
-- low-performing departments also have higher attrition.
-- ============================================================

SELECT
    d.dept_name                                             AS department,
    COUNT(DISTINCT e.emp_id)                                AS total_employees,
    ROUND(AVG(p.rating), 2)                                 AS avg_performance_rating,
    COUNT(DISTINCT CASE WHEN e.status = 'Attrited'
          THEN e.emp_id END)                                AS attrited_count,
    ROUND(
        COUNT(DISTINCT CASE WHEN e.status = 'Attrited'
              THEN e.emp_id END) * 100.0
        / COUNT(DISTINCT e.emp_id), 2
    )                                                       AS attrition_rate_pct,
    ROUND(AVG(CASE WHEN e.status = 'Attrited'
          THEN p.rating END), 2)                            AS avg_attrited_rating,
    ROUND(AVG(CASE WHEN e.status = 'Active'
          THEN p.rating END), 2)                            AS avg_active_rating
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
JOIN performance p ON e.emp_id = p.emp_id
GROUP BY d.dept_name
ORDER BY attrition_rate_pct DESC;


-- ============================================================
-- QUERY 8: Year-over-Year Attrition Comparison
-- ============================================================
-- Uses the LAG() window function to compare attrition counts
-- across years, showing the change and percentage change from
-- the previous year. Helps identify trending directions.
-- ============================================================

WITH yearly_attrition AS (
    SELECT
        EXTRACT(YEAR FROM a.exit_date)  AS exit_year,
        COUNT(a.attrition_id)           AS attrition_count
    FROM attrition a
    GROUP BY EXTRACT(YEAR FROM a.exit_date)
)
SELECT
    exit_year,
    attrition_count,
    LAG(attrition_count) OVER (
        ORDER BY exit_year
    )                                                   AS prev_year_count,
    attrition_count - LAG(attrition_count) OVER (
        ORDER BY exit_year
    )                                                   AS year_over_year_change,
    CASE
        WHEN LAG(attrition_count) OVER (ORDER BY exit_year) IS NULL
            THEN NULL
        ELSE ROUND(
            (attrition_count - LAG(attrition_count) OVER (ORDER BY exit_year)) * 100.0
            / LAG(attrition_count) OVER (ORDER BY exit_year), 2
        )
    END                                                 AS yoy_change_pct
FROM yearly_attrition
ORDER BY exit_year;


-- ============================================================
-- END OF PHASE 2: Analytical Queries
-- ============================================================
