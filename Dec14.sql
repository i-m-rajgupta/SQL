-- EASY | QUESTIONS 1-8

-- Q1. Find employees whose salary is not equal to 50,000.
SELECT * FROM employees WHERE salary <> 50000;

-- Q2. Find employees who live in Delhi, Mumbai or Pune.
SELECT * FROM employees WHERE city IN ('Delhi', 'Mumbai', 'Pune');

-- Q3. Find employees whose age is between 25 and 30.
SELECT * FROM employees WHERE age BETWEEN 25 AND 30;

-- Q4. Find employees whose names end with the letter 'a'.
SELECT * FROM employees WHERE emp_name LIKE '%a';

-- Q5. Find employees whose names contain exactly five characters.
SELECT * FROM employees WHERE emp_name LIKE '_____';

-- Q6. Find employees who do not live in Delhi or Mumbai.
SELECT * FROM employees WHERE city NOT IN ('Delhi', 'Mumbai');

-- Q7. Find employees whose joining date is after January 1, 2021.
SELECT * FROM employees WHERE joining_date > '2021-01-01';

-- Q8. Display unique cities in alphabetical order.
SELECT DISTINCT city FROM employees ORDER BY city ASC;

-- MEDIUM | QUESTIONS 9-12

-- Q9. Find employees whose names start with 'A' and end with 't'.
SELECT * FROM employees WHERE emp_name LIKE 'A%t';

-- Q10. Find employees whose second character in their name is 'a'.
SELECT * FROM employees WHERE emp_name LIKE '_a%';

-- Q11. Find employees whose salary is outside the range of 50,000 to 80,000.
SELECT * FROM employees WHERE salary NOT BETWEEN 50000 AND 80000;

-- Q12. Find employees who belong to IT or HR but do not live in Mumbai.
SELECT * FROM employees
WHERE department IN ('IT', 'HR') AND city <> 'Mumbai';

-- MEDIUM | QUESTIONS 13-16

-- Q13. Display employees sorted by department in ascending order
--      and salary in descending order.
SELECT * FROM employees
ORDER BY department ASC, salary DESC;

-- Q14. Display the next five highest-paid employees after skipping the first five.
SELECT * FROM employees
ORDER BY salary DESC
LIMIT 5 OFFSET 5;

-- Q15. Find employees whose joining date is in the year 2022
--      without using date functions.
SELECT * FROM employees
WHERE joining_date LIKE '2022%';

-- Q16. Find employees whose salary is greater than 50,000
--      and whose city information is not NULL.
SELECT * FROM employees
WHERE salary > 50000 AND city IS NOT NULL;

-- HARD | QUESTIONS 17-20

-- Q17. Find the third-highest distinct salary without using
--      aggregate functions or subqueries.
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 2;

-- Q18. Find the second-highest-paid employee in the Finance department.
SELECT * FROM employees
WHERE department = 'Finance'
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

-- Q19. Find employees who belong to IT and earn more than 60,000,
--      or belong to HR and have at least 4 years of experience.
--      Sort by salary descending.
SELECT * FROM employees
WHERE (department = 'IT' AND salary > 60000)
   OR (department = 'HR' AND experience >= 4)
ORDER BY salary DESC;

-- Q20. Display the fourth to seventh highest-paid employees,
--      excluding HR employees. If two employees have the same salary,
--      sort them by employee ID in ascending order.
SELECT * FROM employees
WHERE department <> 'HR'
ORDER BY salary DESC, emp_id ASC
LIMIT 4 OFFSET 3;
