-- Q1. Create bank_accounts and insert sample accounts.
CREATE TABLE IF NOT EXISTS bank_accounts (
  account_id INT PRIMARY KEY,
  account_holder VARCHAR(100) NOT NULL,
  balance DECIMAL(12,2) NOT NULL DEFAULT 0,
  CHECK (balance >= 0)
) ENGINE=InnoDB;

INSERT IGNORE INTO bank_accounts VALUES
(1,'Amit',10000.00),(2,'Priya',15000.00),(3,'Rahul',20000.00);
SELECT * FROM bank_accounts ORDER BY account_id;

-- Q2. Add 5000 to account 1 inside a transaction.
START TRANSACTION;
UPDATE bank_accounts SET balance=balance+5000 WHERE account_id=1;
SELECT * FROM bank_accounts WHERE account_id=1;
-- Q3. Commit Q2 and verify.
COMMIT;
SELECT * FROM bank_accounts WHERE account_id=1;

-- Q4. Deduct 2000, then undo it.
START TRANSACTION;
UPDATE bank_accounts SET balance=balance-2000 WHERE account_id=1;
SELECT * FROM bank_accounts WHERE account_id=1;
ROLLBACK;
SELECT * FROM bank_accounts WHERE account_id=1;

-- Q5. COMMIT saves current transaction changes; ROLLBACK cancels
-- uncommitted changes. Examples:
START TRANSACTION;
UPDATE bank_accounts SET balance=balance+100 WHERE account_id=1;
COMMIT;
START TRANSACTION;
UPDATE bank_accounts SET balance=balance+100 WHERE account_id=1;
ROLLBACK;

-- Q6. Roll back both updates because both occur after savepoint sp1.
START TRANSACTION;
SAVEPOINT sp1;
UPDATE bank_accounts SET balance=balance+1000 WHERE account_id=1;
SAVEPOINT sp2;
UPDATE bank_accounts SET balance=balance+2000 WHERE account_id=2;
ROLLBACK TO SAVEPOINT sp1;
SELECT * FROM bank_accounts WHERE account_id IN (1,2);
COMMIT;

-- Q7. A later ROLLBACK cannot undo an earlier COMMIT.
START TRANSACTION;
UPDATE bank_accounts SET balance=balance+500 WHERE account_id=1;
COMMIT;
SELECT * FROM bank_accounts WHERE account_id=1;
ROLLBACK; -- no active transaction to undo

-- Q8. Basic atomic transfer. Assumes accounts exist and source has funds.
START TRANSACTION;
UPDATE bank_accounts SET balance=balance-3000
WHERE account_id=1 AND balance>=3000;
UPDATE bank_accounts SET balance=balance+3000 WHERE account_id=2;
COMMIT;
SELECT * FROM bank_accounts WHERE account_id IN (1,2);

-- Q9. Conditional transfer with validation and rollback on SQL error.
DROP PROCEDURE IF EXISTS transfer_if_funded;
DELIMITER //
CREATE PROCEDURE transfer_if_funded()
BEGIN
  DECLARE v_balance DECIMAL(12,2);
  DECLARE v_count INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT COUNT(*) INTO v_count FROM bank_accounts
    WHERE account_id IN (1,2) FOR UPDATE;
  IF v_count <> 2 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Account not found';
  END IF;
  SELECT balance INTO v_balance FROM bank_accounts
    WHERE account_id=1 FOR UPDATE;
  IF v_balance < 2000 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Insufficient balance';
  END IF;
  UPDATE bank_accounts SET balance=balance-2000 WHERE account_id=1;
  UPDATE bank_accounts SET balance=balance+2000 WHERE account_id=2;
  COMMIT;
END //
DELIMITER ;
-- Run when ready: CALL transfer_if_funded();

-- Q10. Keep first two updates and undo only the third.
START TRANSACTION;
UPDATE bank_accounts SET balance=balance+100 WHERE account_id=1;
SAVEPOINT after_first;
UPDATE bank_accounts SET balance=balance+200 WHERE account_id=2;
SAVEPOINT after_second;
UPDATE bank_accounts SET balance=balance+300 WHERE account_id=3;
ROLLBACK TO SAVEPOINT after_second;
SELECT * FROM bank_accounts WHERE account_id IN (1,2,3);
COMMIT;

-- Q11. ACID:
-- Atomicity: debit and credit both succeed or both fail.
-- Consistency: constraints/business rules remain valid.
-- Isolation: concurrent transactions do not expose partial work.
-- Durability: committed changes persist across failures/restarts,
-- subject to database durability configuration.

