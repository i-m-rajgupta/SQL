-- MYSQL PLACEMENT PRACTICE - DAY 15 SOLUTIONS
-- Views, Stored Functions, Cursors, Dynamic SQL, Advanced Queries
-- MySQL 8.0 | Database: placement_practice
-- Review before execution. Q5 update and procedure calls are examples only.
USE placement_practice;

-- Q1. View containing IT employees only.
CREATE OR REPLACE VIEW it_employees AS
SELECT e.emp_id,e.emp_name,e.age,e.salary,e.city,e.joining_date
FROM employees e JOIN departments d ON e.dept_id=d.dept_id
WHERE d.department_name='IT';
SELECT * FROM it_employees;

-- Q2. Employee name, salary and department view.
CREATE OR REPLACE VIEW employee_salary_view AS
SELECT e.emp_id,e.emp_name,e.salary,d.department_name
FROM employees e JOIN departments d ON e.dept_id=d.dept_id;
SELECT * FROM employee_salary_view;

-- Q3. Employees earning more than 60000 using the view.
SELECT * FROM employee_salary_view WHERE salary>60000 ORDER BY salary DESC;

-- Q4. Department-wise count and average, including empty departments.
CREATE OR REPLACE VIEW department_salary_summary AS
SELECT d.dept_id,d.department_name,COUNT(e.emp_id) AS employee_count,
       COALESCE(ROUND(AVG(e.salary),2),0) AS average_salary
FROM departments d LEFT JOIN employees e ON d.dept_id=e.dept_id
GROUP BY d.dept_id,d.department_name;
SELECT * FROM department_salary_summary ORDER BY dept_id;

