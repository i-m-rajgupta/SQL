-- Q1. Find employees earning more than the overall average salary.
SELECT * FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);


-- Q2. Find employees earning the highest salary using a subquery.
SELECT * FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees);

-- Q3. Find employees earning less than the overall average salary.
SELECT * FROM employees
WHERE salary < (SELECT AVG(salary) FROM employees);

-- Q4. Find employees working in the same department as Amit.
SELECT * FROM employees
WHERE department = (
    SELECT department FROM employees WHERE emp_name = 'Amit'
);


-- Q5. Find employees who earn more than Rahul.
SELECT * FROM employees
WHERE salary > (SELECT salary FROM employees WHERE emp_name = 'Rahul');


-- Q6. Find employees who joined after the earliest joining date.
SELECT * FROM employees
WHERE joining_date > (SELECT MIN(joining_date) FROM employees);


-- Q7. Find employees working in departments where average salary > 60000.
SELECT * FROM employees
WHERE department IN (
    SELECT department
    FROM employees
    GROUP BY department
    HAVING AVG(salary) > 60000
);


-- Q8. Find departments having at least one employee earning > 90000, using IN.
SELECT DISTINCT department
FROM employees
WHERE department IN (
    SELECT department FROM employees WHERE salary > 90000
);

-- Q9. Find employees whose salary equals the maximum in their department.
SELECT e.*
FROM employees AS e
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM employees AS e2
    WHERE e2.department = e.department
);


-- Q10. Find employees earning more than their own department's average salary.
SELECT e.*
FROM employees AS e
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees AS e2
    WHERE e2.department = e.department
);

-- Q11. Find employees in cities where at least one Finance employee works.
SELECT * FROM employees
WHERE city IN (
    SELECT city FROM employees WHERE department = 'Finance'
);


-- Q12. Find employees not belonging to Amit's department, using NOT IN.
SELECT * FROM employees
WHERE department NOT IN (
    SELECT department FROM employees WHERE emp_name = 'Amit'
);

-- Q13. Find the second-highest DISTINCT salary using a subquery.
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);


-- Q14. Find employees earning more than the average salary of IT.
SELECT * FROM employees
WHERE salary > (
    SELECT AVG(salary) FROM employees WHERE department = 'IT'
);


-- Q15. Find departments having employees earning more than company average.
SELECT DISTINCT department
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);


-- Q16. Find employees earning more than every HR employee, using ALL.
SELECT * FROM employees
WHERE salary > ALL (
    SELECT salary FROM employees WHERE department = 'HR'
);

-- Q17. Find employees earning more than at least one Finance employee, using ANY.
SELECT * FROM employees
WHERE salary > ANY (
    SELECT salary FROM employees WHERE department = 'Finance'
);

-- Q18. Find employees in departments having more than 3 employees, using IN.
SELECT * FROM employees
WHERE department IN (
    SELECT department
    FROM employees
    GROUP BY department
    HAVING COUNT(*) > 3
);


-- Q19. Find employees whose department has an employee with experience >= 8,
-- using EXISTS.
SELECT e.*
FROM employees AS e
WHERE EXISTS (
    SELECT 1
    FROM employees AS e2
    WHERE e2.department = e.department
      AND e2.experience >= 8
);


-- Q20. Find employees earning the second-highest DISTINCT salary
-- in their department, using a correlated subquery.
SELECT e.*
FROM employees AS e
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM employees AS e2
    WHERE e2.department = e.department
      AND e2.salary < (
          SELECT MAX(e3.salary)
          FROM employees AS e3
          WHERE e3.department = e.department
      )
);