-- Q12. The supplied rows have atomic column values and no repeating
-- groups, so they already satisfy basic 1NF. A normalized design:
CREATE TABLE IF NOT EXISTS norm_students_1nf (
 student_id INT PRIMARY KEY, student_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS norm_courses_1nf (
 course_id INT PRIMARY KEY, course_name VARCHAR(100) NOT NULL,
 instructor VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS norm_enrollments_1nf (
 student_id INT NOT NULL, course_id INT NOT NULL,
 PRIMARY KEY(student_id,course_id),
 FOREIGN KEY(student_id) REFERENCES norm_students_1nf(student_id),
 FOREIGN KEY(course_id) REFERENCES norm_courses_1nf(course_id)
) ENGINE=InnoDB;

-- Q13. 2NF: student_name depends only on student_id; course_name
-- depends only on course_id; marks depends on the complete composite key.
CREATE TABLE IF NOT EXISTS norm_students_2nf (
 student_id INT PRIMARY KEY, student_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS norm_courses_2nf (
 course_id INT PRIMARY KEY, course_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS norm_student_course_marks (
 student_id INT NOT NULL, course_id INT NOT NULL, marks DECIMAL(5,2),
 PRIMARY KEY(student_id,course_id),
 FOREIGN KEY(student_id) REFERENCES norm_students_2nf(student_id),
 FOREIGN KEY(course_id) REFERENCES norm_courses_2nf(course_id)
) ENGINE=InnoDB;

-- Q14. 3NF: dept_name and dept_location depend on dept_id, not emp_id.
CREATE TABLE IF NOT EXISTS norm_departments_3nf (
 dept_id INT PRIMARY KEY, dept_name VARCHAR(100) NOT NULL,
 dept_location VARCHAR(100)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS norm_employees_3nf (
 emp_id INT PRIMARY KEY, emp_name VARCHAR(100) NOT NULL, dept_id INT,
 FOREIGN KEY(dept_id) REFERENCES norm_departments_3nf(dept_id)
) ENGINE=InnoDB;

-- Q15. 1NF: atomic values/no repeating groups.
-- 2NF: 1NF plus no partial dependency on part of a composite candidate key.
-- 3NF: 2NF plus no transitive dependency of non-key attributes on a key.

-- Q16. Normalized students, courses and enrollments.
CREATE TABLE IF NOT EXISTS students (
 student_id INT PRIMARY KEY, student_name VARCHAR(100) NOT NULL,
 email VARCHAR(150) UNIQUE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS courses (
 course_id INT PRIMARY KEY, course_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS enrollments (
 student_id INT NOT NULL, course_id INT NOT NULL,
 enrollment_date DATE NOT NULL, marks DECIMAL(5,2),
 PRIMARY KEY(student_id,course_id),
 FOREIGN KEY(student_id) REFERENCES students(student_id),
 FOREIGN KEY(course_id) REFERENCES courses(course_id)
) ENGINE=InnoDB;

-- Q17. Customers and orders with ON DELETE CASCADE.
CREATE TABLE IF NOT EXISTS customers (
 customer_id INT PRIMARY KEY, customer_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS orders (
 order_id INT PRIMARY KEY, customer_id INT NOT NULL,
 order_date DATE NOT NULL, order_total DECIMAL(12,2) NOT NULL,
 FOREIGN KEY(customer_id) REFERENCES customers(customer_id)
   ON DELETE CASCADE
) ENGINE=InnoDB;
INSERT IGNORE INTO customers VALUES (9001,'Test Customer');
INSERT IGNORE INTO orders VALUES (90001,9001,CURDATE(),2500.00);
-- Optional demonstration: DELETE FROM customers WHERE customer_id=9001;
-- Its matching order is automatically deleted.

-- Q18. Without CASCADE, a referenced parent cannot be deleted.
CREATE TABLE IF NOT EXISTS fk_parent_test (
 parent_id INT PRIMARY KEY
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS fk_child_test (
 child_id INT PRIMARY KEY, parent_id INT NOT NULL,
 FOREIGN KEY(parent_id) REFERENCES fk_parent_test(parent_id)
) ENGINE=InnoDB;
INSERT IGNORE INTO fk_parent_test VALUES (1);
INSERT IGNORE INTO fk_child_test VALUES (1,1);
-- Uncomment to observe expected FK error:
-- DELETE FROM fk_parent_test WHERE parent_id=1;
SELECT * FROM fk_parent_test;
SELECT * FROM fk_child_test;

-- Q19. Insert customer and order atomically; SQL errors roll back both.
DROP PROCEDURE IF EXISTS create_customer_order;
DELIMITER //
CREATE PROCEDURE create_customer_order()
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO customers VALUES (9002,'Transaction Test Customer');
  INSERT INTO orders VALUES (90002,9002,CURDATE(),3500.00);
  COMMIT;
END //
DELIMITER ;
-- Run when ready: CALL create_customer_order();

-- Q20. Safe transfer: validate amount/accounts, lock rows, check funds,
-- and commit both updates together. Any SQL exception triggers rollback.
DROP PROCEDURE IF EXISTS safe_bank_transfer;
DELIMITER //
CREATE PROCEDURE safe_bank_transfer(
 IN p_source_id INT, IN p_target_id INT, IN p_amount DECIMAL(12,2)
)
BEGIN
  DECLARE v_balance DECIMAL(12,2);
  DECLARE v_count INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;
  IF p_amount IS NULL OR p_amount<=0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Transfer amount must be positive';
  END IF;
  IF p_source_id=p_target_id THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Accounts must be different';
  END IF;
  START TRANSACTION;
  -- Lock both matching account rows.
  SELECT COUNT(*) INTO v_count FROM bank_accounts
    WHERE account_id IN (p_source_id,p_target_id) FOR UPDATE;
  IF v_count<>2 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Source or destination account not found';
  END IF;
  SELECT balance INTO v_balance FROM bank_accounts
    WHERE account_id=p_source_id FOR UPDATE;
  IF v_balance<p_amount THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Insufficient balance';
  END IF;
  UPDATE bank_accounts SET balance=balance-p_amount
    WHERE account_id=p_source_id;
  UPDATE bank_accounts SET balance=balance+p_amount
    WHERE account_id=p_target_id;
  COMMIT;
END //
DELIMITER ;
-- Example: CALL safe_bank_transfer(1,2,1000.00);
-- SELECT * FROM bank_accounts WHERE account_id IN (1,2);

