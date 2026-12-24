-- PART 1 - BASIC (Q1-Q5)

-- Q1. Display employee names in uppercase using UPPER().
SELECT emp_name, UPPER(emp_name) AS uppercase_name
FROM employees;

-- Q2. Display employee names in lowercase using LOWER().
SELECT emp_name, LOWER(emp_name) AS lowercase_name
FROM employees;

-- Q3. Display employee names along with their length using LENGTH().
SELECT emp_name, LENGTH(emp_name) AS name_length
FROM employees;

-- Q4. Display employee name and city using CONCAT().
-- Example: Amit works in Delhi
SELECT CONCAT(emp_name, ' works in ', city) AS employee_location
FROM employees;

-- Q5. Display the first three characters of every employee name.
SELECT emp_name, SUBSTRING(emp_name, 1, 3) AS first_three_characters
FROM employees;


-- PART 2 - INTERMEDIATE (Q6-Q10)

-- Q6. Remove leading and trailing spaces from a string using TRIM().
SELECT TRIM('  MySQL Placement  ') AS trimmed_text;

-- Q7. Replace Delhi with New Delhi in the query output only.
-- This does not permanently update the employees table.
SELECT emp_name,
       city,
       REPLACE(city, 'Delhi', 'New Delhi') AS updated_city
FROM employees;

-- Q8. Display salary rounded to the nearest thousand.
SELECT emp_name,
       salary,
       ROUND(salary, -3) AS salary_nearest_thousand
FROM employees;

-- Q9. Display CEIL and FLOOR of salary divided by 1000.
SELECT emp_name,
       salary,
       CEIL(salary / 1000) AS salary_ceiling,
       FLOOR(salary / 1000) AS salary_floor
FROM employees;

-- Q10. Display absolute salary difference from 60000.
SELECT emp_name,
       salary,
       ABS(salary - 60000) AS difference_from_60000
FROM employees;


-- PART 3 - ADVANCED (Q11-Q15)

-- Q11. Display salary remainder when divided by 10000.
SELECT emp_name,
       salary,
       MOD(salary, 10000) AS salary_remainder
FROM employees;

-- Q12. Display salary category using CASE.
SELECT emp_name,
       salary,
       CASE
           WHEN salary >= 80000 THEN 'High'
           WHEN salary >= 60000 THEN 'Medium'
           ELSE 'Low'
       END AS salary_category
FROM employees;

-- Q13. Display age category using IF().
SELECT emp_name,
       age,
       IF(age >= 30, 'Senior', 'Junior') AS age_category
FROM employees;

-- Q14. Display Not Available when city is NULL using IFNULL().
SELECT emp_name,
       IFNULL(city, 'Not Available') AS city
FROM employees;

-- Q15. Display the first available value from city,
-- department name, and Unknown using COALESCE().
SELECT e.emp_name,
       COALESCE(e.city, d.department_name, 'Unknown') AS available_value
FROM employees e
LEFT JOIN departments d
    ON e.dept_id = d.dept_id;


-- PART 4 - PLACEMENT-LEVEL SCENARIOS (Q16-Q20)

-- Q16. Display employee name and formatted salary label.
SELECT CONCAT(
           emp_name,
           ' - Salary: ',
           FORMAT(ROUND(salary, 0), 0, 'en_IN')
       ) AS salary_label
FROM employees;

-- Q17. Display employees whose names contain exactly 5 characters.
SELECT emp_id, emp_name
FROM employees
WHERE LENGTH(emp_name) = 5;

-- Q18. Display employees whose names start with A or end with a.
SELECT emp_id, emp_name
FROM employees
WHERE LEFT(emp_name, 1) = 'A'
   OR RIGHT(emp_name, 1) = 'a';

-- Q19. Calculate bonus based on salary category.
SELECT emp_name,
       salary,
       CASE
           WHEN salary >= 80000 THEN ROUND(salary * 0.20, 2)
           WHEN salary >= 60000 THEN ROUND(salary * 0.15, 2)
           ELSE ROUND(salary * 0.10, 2)
       END AS bonus_amount
FROM employees;

-- Q20. Department-wise salary report.
-- LEFT JOIN includes departments with zero employees.
SELECT d.department_name,
       COUNT(e.emp_id) AS total_employees,
       ROUND(AVG(e.salary), 2) AS average_salary,
       MAX(e.salary) AS maximum_salary,
       MIN(e.salary) AS minimum_salary,
       ROUND(COALESCE(SUM(e.salary), 0), 0) AS total_salary
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.department_name;


-- =========================================================
-- END OF DAY 11 SOLUTIONS
-- =========================================================
