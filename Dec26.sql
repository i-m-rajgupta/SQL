USE placement_practice;

-- Q1. Create a normal index on emp_name.
CREATE INDEX idx_employee_name ON employees(emp_name);

-- Q2. Create an index on salary.
CREATE INDEX idx_employee_salary ON employees(salary);

-- Q3. Create a composite index on dept_id and salary.
CREATE INDEX idx_dept_salary ON employees(dept_id, salary);

-- Q4. Create a UNIQUE index on email in a separate test table.
CREATE TABLE IF NOT EXISTS test_users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL
);
CREATE UNIQUE INDEX idx_test_users_email ON test_users(email);

-- Q5. Drop idx_employee_name.
DROP INDEX idx_employee_name ON employees;

-- Q6. EXPLAIN a query filtering salary > 60000.
EXPLAIN
SELECT emp_id, emp_name, salary
FROM employees
WHERE salary > 60000;
-- MySQL may choose a table scan on a small table even if an index exists.

-- Q7. EXPLAIN a query filtering by dept_id and salary.
EXPLAIN
SELECT emp_id, emp_name, dept_id, salary
FROM employees
WHERE dept_id = 1 AND salary > 50000;
-- idx_dept_salary can support this query via its leftmost column.

-- Q8. Compare equality filtering and YEAR(joining_date) filtering.
EXPLAIN
SELECT * FROM employees WHERE salary = 60000;

EXPLAIN
SELECT * FROM employees WHERE YEAR(joining_date) = 2022;

-- Prefer a sargable date range over applying YEAR() to the column.
EXPLAIN
SELECT * FROM employees
WHERE joining_date >= '2022-01-01'
  AND joining_date < '2023-01-01';

-- Q9. Procedure: display employees for a supplied department ID.
DROP PROCEDURE IF EXISTS get_employee_by_dept;
DELIMITER $$
CREATE PROCEDURE get_employee_by_dept(IN p_dept_id INT)
BEGIN
    SELECT emp_id, emp_name, dept_id, salary, city
    FROM employees
    WHERE dept_id = p_dept_id
    ORDER BY emp_id;
END $$
DELIMITER ;
-- Example: CALL get_employee_by_dept(1);

-- Q10. Procedure with IN department ID and OUT employee count.
DROP PROCEDURE IF EXISTS get_employee_count;
DELIMITER $$
CREATE PROCEDURE get_employee_count(
    IN p_dept_id INT,
    OUT p_count INT
)
BEGIN
    SELECT COUNT(*) INTO p_count
    FROM employees
    WHERE dept_id = p_dept_id;
END $$
DELIMITER ;
-- Example:
-- CALL get_employee_count(1, @employee_count);
-- SELECT @employee_count;