-- Q5. Simple updatable view. UPDATE example intentionally commented out.
CREATE OR REPLACE VIEW employee_city_view AS
SELECT emp_id,emp_name,city FROM employees;
-- Example (changes employee 1's city if executed):
-- UPDATE employee_city_view SET city='Bhopal' WHERE emp_id=1;
-- Verify: SELECT emp_id,emp_name,city FROM employees WHERE emp_id=1;

-- Q6. Function: monthly salary to annual salary.
DROP FUNCTION IF EXISTS get_annual_salary;
DELIMITER $$
CREATE FUNCTION get_annual_salary(p_monthly_salary DECIMAL(10,2))
RETURNS DECIMAL(12,2) DETERMINISTIC NO SQL
BEGIN
    RETURN p_monthly_salary*12;
END $$
DELIMITER ;
SELECT get_annual_salary(50000) AS annual_salary;

-- Q7. Function: experience level.
DROP FUNCTION IF EXISTS get_experience_level;
DELIMITER $$
CREATE FUNCTION get_experience_level(p_experience INT)
RETURNS VARCHAR(20) DETERMINISTIC NO SQL
BEGIN
    RETURN CASE
      WHEN p_experience IS NULL THEN 'Unknown'
      WHEN p_experience<=2 THEN 'Beginner'
      WHEN p_experience<=5 THEN 'Intermediate'
      ELSE 'Experienced' END;
END $$
DELIMITER ;
SELECT emp_name,experience,get_experience_level(experience) AS experience_level
FROM employees;

-- Q8. Function: employee name from employee ID.
DROP FUNCTION IF EXISTS get_employee_name;
DELIMITER $$
CREATE FUNCTION get_employee_name(p_emp_id INT)
RETURNS VARCHAR(100) READS SQL DATA
BEGIN
    DECLARE v_name VARCHAR(100) DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_name=NULL;
    SELECT emp_name INTO v_name FROM employees WHERE emp_id=p_emp_id;
    RETURN v_name;
END $$
DELIMITER ;
SELECT get_employee_name(1) AS employee_name;

-- Q9. Function: total salary for a department.
DROP FUNCTION IF EXISTS get_department_salary;
DELIMITER $$
CREATE FUNCTION get_department_salary(p_dept_id INT)
RETURNS DECIMAL(14,2) READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(14,2) DEFAULT 0;
    SELECT COALESCE(SUM(salary),0) INTO v_total
    FROM employees WHERE dept_id=p_dept_id;
    RETURN v_total;
END $$
DELIMITER ;
SELECT dept_id,department_name,get_department_salary(dept_id) AS total_salary
FROM departments;

-- Q10. Function: larger of two numbers.
DROP FUNCTION IF EXISTS get_larger_number;
DELIMITER $$
CREATE FUNCTION get_larger_number(p_num1 DECIMAL(12,2),p_num2 DECIMAL(12,2))
RETURNS DECIMAL(12,2) DETERMINISTIC NO SQL
BEGIN
    RETURN GREATEST(p_num1,p_num2);
END $$
DELIMITER ;
SELECT get_larger_number(45,78) AS larger_number;

-- Q11. Cursor: fetch employee names and return them in order.
DROP PROCEDURE IF EXISTS cursor_display_employee_names;
DELIMITER $$
CREATE PROCEDURE cursor_display_employee_names()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_name VARCHAR(100);
    DECLARE emp_cursor CURSOR FOR SELECT emp_name FROM employees ORDER BY emp_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    DROP TEMPORARY TABLE IF EXISTS cursor_employee_names;
    CREATE TEMPORARY TABLE cursor_employee_names(
      row_no INT AUTO_INCREMENT PRIMARY KEY, employee_name VARCHAR(100));
    OPEN emp_cursor;
    read_loop: LOOP
      FETCH emp_cursor INTO v_name;
      IF v_done=1 THEN LEAVE read_loop; END IF;
      INSERT INTO cursor_employee_names(employee_name) VALUES(v_name);
    END LOOP;
    CLOSE emp_cursor;
    SELECT employee_name FROM cursor_employee_names ORDER BY row_no;
    DROP TEMPORARY TABLE cursor_employee_names;
END $$
DELIMITER ;
-- CALL cursor_display_employee_names();

-- Q12. Cursor: calculate total salary.
DROP PROCEDURE IF EXISTS cursor_total_salary;
DELIMITER $$
CREATE PROCEDURE cursor_total_salary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_total DECIMAL(14,2) DEFAULT 0;
    DECLARE sal_cursor CURSOR FOR SELECT salary FROM employees;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    OPEN sal_cursor;
    read_loop: LOOP
      FETCH sal_cursor INTO v_salary;
      IF v_done=1 THEN LEAVE read_loop; END IF;
      SET v_total=v_total+COALESCE(v_salary,0);
    END LOOP;
    CLOSE sal_cursor;
    SELECT v_total AS total_salary;
END $$
DELIMITER ;
-- CALL cursor_total_salary();

-- Q13. Cursor: count employees earning more than 60000.
DROP PROCEDURE IF EXISTS cursor_count_high_earners;
DELIMITER $$
CREATE PROCEDURE cursor_count_high_earners()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_count INT DEFAULT 0;
    DECLARE emp_cursor CURSOR FOR
      SELECT emp_id FROM employees WHERE salary>60000;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    OPEN emp_cursor;
    read_loop: LOOP
      FETCH emp_cursor INTO v_id;
      IF v_done=1 THEN LEAVE read_loop; END IF;
      SET v_count=v_count+1;
    END LOOP;
    CLOSE emp_cursor;
    SELECT v_count AS employees_above_60000;
END $$
DELIMITER ;
-- CALL cursor_count_high_earners();

-- Q14. Cursor: employee names and salary categories.
DROP PROCEDURE IF EXISTS cursor_salary_categories;
DELIMITER $$
CREATE PROCEDURE cursor_salary_categories()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_name VARCHAR(100);
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_category VARCHAR(20);
    DECLARE emp_cursor CURSOR FOR
      SELECT emp_name,salary FROM employees ORDER BY emp_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done=1;
    DROP TEMPORARY TABLE IF EXISTS cursor_salary_results;
    CREATE TEMPORARY TABLE cursor_salary_results(
      row_no INT AUTO_INCREMENT PRIMARY KEY,
      employee_name VARCHAR(100),salary DECIMAL(10,2),salary_category VARCHAR(20));
    OPEN emp_cursor;
    read_loop: LOOP
      FETCH emp_cursor INTO v_name,v_salary;
      IF v_done=1 THEN LEAVE read_loop; END IF;
      SET v_category=CASE WHEN v_salary>=80000 THEN 'High'
                          WHEN v_salary>=50000 THEN 'Medium'
                          ELSE 'Low' END;
      INSERT INTO cursor_salary_results(employee_name,salary,salary_category)
      VALUES(v_name,v_salary,v_category);
    END LOOP;
    CLOSE emp_cursor;
    SELECT employee_name,salary,salary_category
    FROM cursor_salary_results ORDER BY row_no;
    DROP TEMPORARY TABLE cursor_salary_results;
END $$
DELIMITER ;
-- CALL cursor_salary_categories();

-- Q15. Dynamic SQL with a strict table-name allowlist.
DROP PROCEDURE IF EXISTS display_allowed_table;
DELIMITER $$
CREATE PROCEDURE display_allowed_table(IN p_table_name VARCHAR(64))
BEGIN
    IF p_table_name='employees' THEN
      SET @dynamic_sql='SELECT * FROM employees';
    ELSEIF p_table_name='departments' THEN
      SET @dynamic_sql='SELECT * FROM departments';
    ELSE
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Table is not allowed';
    END IF;
    PREPARE stmt FROM @dynamic_sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END $$
DELIMITER ;
-- CALL display_allowed_table('employees');
-- CALL display_allowed_table('departments');

-- Q16. Dynamic SQL with bound parameters for department and salary.
DROP PROCEDURE IF EXISTS dynamic_employee_search;
DELIMITER $$
CREATE PROCEDURE dynamic_employee_search(IN p_dept_id INT,IN p_min_salary DECIMAL(10,2))
BEGIN
    SET @search_dept_id=p_dept_id;
    SET @search_min_salary=p_min_salary;
    SET @dynamic_sql='SELECT emp_id,emp_name,dept_id,salary
                      FROM employees WHERE dept_id=? AND salary>=?
                      ORDER BY salary DESC';
    PREPARE stmt FROM @dynamic_sql;
    EXECUTE stmt USING @search_dept_id,@search_min_salary;
    DEALLOCATE PREPARE stmt;
END $$
DELIMITER ;
-- CALL dynamic_employee_search(1,50000);

-- Q17. Employees earning more than their own department average.
SELECT e.emp_id,e.emp_name,e.dept_id,e.salary,a.average_salary
FROM employees e
JOIN (SELECT dept_id,AVG(salary) AS average_salary
      FROM employees GROUP BY dept_id) a ON e.dept_id=a.dept_id
WHERE e.salary>a.average_salary
ORDER BY e.dept_id,e.salary DESC;

-- Q18. Department with the highest total salary expenditure.
SELECT d.dept_id,d.department_name,SUM(e.salary) AS total_salary
FROM departments d JOIN employees e ON d.dept_id=e.dept_id
GROUP BY d.dept_id,d.department_name
ORDER BY total_salary DESC
LIMIT 1;

-- Q19. Third-highest distinct salary using DENSE_RANK.
WITH salary_ranks AS (
    SELECT salary,DENSE_RANK() OVER(ORDER BY salary DESC) AS salary_rank
    FROM employees
)
SELECT DISTINCT salary AS third_highest_salary
FROM salary_ranks WHERE salary_rank=3;

-- Q20. Department-wise report including departments with no employees.
SELECT d.department_name,
       COUNT(e.emp_id) AS total_employees,
       COALESCE(MAX(e.salary),0) AS highest_salary,
       COALESCE(MIN(e.salary),0) AS lowest_salary,
       COALESCE(ROUND(AVG(e.salary),2),0) AS average_salary,
       COALESCE(SUM(e.salary),0) AS total_salary_expenditure
FROM departments d LEFT JOIN employees e ON d.dept_id=e.dept_id
GROUP BY d.dept_id,d.department_name
ORDER BY d.dept_id;

-- END OF DAY 15 SOLUTIONS
