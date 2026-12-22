-- Advanced Window Functions, CTEs, UNION, EXISTS

USE placement_practice;

-- Q1. Divide employees into 4 salary groups using NTILE(4).
SELECT emp_name, salary,
       NTILE(4) OVER (ORDER BY salary DESC) AS salary_group
FROM employees;

-- Q2. Show the highest salary in each department using FIRST_VALUE().
SELECT emp_name, dept_id, salary,
       FIRST_VALUE(salary) OVER (
           PARTITION BY dept_id ORDER BY salary DESC
       ) AS department_highest_salary
FROM employees;

-- Q3. Show the lowest salary in each department using LAST_VALUE().
SELECT emp_name, dept_id, salary,
       LAST_VALUE(salary) OVER (
           PARTITION BY dept_id ORDER BY salary DESC
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS department_lowest_salary
FROM employees;

-- Q4. Show cumulative salary ordered by joining date.
SELECT emp_name, joining_date, salary,
       SUM(salary) OVER (
           ORDER BY joining_date, emp_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_salary
FROM employees;

-- Q5. Show cumulative average salary ordered by joining date.
SELECT emp_name, joining_date, salary,
       ROUND(AVG(salary) OVER (
           ORDER BY joining_date, emp_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ), 2) AS cumulative_average_salary
FROM employees;

-- Q6. Show each employee's percentage contribution to company salary.
SELECT emp_name, salary,
       ROUND(salary * 100.0 / SUM(salary) OVER (), 2) AS salary_percentage
FROM employees;

-- Q7. Show department total salary and percentage of company salary.
WITH department_totals AS (
    SELECT d.dept_id, d.department_name,
           COALESCE(SUM(e.salary), 0) AS total_salary
    FROM departments d
    LEFT JOIN employees e ON d.dept_id = e.dept_id
    GROUP BY d.dept_id, d.department_name
)
SELECT department_name, total_salary,
       ROUND(total_salary * 100.0 / NULLIF(SUM(total_salary) OVER (), 0), 2)
           AS company_salary_percentage
FROM department_totals;

-- Q8. Show difference from previous salary using LAG(), salary descending.
SELECT emp_name, salary,
       LAG(salary) OVER (ORDER BY salary DESC, emp_id) AS previous_salary,
       salary - LAG(salary) OVER (ORDER BY salary DESC, emp_id)
           AS difference_from_previous
FROM employees;

-- Q9. Show difference from next salary using LEAD(), salary descending.
SELECT emp_name, salary,
       LEAD(salary) OVER (ORDER BY salary DESC, emp_id) AS next_salary,
       salary - LEAD(salary) OVER (ORDER BY salary DESC, emp_id)
           AS difference_from_next
FROM employees;

-- Q10. Show RANK() and DENSE_RANK() within each department.
SELECT emp_name, dept_id, salary,
       RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS salary_rank,
       DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC)
           AS salary_dense_rank
FROM employees;

-- Q11. Show departments whose average salary is above company average.
WITH department_averages AS (
    SELECT dept_id, AVG(salary) AS department_avg_salary
    FROM employees GROUP BY dept_id
),
company_average AS (
    SELECT AVG(salary) AS company_avg_salary FROM employees
)
SELECT d.department_name,
       ROUND(da.department_avg_salary, 2) AS department_avg_salary,
       ROUND(ca.company_avg_salary, 2) AS company_avg_salary
FROM department_averages da
JOIN departments d ON da.dept_id = d.dept_id
CROSS JOIN company_average ca
WHERE da.department_avg_salary > ca.company_avg_salary;

-- Q12. Using a CTE, find employees earning above their department average.
WITH department_averages AS (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees GROUP BY dept_id
)
SELECT e.emp_name, d.department_name, e.salary
FROM employees e
JOIN department_averages da ON e.dept_id = da.dept_id
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > da.avg_salary;

-- Q13. Combine employee cities and department locations without duplicates.
SELECT city AS place FROM employees
UNION
SELECT location AS place FROM departments;

-- Q14. Combine employee cities and department locations, retaining duplicates.
SELECT city AS place FROM employees
UNION ALL
SELECT location AS place FROM departments;

-- Q15. Find departments with at least one employee earning above 80000.
SELECT d.dept_id, d.department_name
FROM departments d
WHERE EXISTS (
    SELECT 1 FROM employees e
    WHERE e.dept_id = d.dept_id AND e.salary > 80000
);

-- Q16. Find departments without any employees.
SELECT d.dept_id, d.department_name
FROM departments d
WHERE NOT EXISTS (
    SELECT 1 FROM employees e WHERE e.dept_id = d.dept_id
);

-- Q17. Show department count, minimum, maximum and salary range,
-- including departments with zero employees.
SELECT d.department_name,
       COUNT(e.emp_id) AS employee_count,
       COALESCE(MIN(e.salary), 0) AS minimum_salary,
       COALESCE(MAX(e.salary), 0) AS maximum_salary,
       COALESCE(MAX(e.salary) - MIN(e.salary), 0) AS salary_range
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name;

-- Q18. Show the top 20% salary group using NTILE(5).
-- NTILE creates five nearly equal-sized groups; group 1 is highest.
WITH salary_groups AS (
    SELECT emp_id, emp_name, salary,
           NTILE(5) OVER (ORDER BY salary DESC, emp_id) AS salary_group
    FROM employees
)
SELECT emp_id, emp_name, salary, salary_group
FROM salary_groups
WHERE salary_group = 1;

-- Q19. Show department salary totals, average and percentage
-- of employees earning above the company average.
WITH company_average AS (
    SELECT AVG(salary) AS avg_salary FROM employees
),
department_stats AS (
    SELECT d.dept_id, d.department_name,
           COALESCE(SUM(e.salary), 0) AS total_salary,
           AVG(e.salary) AS avg_salary,
           COUNT(e.emp_id) AS employee_count,
           COUNT(CASE WHEN e.salary > (SELECT avg_salary FROM company_average)
                      THEN 1 END) AS above_company_average_count
    FROM departments d
    LEFT JOIN employees e ON d.dept_id = e.dept_id
    GROUP BY d.dept_id, d.department_name
)
SELECT department_name, total_salary,
       COALESCE(ROUND(avg_salary, 2), 0) AS avg_salary,
       COALESCE(ROUND(above_company_average_count * 100.0 /
                      NULLIF(employee_count, 0), 2), 0)
           AS percentage_above_company_average
FROM department_stats;

-- Q20. For each department show highest-paid employee, highest salary,
-- average salary and difference. Include departments without employees.
WITH ranked_employees AS (
    SELECT e.dept_id, e.emp_name, e.salary,
           ROW_NUMBER() OVER (
               PARTITION BY e.dept_id ORDER BY e.salary DESC, e.emp_id
           ) AS row_num,
           MAX(e.salary) OVER (PARTITION BY e.dept_id) AS highest_salary,
           AVG(e.salary) OVER (PARTITION BY e.dept_id) AS avg_salary
    FROM employees e
)
SELECT d.department_name,
       re.emp_name AS highest_paid_employee,
       COALESCE(re.highest_salary, 0) AS highest_salary,
       COALESCE(ROUND(re.avg_salary, 2), 0) AS department_avg_salary,
       COALESCE(ROUND(re.highest_salary - re.avg_salary, 2), 0)
           AS difference_from_average
FROM departments d
LEFT JOIN ranked_employees re
    ON d.dept_id = re.dept_id AND re.row_num = 1
ORDER BY d.dept_id;