-- Q11. Procedure to increase an employee's salary by a percentage.
-- Creating the procedure does not change any salary; CALL is commented out.
DROP PROCEDURE IF EXISTS increase_salary;
DELIMITER $$
CREATE PROCEDURE increase_salary(
    IN p_emp_id INT,
    IN p_percentage DECIMAL(5,2)
)
BEGIN
    IF p_percentage < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Percentage cannot be negative';
    ELSEIF NOT EXISTS (SELECT 1 FROM employees WHERE emp_id = p_emp_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Employee ID not found';
    ELSE
        UPDATE employees
        SET salary = salary * (1 + p_percentage / 100)
        WHERE emp_id = p_emp_id;
    END IF;
END $$
DELIMITER ;
-- Example only; this modifies data:
-- CALL increase_salary(1, 10.00);

-- Q12. Procedure returning a salary category through an OUT parameter.
DROP PROCEDURE IF EXISTS get_salary_category;
DELIMITER $$
CREATE PROCEDURE get_salary_category(
    IN p_emp_id INT,
    OUT p_category VARCHAR(30)
)
BEGIN
    SET p_category = NULL;
    SELECT CASE
        WHEN salary >= 80000 THEN 'High Salary'
        WHEN salary >= 50000 THEN 'Medium Salary'
        ELSE 'Low Salary'
    END
    INTO p_category
    FROM employees
    WHERE emp_id = p_emp_id;

    IF p_category IS NULL THEN
        SET p_category = 'Not Found';
    END IF;
END $$
DELIMITER ;
-- Example:
-- CALL get_salary_category(1, @category);
-- SELECT @category;

-- Q13. Audit table and AFTER INSERT trigger for employees.
CREATE TABLE IF NOT EXISTS employee_audit (
    audit_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    action_type VARCHAR(30) NOT NULL,
    old_salary DECIMAL(10,2) NULL,
    new_salary DECIMAL(10,2) NULL,
    action_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
DROP TRIGGER IF EXISTS trg_employee_after_insert;
DELIMITER $$
CREATE TRIGGER trg_employee_after_insert
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employee_audit(emp_id, action_type, old_salary, new_salary)
    VALUES (NEW.emp_id, 'INSERT', NULL, NEW.salary);
END $$
DELIMITER ;

-- Q14. AFTER UPDATE trigger to record old and new salary.
DROP TRIGGER IF EXISTS trg_employee_salary_update;
DELIMITER $$
CREATE TRIGGER trg_employee_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NOT (OLD.salary <=> NEW.salary) THEN
        INSERT INTO employee_audit(emp_id, action_type, old_salary, new_salary)
        VALUES (NEW.emp_id, 'SALARY_UPDATE', OLD.salary, NEW.salary);
    END IF;
END $$
DELIMITER ;

-- Q15. Separate test table and BEFORE DELETE trigger preventing
-- deletion when status is 'Active'.
CREATE TABLE IF NOT EXISTS test_records (
    record_id INT PRIMARY KEY,
    record_name VARCHAR(100),
    status VARCHAR(20)
);
INSERT INTO test_records(record_id, record_name, status)
VALUES (1, 'Active sample', 'Active'),
       (2, 'Inactive sample', 'Inactive')
ON DUPLICATE KEY UPDATE
    record_name = VALUES(record_name),
    status = VALUES(status);

DROP TRIGGER IF EXISTS trg_prevent_active_delete;
DELIMITER $$
CREATE TRIGGER trg_prevent_active_delete
BEFORE DELETE ON test_records
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot delete an active record';
    END IF;
END $$
DELIMITER ;
-- Expected to fail:
-- DELETE FROM test_records WHERE record_id = 1;
-- Allowed:
-- DELETE FROM test_records WHERE record_id = 2;

-- Q16. Composite index on dept_id and joining_date.
CREATE INDEX idx_dept_joining_date ON employees(dept_id, joining_date);

-- Supported through the leftmost prefix:
EXPLAIN SELECT * FROM employees WHERE dept_id = 1;
EXPLAIN SELECT * FROM employees
WHERE dept_id = 1 AND joining_date >= '2021-01-01';

-- No dept_id condition: composite index is not an efficient
-- lookup for joining_date alone (leftmost-prefix rule).
EXPLAIN SELECT * FROM employees
WHERE joining_date >= '2021-01-01';

-- Q17. EXPLAIN ANALYZE before and after adding a city index.
EXPLAIN ANALYZE
SELECT * FROM employees WHERE city = 'Delhi';

CREATE INDEX idx_employee_city ON employees(city);

EXPLAIN ANALYZE
SELECT * FROM employees WHERE city = 'Delhi';
-- Compare actual timing, rows and iterator details. With a tiny table,
-- the optimizer may still prefer a table scan. EXPLAIN ANALYZE executes
-- the SELECT statement.

-- Q18. Procedure: display employees above a minimum salary and return count.
DROP PROCEDURE IF EXISTS get_employees_above_salary;
DELIMITER $$
CREATE PROCEDURE get_employees_above_salary(
    IN p_min_salary DECIMAL(10,2),
    OUT p_count INT
)
BEGIN
    SELECT emp_id, emp_name, salary, dept_id
    FROM employees
    WHERE salary >= p_min_salary
    ORDER BY salary DESC, emp_id;

    SELECT COUNT(*) INTO p_count
    FROM employees
    WHERE salary >= p_min_salary;
END $$
DELIMITER ;
-- Example:
-- CALL get_employees_above_salary(60000, @matched_count);
-- SELECT @matched_count;

-- Q19. Trigger auditing employee department changes.
CREATE TABLE IF NOT EXISTS employee_department_audit (
    audit_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    old_dept_id INT NULL,
    new_dept_id INT NULL,
    action_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
DROP TRIGGER IF EXISTS trg_employee_department_update;
DELIMITER $$
CREATE TRIGGER trg_employee_department_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF NOT (OLD.dept_id <=> NEW.dept_id) THEN
        INSERT INTO employee_department_audit(emp_id, old_dept_id, new_dept_id)
        VALUES (NEW.emp_id, OLD.dept_id, NEW.dept_id);
    END IF;
END $$
DELIMITER ;

-- Q20. One-million-row optimization scenario.
-- Diagnose the query:
EXPLAIN
SELECT emp_id, emp_name, salary
FROM employees
WHERE dept_id = 1 AND salary > 60000
ORDER BY salary DESC;

-- idx_dept_salary (dept_id, salary) may help filter this query.
-- Check access type, possible_keys, key, estimated rows and Extra.
-- On a large table, compare plans and timings before/after indexing.
-- Too many indexes consume storage and slow INSERT/UPDATE/DELETE because
-- each affected index must also be maintained. Add only indexes justified
-- by frequent query patterns and measured execution plans.

-- END OF DAY 14 SOLUTIONS
