-- Topics: Date Functions, Window Functions, CTEs, Subqueries,
--         Advanced Aggregation and Department Reports.
-- Database: placement_practice

USE placement_practice;

-- Q1. Display employee name, joining date and completed years
-- worked in the company using TIMESTAMPDIFF().
SELECT
    emp_name,
    joining_date,
    TIMESTAMPDIFF(YEAR, joining_date, CURDATE()) AS years_worked
FROM employees;

-- Q2. Display employees who joined during 2021.
SELECT emp_id, emp_name, joining_date
FROM employees
WHERE joining_date >= '2021-01-01'
  AND joining_date < '2022-01-01';

-- Q3. Display employee name, joining date and joining month.
SELECT
    emp_name,
    joining_date,
    MONTHNAME(joining_date) AS joining_month
FROM employees;

-- Q4. Display employees who joined in the last 5 years.
SELECT emp_id, emp_name, joining_date
FROM employees
WHERE joining_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR)
  AND joining_date <= CURDATE();

-- Q5. Display employee name, joining date and days since joining.
SELECT
    emp_name,
    joining_date,
    DATEDIFF(CURDATE(), joining_date) AS days_since_joining
FROM employees;

-- Q6. Display each employee's percentage contribution to
-- their department's total salary.
SELECT
    emp_name,
    dept_id,
    salary,
    ROUND(
        salary * 100.0 / NULLIF(SUM(salary) OVER (PARTITION BY dept_id), 0),
        2
    ) AS department_salary_percentage
FROM employees;

-- Q7. Display employees whose salary is greater than the
-- previous employee's salary when ordered by joining date.
WITH salary_comparison AS (
    SELECT
        emp_id,
        emp_name,
        joining_date,
        salary,
        LAG(salary) OVER (ORDER BY joining_date, emp_id) AS previous_salary
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    joining_date,
    salary,
    previous_salary
FROM salary_comparison
WHERE salary > previous_salary;

-- Q8. Display the first and second highest-paid employee(s)
-- in each department using ROW_NUMBER().
WITH ranked_employees AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        ROW_NUMBER() OVER (
            PARTITION BY dept_id
            ORDER BY salary DESC, emp_id
        ) AS salary_position
    FROM employees
)
SELECT
    emp_id,
    emp_name,
    dept_id,
    salary,
    salary_position
FROM ranked_employees
WHERE salary_position <= 2
ORDER BY dept_id, salary_position;

-- Q9. Display the difference between each employee's salary
-- and the highest salary in their department.
SELECT
    emp_name,
    dept_id,
    salary,
    MAX(salary) OVER (PARTITION BY dept_id) AS department_highest_salary,
    MAX(salary) OVER (PARTITION BY dept_id) - salary
        AS difference_from_highest
FROM employees;

