CREATE DATABASE IF NOT EXISTS placement_practice;
USE placement_practice;

CREATE TABLE IF NOT EXISTS departments (
    dept_id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL,
    location VARCHAR(50) NOT NULL
);

INSERT INTO departments (dept_id, department_name, location) VALUES
(1, 'IT', 'Bangalore'),
(2, 'HR', 'Mumbai'),
(3, 'Finance', 'Pune'),
(4, 'Marketing', 'Jaipur'),
(5, 'Sales', 'Delhi'),
(6, 'Operations', 'Indore')
ON DUPLICATE KEY UPDATE
department_name = VALUES(department_name),
location = VALUES(location);

DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(100) NOT NULL,
    age INT,
    dept_id INT,
    salary DECIMAL(10,2),
    city VARCHAR(50),
    joining_date DATE,
    experience INT,
    CONSTRAINT fk_employee_department
        FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO employees
(emp_id, emp_name, age, dept_id, salary, city, joining_date, experience)
VALUES
(1, 'Amit', 24, 1, 45000, 'Delhi', '2022-01-15', 2),
(2, 'Rahul', 28, 2, 55000, 'Mumbai', '2020-06-10', 5),
(3, 'Priya', 25, 1, 60000, 'Delhi', '2021-03-20', 4),
(4, 'Sneha', 30, 3, 75000, 'Pune', '2019-11-05', 6),
(5, 'Karan', 26, 1, 50000, 'Mumbai', '2023-02-12', 1),
(6, 'Neha', 27, 2, 65000, 'Delhi', '2020-08-18', 5),
(7, 'Arjun', 32, 3, 90000, 'Pune', '2018-04-25', 8),
(8, 'Pooja', 23, 4, 40000, 'Jaipur', '2023-07-01', 1),
(9, 'Vikas', 29, 1, 85000, 'Bangalore', '2019-09-14', 6),
(10, 'Anjali', 26, 4, 48000, 'Delhi', '2022-05-30', 3),
(11, 'Rohit', 35, 3, 100000, 'Mumbai', '2017-02-17', 10),
(12, 'Kavita', 24, 2, 52000, 'Pune', '2022-12-01', 2),
(13, 'Manish', 31, 1, 70000, 'Bangalore', '2020-01-10', 6),
(14, 'Simran', 28, 4, 58000, 'Jaipur', '2021-06-22', 4),
(15, 'Deepak', 27, 3, 68000, 'Delhi', '2021-10-15', 4);

-- Q1. Display employee names and their department names.
SELECT e.emp_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Q2. Display employee names, salaries and department locations.
SELECT e.emp_name, e.salary, d.location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Q3. Display all employees, including employees without a matching department.
SELECT e.emp_id, e.emp_name, d.department_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q4. Display all departments, including departments with no employees.
SELECT d.dept_id, d.department_name, e.emp_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
ORDER BY d.dept_id, e.emp_name;

-- Q5. Display employee names and department names for Finance employees.
SELECT e.emp_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.department_name = 'Finance';

-- Q6. Display employee names, department names and locations
-- for employees whose salary is greater than 60000.
SELECT e.emp_name, d.department_name, d.location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > 60000;

-- Q7. Display the employee count for each department.
SELECT d.department_name, COUNT(e.emp_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;

-- Q8. Display the average salary for each department.
SELECT d.department_name, AVG(e.salary) AS average_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;

-- Q9. Display departments that have more than 2 employees.
SELECT d.department_name, COUNT(e.emp_id) AS employee_count
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
HAVING COUNT(e.emp_id) > 2;

-- Q10. Display employees who work in departments located in Pune.
SELECT e.emp_name, d.department_name, d.location
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Pune';

-- Q11. Display departments that do not have any employees.
SELECT d.dept_id, d.department_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

-- Q12. Display employee names, department names and locations,
-- sorted by salary in descending order.
SELECT e.emp_name, d.department_name, d.location, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.salary DESC;

-- Q13. Display the total salary paid by each department.
SELECT d.department_name, SUM(e.salary) AS total_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;

-- Q14. Display all employees with department details,
-- including employees without a matching department.
SELECT e.emp_id, e.emp_name, e.salary, d.department_name, d.location
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q15. Display employees earning more than their department average,
-- using a JOIN.
SELECT e.emp_id, e.emp_name, d.department_name, e.salary
FROM employees e
INNER JOIN (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
) AS dept_avg ON e.dept_id = dept_avg.dept_id
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > dept_avg.avg_salary;

-- Q16. Display the highest-paid employee(s) in each department.
-- Ties are included.
SELECT e.emp_id, e.emp_name, d.department_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
INNER JOIN (
    SELECT dept_id, MAX(salary) AS max_salary
    FROM employees
    GROUP BY dept_id
) AS dept_max
    ON e.dept_id = dept_max.dept_id
   AND e.salary = dept_max.max_salary
ORDER BY d.dept_id;

-- Q17. Display departments whose total employee salary is greater than 200000.
SELECT d.department_name, SUM(e.salary) AS total_salary
FROM departments d
INNER JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
HAVING SUM(e.salary) > 200000;

-- Q18. Display pairs of employees in the same department.
-- Exclude self-pairs and duplicate pairs.
SELECT e1.emp_name AS employee_1,
       e2.emp_name AS employee_2,
       d.department_name
FROM employees e1
INNER JOIN employees e2
    ON e1.dept_id = e2.dept_id
   AND e1.emp_id < e2.emp_id
INNER JOIN departments d ON e1.dept_id = d.dept_id
ORDER BY d.dept_id, e1.emp_id, e2.emp_id;

-- Q19. Display employees earning more than their own department average,
-- using a correlated subquery.
SELECT e.emp_id, e.emp_name, d.department_name, e.salary
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.dept_id = e.dept_id
);

-- Q20. Display every department with employee count, average salary
-- and maximum salary, including departments with zero employees.
SELECT d.department_name,
       COUNT(e.emp_id) AS employee_count,
       COALESCE(AVG(e.salary), 0) AS average_salary,
       COALESCE(MAX(e.salary), 0) AS maximum_salary
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.department_name
ORDER BY d.dept_id;

-- END OF DAY 06
