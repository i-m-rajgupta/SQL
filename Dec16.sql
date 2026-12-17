-- Q1. Display each department and its total number of employees.
SELECT department, COUNT(*) AS employee_count
FROM employees
GROUP BY department;


-- Q2. Display each department and its average salary.
SELECT department, AVG(salary) AS average_salary
FROM employees
GROUP BY department;


-- Q3. Display each city and the total salary paid to employees living there.
SELECT city, SUM(salary) AS total_salary
FROM employees
GROUP BY city;


-- Q4. Find the maximum salary in each department.
SELECT department, MAX(salary) AS maximum_salary
FROM employees
GROUP BY department;


-- Q5. Find the minimum experience in each department.
SELECT department, MIN(experience) AS minimum_experience
FROM employees
GROUP BY department;


-- Q6. Display each department and its total salary,
-- sorted by total salary in descending order.
SELECT department, SUM(salary) AS total_salary
FROM employees
GROUP BY department
ORDER BY total_salary DESC;


-- Q7. Display departments having more than 3 employees.
SELECT department, COUNT(*) AS employee_count
FROM employees
GROUP BY department
HAVING COUNT(*) > 3;


-- Q8. Display departments where the average salary is greater than 60000.
SELECT department, AVG(salary) AS average_salary
FROM employees
GROUP BY department
HAVING AVG(salary) > 60000;


-- Q9. Find cities having at least 2 employees.
SELECT city, COUNT(*) AS employee_count
FROM employees
GROUP BY city
HAVING COUNT(*) >= 2;


-- Q10. Display departments where the total salary exceeds 200000.
SELECT department, SUM(salary) AS total_salary
FROM employees
GROUP BY department
HAVING SUM(salary) > 200000;

-- Q11. Find departments where the maximum salary is greater than 80000.
SELECT department, MAX(salary) AS maximum_salary
FROM employees
GROUP BY department
HAVING MAX(salary) > 80000;


-- Q12. Display cities where the average employee age is greater than 27.
SELECT city, AVG(age) AS average_age
FROM employees
GROUP BY city
HAVING AVG(age) > 27;

-- Q13. Find departments having at least 2 employees
-- with experience greater than or equal to 5 years.
-- WHERE filters individual employees before grouping.
SELECT department, COUNT(*) AS experienced_employees
FROM employees
WHERE experience >= 5
GROUP BY department
HAVING COUNT(*) >= 2;


-- Q14. Display departments where the minimum salary is greater than 45000.
SELECT department, MIN(salary) AS minimum_salary
FROM employees
GROUP BY department
HAVING MIN(salary) > 45000;


-- Q15. Find departments having more than 2 employees
-- and an average salary greater than 60000.
SELECT department,
       COUNT(*) AS employee_count,
       AVG(salary) AS average_salary
FROM employees
GROUP BY department
HAVING COUNT(*) > 2
   AND AVG(salary) > 60000;


-- Q16. Display cities where the total salary is greater than 100000,
-- sorted by total salary in descending order.
SELECT city, SUM(salary) AS total_salary
FROM employees
GROUP BY city
HAVING SUM(salary) > 100000
ORDER BY total_salary DESC;


-- Q17. Find departments where the difference between
-- maximum and minimum salary is greater than 30000.
SELECT department,
       MAX(salary) - MIN(salary) AS salary_difference
FROM employees
GROUP BY department
HAVING MAX(salary) - MIN(salary) > 30000;


-- Q18. Display departments having at least 2 employees
-- earning more than 60000.
-- COUNT(CASE WHEN ...) counts only rows satisfying the condition.
SELECT department,
       COUNT(CASE WHEN salary > 60000 THEN 1 END) AS high_earners
FROM employees
GROUP BY department
HAVING COUNT(CASE WHEN salary > 60000 THEN 1 END) >= 2;


-- Q19. Find cities where the number of employees is greater than 2
-- and average salary is greater than 50000.
SELECT city,
       COUNT(*) AS employee_count,
       AVG(salary) AS average_salary
FROM employees
GROUP BY city
HAVING COUNT(*) > 2
   AND AVG(salary) > 50000;


-- Q20. Display departments where total salary is greater than 150000,
-- but exclude departments whose average experience is less than 4.
SELECT department,
       SUM(salary) AS total_salary,
       AVG(experience) AS average_experience
FROM employees
GROUP BY department
HAVING SUM(salary) > 150000
   AND AVG(experience) >= 4;
