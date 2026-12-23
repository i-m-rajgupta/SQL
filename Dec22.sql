USE placement_practice;

-- Q1. Create projects.
CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    budget DECIMAL(10,2),
    start_date DATE
);

-- Q2. Create project_members with foreign keys.
CREATE TABLE project_members (
    member_id INT PRIMARY KEY,
    emp_id INT,
    project_id INT,
    CONSTRAINT fk_pm_employee FOREIGN KEY (emp_id)
        REFERENCES employees(emp_id),
    CONSTRAINT fk_pm_project FOREIGN KEY (project_id)
        REFERENCES projects(project_id)
);

-- Q3. Create users with UNIQUE, NOT NULL and CHECK constraints.
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    email VARCHAR(255) UNIQUE,
    username VARCHAR(100) NOT NULL,
    age INT,
    CONSTRAINT chk_users_age CHECK (age >= 18)
);

-- Q4. Create products with DEFAULT values.
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) DEFAULT 0,
    quantity INT DEFAULT 1
);

-- Q5. Composite primary key.
CREATE TABLE course_enrollments (
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    PRIMARY KEY (student_id, course_id)
);

-- Q6. Add phone column.
ALTER TABLE employees
ADD COLUMN phone VARCHAR(15);

-- Q7. Change city column size.
ALTER TABLE employees
MODIFY COLUMN city VARCHAR(100);

-- Q8. Rename phone to contact_number.
ALTER TABLE employees
CHANGE COLUMN phone contact_number VARCHAR(15);

-- Q9. Add UNIQUE constraint.
ALTER TABLE employees
ADD CONSTRAINT uq_employees_contact_number UNIQUE (contact_number);

-- Q10. Remove contact_number (and its associated UNIQUE constraint).
ALTER TABLE employees
DROP COLUMN contact_number;

-- Q11. Insert Ramesh. emp_id is AUTO_INCREMENT, so omit it.
INSERT INTO employees
    (emp_name, age, dept_id, salary, city, joining_date, experience)
VALUES
    ('Ramesh', 29, 1, 62000, 'Bhopal', '2024-01-15', 3);

-- Q12. Insert three employees in one statement (example values).
INSERT INTO employees
    (emp_name, age, dept_id, salary, city, joining_date, experience)
VALUES
    ('Nitin', 25, 1, 48000, 'Bhopal', '2024-02-01', 2),
    ('Asha', 27, 2, 57000, 'Indore', '2023-08-15', 3),
    ('Mohit', 30, 3, 72000, 'Pune', '2022-04-10', 5);

-- Q13. Increase salary by 10% in department 1.
UPDATE employees
SET salary = salary * 1.10
WHERE dept_id = 1;

-- Q14. Change city to Indore for employees earning below 50000.
UPDATE employees
SET city = 'Indore'
WHERE salary < 50000;

-- Q15. Preview, then delete employees with experience below 2.
SELECT emp_id, emp_name, experience
FROM employees
WHERE experience < 2;

DELETE FROM employees
WHERE experience < 2;

-- Q16. Copy employees structure and records.
CREATE TABLE employees_backup LIKE employees;
INSERT INTO employees_backup
SELECT * FROM employees;

-- Q17. Copy only the structure (empty table).
CREATE TABLE employees_empty LIKE employees;

-- Q18. Demonstrate DELETE, TRUNCATE and DROP on separate tables.
CREATE TABLE demo_delete (
    id INT PRIMARY KEY,
    note VARCHAR(50)
);
INSERT INTO demo_delete VALUES (1, 'keep'), (2, 'delete');
DELETE FROM demo_delete WHERE id = 2;
DELETE FROM demo_delete; -- removes remaining rows; table remains

CREATE TABLE demo_truncate (
    id INT PRIMARY KEY,
    note VARCHAR(50)
);
INSERT INTO demo_truncate VALUES (1, 'row one'), (2, 'row two');
TRUNCATE TABLE demo_truncate; -- removes all rows; table remains

CREATE TABLE demo_drop (
    id INT PRIMARY KEY,
    note VARCHAR(50)
);
INSERT INTO demo_drop VALUES (1, 'temporary');
DROP TABLE demo_drop; -- removes the table definition and its data

-- Q19. Create, rename, then add a column with a DEFAULT.
CREATE TABLE test_departments (
    dept_id INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL
);
RENAME TABLE test_departments TO department_archive;
ALTER TABLE department_archive
ADD COLUMN status VARCHAR(20) DEFAULT 'Active';

-- Q20. Composite primary key and ON DELETE CASCADE.
CREATE TABLE employee_projects (
    emp_id INT,
    project_id INT,
    PRIMARY KEY (emp_id, project_id),
    CONSTRAINT fk_ep_employee FOREIGN KEY (emp_id)
        REFERENCES employees(emp_id)
        ON DELETE CASCADE
);