-- Q10. Display department-wise cumulative salary ordered
-- by employee joining date.
SELECT
    emp_name,
    dept_id,
    joining_date,
    salary,
    SUM(salary) OVER (
        PARTITION BY dept_id
        ORDER BY joining_date, emp_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS department_cumulative_salary
FROM employees;

-- Q11. Using a CTE, find employees whose experience is
-- greater than the average experience of all employees.
WITH company_experience AS (
    SELECT AVG(experience) AS average_experience
    FROM employees
)
SELECT
    e.emp_id,
    e.emp_name,
    e.experience,
    ROUND(ce.average_experience, 2) AS average_experience
FROM employees e
CROSS JOIN company_experience ce
WHERE e.experience > ce.average_experience;

-- Q12. Using a CTE, find the department(s) with the
-- highest average salary. Includes ties.
WITH department_averages AS (
    SELECT dept_id, AVG(salary) AS average_salary
    FROM employees
    GROUP BY dept_id
),
highest_average AS (
    SELECT MAX(average_salary) AS max_average_salary
    FROM department_averages
)
SELECT
    d.department_name,
    ROUND(da.average_salary, 2) AS average_salary
FROM department_averages da
JOIN departments d ON da.dept_id = d.dept_id
CROSS JOIN highest_average ha
WHERE da.average_salary = ha.max_average_salary;

-- Q13. Using a CTE, find employees whose salary is greater
-- than the second-highest distinct salary in the company.
WITH salary_levels AS (
    SELECT DISTINCT salary
    FROM employees
    ORDER BY salary DESC
    LIMIT 2
),
second_highest AS (
    SELECT MIN(salary) AS second_highest_salary
    FROM salary_levels
)
SELECT
    e.emp_id,
    e.emp_name,
    e.salary
FROM employees e
CROSS JOIN second_highest sh
WHERE e.salary > sh.second_highest_salary;

-- Q14. Find departments where every employee earns
-- more than 40000. Departments must have at least one employee.
SELECT
    d.department_name,
    COUNT(e.emp_id) AS employee_count,
    MIN(e.salary) AS minimum_salary
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
HAVING MIN(e.salary) > 40000;

-- Q15. Find employees who share their salary with at least
-- one other employee.
SELECT
    e.emp_id,
    e.emp_name,
    e.salary
FROM employees e
WHERE EXISTS (
    SELECT 1
    FROM employees other_e
    WHERE other_e.salary = e.salary
      AND other_e.emp_id <> e.emp_id
)
ORDER BY e.salary DESC, e.emp_id;

-- Q16. Display each department's highest-paid and lowest-paid
-- employee(s). Ties are included.
WITH salary_ranks AS (
    SELECT
        emp_id,
        emp_name,
        dept_id,
        salary,
        DENSE_RANK() OVER (
            PARTITION BY dept_id ORDER BY salary DESC
        ) AS highest_rank,
        DENSE_RANK() OVER (
            PARTITION BY dept_id ORDER BY salary ASC
        ) AS lowest_rank
    FROM employees
)
SELECT
    d.department_name,
    sr.emp_name,
    sr.salary,
    CASE
        WHEN sr.highest_rank = 1 AND sr.lowest_rank = 1
            THEN 'Highest and Lowest'
        WHEN sr.highest_rank = 1 THEN 'Highest-paid'
        WHEN sr.lowest_rank = 1 THEN 'Lowest-paid'
    END AS salary_position
FROM salary_ranks sr
JOIN departments d ON sr.dept_id = d.dept_id
WHERE sr.highest_rank = 1 OR sr.lowest_rank = 1
ORDER BY d.dept_id, sr.salary DESC;

-- Q17. Display departments where the difference between
-- highest and lowest salaries is greater than 30000.
SELECT
    d.department_name,
    MAX(e.salary) AS highest_salary,
    MIN(e.salary) AS lowest_salary,
    MAX(e.salary) - MIN(e.salary) AS salary_difference
FROM departments d
JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
HAVING MAX(e.salary) - MIN(e.salary) > 30000;

-- Q18. Display each employee's salary as a percentage of
-- department total salary, and show department total.
SELECT
    emp_name,
    dept_id,
    salary,
    SUM(salary) OVER (PARTITION BY dept_id) AS department_total_salary,
    ROUND(
        salary * 100.0 /
        NULLIF(SUM(salary) OVER (PARTITION BY dept_id), 0),
        2
    ) AS salary_percentage
FROM employees;

-- Q19. Find the second most populated department.
-- DENSE_RANK includes ties for second place.
WITH department_counts AS (
    SELECT
        d.dept_id,
        d.department_name,
        COUNT(e.emp_id) AS employee_count
    FROM departments d
    LEFT JOIN employees e ON d.dept_id = e.dept_id
    GROUP BY d.dept_id, d.department_name
),
ranked_departments AS (
    SELECT
        dept_id,
        department_name,
        employee_count,
        DENSE_RANK() OVER (ORDER BY employee_count DESC) AS count_rank
    FROM department_counts
)
SELECT department_name, employee_count
FROM ranked_departments
WHERE count_rank = 2;

-- Q20. Comprehensive department report including departments
-- with zero employees.
SELECT
    d.department_name,
    COUNT(e.emp_id) AS employee_count,
    COALESCE(SUM(e.salary), 0) AS total_salary,
    COALESCE(ROUND(AVG(e.salary), 2), 0) AS average_salary,
    COALESCE(MAX(e.salary), 0) AS highest_salary,
    COALESCE(MIN(e.salary), 0) AS lowest_salary,
    COUNT(CASE WHEN e.experience >= 5 THEN 1 END)
        AS employees_with_5_plus_years_experience
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;
