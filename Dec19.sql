USE placement_practice;

-- Q1. Display employee name, salary and salary category:
--     salary >= 80000 = High, salary >= 60000 = Medium,
--     otherwise = Low.
SELECT
    emp_name,
    salary,
    CASE
        WHEN salary >= 80000 THEN 'High'
        WHEN salary >= 60000 THEN 'Medium'
        ELSE 'Low'
    END AS salary_category
FROM employees;

-- Q2. Display employee name, department ID and experience
--     category: >= 8 = Senior, >= 5 = Experienced,
--     otherwise = Junior.
SELECT
    emp_name,
    dept_id,
    experience,
    CASE
        WHEN experience >= 8 THEN 'Senior'
        WHEN experience >= 5 THEN 'Experienced'
        ELSE 'Junior'
    END AS experience_category
FROM employees;

-- ============================================================
-- Q3. Display department name and number of employees earning
--     more than 60000.
-- ============================================================
SELECT
    d.department_name,
    COUNT(CASE WHEN e.salary > 60000 THEN 1 END) AS employees_above_60000
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name;

-- ============================================================
-- Q4. Display department name, number earning above 60000,
--     and number earning 60000 or below.
-- ============================================================
SELECT
    d.department_name,
    COUNT(CASE WHEN e.salary > 60000 THEN 1 END) AS above_60000,
    COUNT(CASE WHEN e.salary <= 60000 THEN 1 END) AS at_or_below_60000
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name;

-- ============================================================
-- Q5. Display all employees with ROW_NUMBER() in descending
--     salary order.
-- ============================================================
SELECT
    emp_id,
    emp_name,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC, emp_id ASC) AS row_num
FROM employees;

-- ============================================================
-- Q6. Display employee name, salary and RANK() in descending
--     salary order.
-- ============================================================
SELECT
    emp_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- ============================================================
-- Q7. Display employee name, salary and DENSE_RANK() in
--     descending salary order.
-- ============================================================
SELECT
    emp_name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_dense_rank
FROM employees;

-- ============================================================
-- Q8. Display employee name, department ID, salary and salary
--     rank within each department using DENSE_RANK().
-- ============================================================
SELECT
    emp_name,
    dept_id,
    salary,
    DENSE_RANK() OVER (
        PARTITION BY dept_id
        ORDER BY salary DESC
    ) AS department_salary_rank
FROM employees;

-- ============================================================
-- Q9. Display the highest-paid employee(s) in each department
--     using a window function.
-- ============================================================
WITH ranked_employees AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (
            PARTITION BY dept_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary
FROM ranked_employees
WHERE salary_rank = 1;

-- ============================================================
-- Q10. Display the second-highest-paid employee(s) in each
--      department using DENSE_RANK().
-- ============================================================
WITH ranked_employees AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (
            PARTITION BY dept_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary
FROM ranked_employees
WHERE salary_rank = 2;

-- ============================================================
-- Q11. Display each employee's salary and the average salary
--      of their department using AVG() OVER().
-- ============================================================
SELECT
    emp_name,
    dept_id,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS department_avg_salary
FROM employees;

-- ============================================================
-- Q12. Display each employee's salary and the difference
--      between their salary and their department average.
-- ============================================================
SELECT
    emp_name,
    dept_id,
    salary,
    ROUND(
        salary - AVG(salary) OVER (PARTITION BY dept_id),
        2
    ) AS difference_from_department_avg
FROM employees;

-- ============================================================
-- Q13. Display each employee with the previous employee's
--      salary using LAG(), ordered by joining date.
-- ============================================================
SELECT
    emp_name,
    joining_date,
    salary,
    LAG(salary) OVER (
        ORDER BY joining_date, emp_id
    ) AS previous_employee_salary
FROM employees;

-- ============================================================
-- Q14. Display each employee with the next employee's salary
--      using LEAD(), ordered by joining date.
-- ============================================================
SELECT
    emp_name,
    joining_date,
    salary,
    LEAD(salary) OVER (
        ORDER BY joining_date, emp_id
    ) AS next_employee_salary
FROM employees;

-- ============================================================
-- Q15. Using a CTE, display employees earning more than the
--      company's average salary.
-- ============================================================
WITH company_average AS (
    SELECT AVG(salary) AS avg_salary
    FROM employees
)
SELECT
    e.emp_id,
    e.emp_name,
    e.salary
FROM employees e
CROSS JOIN company_average ca
WHERE e.salary > ca.avg_salary;

-- ============================================================
-- Q16. Using a CTE, display departments whose average salary
--      is greater than 60000.
-- ============================================================
WITH department_averages AS (
    SELECT
        dept_id,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
)
SELECT
    d.department_name,
    ROUND(da.avg_salary, 2) AS avg_salary
FROM department_averages da
INNER JOIN departments d
    ON da.dept_id = d.dept_id
WHERE da.avg_salary > 60000;

-- ============================================================
-- Q17. Using a CTE, display the top 3 highest-paid employees
--      in the company.
-- ============================================================
WITH ranked_employees AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        ROW_NUMBER() OVER (
            ORDER BY salary DESC, emp_id ASC
        ) AS row_num
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary
FROM ranked_employees
WHERE row_num <= 3;

-- ============================================================
-- Q18. Using a CTE, display departments with more than
--      2 employees and their average salary.
-- ============================================================
WITH department_stats AS (
    SELECT
        dept_id,
        COUNT(*) AS employee_count,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
)
SELECT
    d.department_name,
    ds.employee_count,
    ROUND(ds.avg_salary, 2) AS avg_salary
FROM department_stats ds
INNER JOIN departments d
    ON ds.dept_id = d.dept_id
WHERE ds.employee_count > 2;

-- ============================================================
-- Q19. Display the top 2 highest-paid employees from each
--      department, including ties (DENSE_RANK).
-- ============================================================
WITH ranked_employees AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (
            PARTITION BY dept_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    salary_rank
FROM ranked_employees
WHERE salary_rank <= 2
ORDER BY dept_id, salary DESC;

-- ============================================================
-- Q20. Display every department with employee count, average
--      salary and highest salary. Include departments with
--      zero employees and show 0 for missing aggregates.
-- ============================================================
SELECT
    d.dept_id,
    d.department_name,
    COUNT(e.emp_id) AS employee_count,
    COALESCE(ROUND(AVG(e.salary), 2), 0) AS avg_salary,
    COALESCE(MAX(e.salary), 0) AS highest_salary
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;
