-- EASY | QUESTIONS 1-8
-- Q1. Count the total number of employees.
SELECT COUNT(*) AS total_employees
FROM employees;

-- Q2. Find the total salary paid to all employees.
SELECT SUM(salary) AS total_salary
FROM employees;

-- Q3. Find the average salary of all employees.
SELECT AVG(salary) AS average_salary
FROM employees;

-- Q4. Find the highest salary in the company.
SELECT MAX(salary) AS highest_salary
FROM employees;

-- Q5. Find the lowest salary in the company.
SELECT MIN(salary) AS lowest_salary
FROM employees;

-- Q6. Count how many employees work in the IT department.
SELECT COUNT(*) AS it_employees
FROM employees
WHERE department = 'IT';

-- Q7. Find the total salary paid to employees working in the Finance department.
SELECT SUM(salary) AS finance_total_salary
FROM employees
WHERE department = 'Finance';

-- Q8. Find the average age of all employees.
SELECT AVG(age) AS average_age
FROM employees;


-- MEDIUM | QUESTIONS 9-14

-- Q9. Count the number of employees in each department.
SELECT department, COUNT(*) AS total_employees
FROM employees
GROUP BY department;

-- Q10. Find the average salary of employees living in Delhi.
SELECT AVG(salary) AS average_salary
FROM employees
WHERE city = 'Delhi';

-- Q11. Find the highest salary among employees working in the HR department.
SELECT MAX(salary) AS highest_hr_salary
FROM employees
WHERE department = 'HR';

-- Q12. Find the minimum experience among IT employees.
SELECT MIN(experience) AS minimum_experience
FROM employees
WHERE department = 'IT';

-- Q13. Find the total number of employees whose salary is greater than 60,000.
SELECT COUNT(*) AS total_employees
FROM employees
WHERE salary > 60000;

-- Q14. Find the average salary of employees who joined after January 1, 2021.
SELECT AVG(salary) AS average_salary
FROM employees
WHERE joining_date > '2021-01-01';


-- HARD | QUESTIONS 15-20

-- Q15. Count the number of distinct departments in the employees table.
SELECT COUNT(DISTINCT department) AS total_departments
FROM employees;

-- Q16. Find the second-highest distinct salary using aggregate functions only
--      (no ORDER BY, LIMIT, or subqueries).
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- or 

SELECT MAX(
    CASE
        WHEN salary < (SELECT MAX(salary) FROM employees)
        THEN salary
    END
) AS second_highest_salary
FROM employees;

-- Q17. Find the difference between the highest and lowest salaries.
SELECT MAX(salary) - MIN(salary) AS salary_difference
FROM employees;

-- Q18. Find the total salary paid to employees whose experience is at least
--      5 years and who live in Delhi or Mumbai.
SELECT SUM(salary) AS total_salary
FROM employees
WHERE experience >= 5
AND city IN ('Delhi', 'Mumbai');

-- Q19. Count employees whose names start with the letter 'A' or 'S'.
SELECT COUNT(*) AS total_employees
FROM employees
WHERE emp_name LIKE 'A%'
   OR emp_name LIKE 'S%';

-- Q20. Find the average salary of employees excluding the HR department
--      and employees earning less than 50,000.
SELECT AVG(salary) AS average_salary
FROM employees
WHERE department <> 'HR'
AND salary >= 50000;