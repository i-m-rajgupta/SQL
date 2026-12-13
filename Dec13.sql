-- ============================================================================
-- SECTION 1: DATABASE SETUP
-- ============================================================================

CREATE DATABASE IF NOT EXISTS placement_practice;
USE placement_practice;

DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    age INT,
    department VARCHAR(50),
    salary DECIMAL(10,2),
    city VARCHAR(50),
    joining_date DATE,
    experience INT
);

INSERT INTO employees
    (emp_id, emp_name, age, department, salary, city, joining_date, experience)
VALUES
    (1, 'Amit',    24, 'IT',        45000, 'Delhi',     '2022-01-15',  2),
    (2, 'Rahul',   28, 'HR',        55000, 'Mumbai',    '2020-06-10',  5),
    (3, 'Priya',   25, 'IT',        60000, 'Delhi',     '2021-03-20',  4),
    (4, 'Sneha',   30, 'Finance',   75000, 'Pune',      '2019-11-05',  6),
    (5, 'Karan',   26, 'IT',        50000, 'Mumbai',    '2023-02-12',  1),
    (6, 'Neha',    27, 'HR',        65000, 'Delhi',     '2020-08-18',  5),
    (7, 'Arjun',   32, 'Finance',   90000, 'Pune',      '2018-04-25',  8),
    (8, 'Pooja',   23, 'Marketing', 40000, 'Jaipur',    '2023-07-01',  1),
    (9, 'Vikas',   29, 'IT',        85000, 'Bangalore', '2019-09-14',  6),
    (10,'Anjali',  26, 'Marketing', 48000, 'Delhi',     '2022-05-30',  3),
    (11,'Rohit',   35, 'Finance',  100000, 'Mumbai',    '2017-02-17', 10),
    (12,'Kavita',  24, 'HR',        52000, 'Pune',      '2022-12-01',  2),
    (13,'Manish',  31, 'IT',        70000, 'Bangalore', '2020-01-10',  6),
    (14,'Simran',  28, 'Marketing', 58000, 'Jaipur',    '2021-06-22',  4),
    (15,'Deepak',  27, 'Finance',   68000, 'Delhi',     '2021-10-15',  4);

SELECT * FROM employees;

-- ---------------------------------------------------------------------------
-- EASY QUESTIONS (1-8)
-- ---------------------------------------------------------------------------

-- Q1. Display all records from the employees table.
SELECT *
FROM employees;


-- Q2. Display only employee names and their salaries.
-- Note: The correct column name is emp_name, not name.
SELECT emp_name, salary
FROM employees;


-- Q3. Find all employees whose salary is greater than 60,000.
SELECT *
FROM employees
WHERE salary > 60000;


-- Q4. Find employees who belong to the IT department.
SELECT *
FROM employees
WHERE department = 'IT';


-- Q5. Display employees whose age is less than or equal to 25.
SELECT *
FROM employees
WHERE age <= 25;


-- Q6. Find employees who live in Delhi.
SELECT *
FROM employees
WHERE city = 'Delhi';


-- Q7. Display unique department names from the employees table.
-- DISTINCT is applied to the selected department column.
SELECT DISTINCT department
FROM employees;


-- Q8. Display employees in descending order of their salary.
-- ORDER BY must be followed by the column name and sort direction.
SELECT *
FROM employees
ORDER BY salary DESC;


-- ---------------------------------------------------------------------------
-- MEDIUM QUESTIONS (9-16)
-- ---------------------------------------------------------------------------

-- Q9. Find employees whose salary is between 40,000 and 70,000.
-- BETWEEN includes both boundary values.
SELECT *
FROM employees
WHERE salary BETWEEN 40000 AND 70000;


-- Q10. Find employees who belong to either IT or Finance departments.
SELECT *
FROM employees
WHERE department IN ('IT', 'Finance');


-- Q11. Find employees who do not belong to the HR department.
SELECT *
FROM employees
WHERE department NOT IN ('HR');


