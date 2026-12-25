-- Q1. Display all departments and their employees using RIGHT JOIN.
SELECT d.department_name, e.emp_id, e.emp_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.department_name, e.emp_name;

-- Q2. Display every possible combination of employees and departments.
SELECT e.emp_name, d.department_name
FROM employees e
CROSS JOIN departments d
ORDER BY e.emp_name, d.department_name;

-- Q3. Pairs of employees in the same department, without self/duplicate pairs.
SELECT e1.emp_name AS employee_1, e2.emp_name AS employee_2,
       d.department_name
FROM employees e1
JOIN employees e2
  ON e1.dept_id = e2.dept_id AND e1.emp_id < e2.emp_id
JOIN departments d ON e1.dept_id = d.dept_id
ORDER BY d.department_name, employee_1, employee_2;

-- Q4. Employee names and department names using INNER JOIN.
SELECT e.emp_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.department_name, e.emp_name;

-- Q5. All departments and employees; show No Employee for empty departments.
SELECT d.department_name,
       COALESCE(e.emp_name, 'No Employee') AS employee_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
ORDER BY d.department_name, e.emp_name;

-- Q6. Employee cities and department locations, without duplicates.
SELECT city AS location FROM employees WHERE city IS NOT NULL
UNION
SELECT location FROM departments WHERE location IS NOT NULL
ORDER BY location;

-- Q7. Employee cities and department locations, preserving duplicates.
SELECT city AS location FROM employees WHERE city IS NOT NULL
UNION ALL
SELECT location FROM departments WHERE location IS NOT NULL
ORDER BY location;

-- Q8. Combine employee names and department names with a record_type.
SELECT emp_name AS name, 'Employee' AS record_type
FROM employees
UNION ALL
SELECT department_name AS name, 'Department' AS record_type
FROM departments
ORDER BY record_type, name;

-- Q9. Create or replace employee_details view.
CREATE OR REPLACE VIEW employee_details AS
SELECT e.emp_id, e.emp_name, e.salary,
       d.department_name, d.location AS department_location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Q10. Employees in employee_details earning above 60000.
SELECT *
FROM employee_details
WHERE salary > 60000
ORDER BY salary DESC;

-- Q11. Create or replace view of employees earning above 70000.
CREATE OR REPLACE VIEW high_salary_employees AS
SELECT emp_id, emp_name, salary, dept_id
FROM employees
WHERE salary > 70000;

-- Display the high_salary_employees view.
SELECT * FROM high_salary_employees ORDER BY salary DESC;

-- Q12. Highest-paid employee(s) in each department, including ties.
WITH ranked_employees AS (
    SELECT emp_id, emp_name, salary, department_name,
           DENSE_RANK() OVER (
               PARTITION BY department_name ORDER BY salary DESC
           ) AS salary_rank
    FROM employee_details
)
SELECT emp_id, emp_name, salary, department_name
FROM ranked_employees
WHERE salary_rank = 1
ORDER BY department_name, emp_name;

-- Q13. Recursive CTE generating numbers 1 through 10.
WITH RECURSIVE numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 10
)
SELECT n FROM numbers;

-- Q14. Recursive CTE generating the first 10 multiples of 5.
WITH RECURSIVE multiples AS (
    SELECT 1 AS n, 5 AS multiple_value
    UNION ALL
    SELECT n + 1, (n + 1) * 5 FROM multiples WHERE n < 10
)
SELECT multiple_value FROM multiples;

-- Q15. Generate today and the next 6 dates (7 dates total).
WITH RECURSIVE next_seven_days AS (
    SELECT CURDATE() AS generated_date, 1 AS day_number
    UNION ALL
    SELECT DATE_ADD(generated_date, INTERVAL 1 DAY), day_number + 1
    FROM next_seven_days
    WHERE day_number < 7
)
SELECT day_number, generated_date
FROM next_seven_days
ORDER BY day_number;

-- Q16. Generate numbers 1 through 10 and their squares.
WITH RECURSIVE number_squares AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM number_squares WHERE n < 10
)
SELECT n, n * n AS square_value
FROM number_squares;

-- Q17. Employees in departments having more than 2 employees.
WITH department_counts AS (
    SELECT dept_id, COUNT(*) AS employee_count
    FROM employees
    GROUP BY dept_id
    HAVING COUNT(*) > 2
)
SELECT e.emp_id, e.emp_name, d.department_name, dc.employee_count
FROM employees e
JOIN department_counts dc ON e.dept_id = dc.dept_id
JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.department_name, e.emp_name;

-- Q18. Pairs from different departments with the same salary.
-- Each pair is returned once.
SELECT e1.emp_name AS employee_1, d1.department_name AS department_1,
       e2.emp_name AS employee_2, d2.department_name AS department_2,
       e1.salary
FROM employees e1
JOIN employees e2
  ON e1.salary = e2.salary
 AND e1.emp_id < e2.emp_id
 AND e1.dept_id <> e2.dept_id
JOIN departments d1 ON e1.dept_id = d1.dept_id
JOIN departments d2 ON e2.dept_id = d2.dept_id
ORDER BY e1.salary DESC, employee_1, employee_2;

-- Q19. Department salary summary, including departments with no employees.
CREATE OR REPLACE VIEW department_salary_summary AS
SELECT d.dept_id, d.department_name,
       COUNT(e.emp_id) AS employee_count,
       ROUND(AVG(e.salary), 2) AS average_salary,
       MAX(e.salary) AS maximum_salary,
       MIN(e.salary) AS minimum_salary,
       COALESCE(SUM(e.salary), 0) AS total_salary
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name;

-- Display the department salary summary.
SELECT * FROM department_salary_summary ORDER BY department_name;

-- Q20. Departments whose average salary exceeds company-wide average.
SELECT department_name, employee_count, average_salary
FROM department_salary_summary
WHERE average_salary > (SELECT AVG(salary) FROM employees)
ORDER BY average_salary DESC;