-- Q12. Find employees who live in Delhi or Mumbai and whose salary
--      is greater than 50,000.
SELECT *
FROM employees
WHERE city IN ('Delhi', 'Mumbai')
  AND salary > 50000;


-- Q13. Display employees whose names start with the letter 'A'.
-- A% means the name starts with A and may have any characters after it.
SELECT *
FROM employees
WHERE emp_name LIKE 'A%';


-- Q14. Find employees whose names contain the letter 'a'.
-- %a% means the letter a can appear anywhere in the name.
SELECT *
FROM employees
WHERE emp_name LIKE '%a%';


-- Q15. Display the top 5 highest-paid employees.
SELECT *
FROM employees
ORDER BY salary DESC
LIMIT 5;


-- Q16. Find employees whose experience is between 3 and 6 years,
--      sorted by experience in descending order.
SELECT *
FROM employees
WHERE experience BETWEEN 3 AND 6
ORDER BY experience DESC;


-- ---------------------------------------------------------------------------
-- HARD QUESTIONS (17-20)
-- ---------------------------------------------------------------------------

-- Q17. Find the second-highest salary using only basic SQL operations
--      covered today (no aggregate functions or subqueries).
--
-- Important: This LIMIT/OFFSET approach returns the second row after sorting.
-- It gives the second-highest DISTINCT salary only when salary values are
-- unique, as they are in this practice dataset.
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;


-- Q18. Display the top 3 highest-paid employees from the IT department.
SELECT *
FROM employees
WHERE department = 'IT'
ORDER BY salary DESC
LIMIT 3;


-- Q19. Find employees who earn more than 60,000, live in Delhi or Bangalore,
--      and have at least 4 years of experience. Sort by salary descending.
--
-- Corrections from the submitted attempt:
-- 1. Added the missing salary > 60000 condition.
-- 2. Corrected 'Banglore' to 'Bangalore'.
SELECT *
FROM employees
WHERE salary > 60000
  AND city IN ('Delhi', 'Bangalore')
  AND experience >= 4
ORDER BY salary DESC;


-- Q20. Display the employee name, department and salary of the 3 employees
--      with the lowest salaries, excluding employees from the HR department.
SELECT emp_name, department, salary
FROM employees
WHERE department <> 'HR'
ORDER BY salary ASC
LIMIT 3;


-- ============================================================================
-- SECTION 3: QUICK REVISION QUERIES
-- Optional checks to practise the syntax covered today.
-- ============================================================================

-- Check all departments.
SELECT DISTINCT department
FROM employees;

-- Sort employees by salary from highest to lowest.
SELECT emp_name, salary
FROM employees
ORDER BY salary DESC;

-- Show the third and fourth highest salary rows.
SELECT emp_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 2 OFFSET 2;

-- Search for employees whose names end with 'a'.
SELECT *
FROM employees
WHERE emp_name LIKE '%a';

-- Search for employees whose names have 'a' as the second character.
SELECT *
FROM employees
WHERE emp_name LIKE '_a%';


/*
===============================================================================
DAY 1 REVIEW NOTES

Submitted work review:
- Correct after correction: Q1-Q16, Q18 and Q20.
- Q17: The final LIMIT 1 OFFSET 1 query correctly returns the second row
  in salary-descending order for this dataset. DISTINCT is included above
  to express the second distinct salary.
- Q19: The submitted query omitted salary > 60000 and misspelled Bangalore.
  The corrected query above includes all three requested conditions.
- Early syntax/column-name errors were corrected during the session:
  name -> emp_name
  deptartment -> department
  ORDER BY salary DESC
  LIMIT 3 (space required between LIMIT and 3)

Day 1 topics practised:
SELECT, DISTINCT, WHERE, comparison operators, AND, IN, NOT IN, BETWEEN,
LIKE, ORDER BY, DESC, LIMIT and OFFSET.

Next: Day 2 - logical filtering, pattern matching and sorting practice.
===============================================================================
*/
