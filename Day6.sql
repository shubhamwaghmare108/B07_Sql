-- =====================================================================
-- DAY 6: MYSQL VARIABLES
-- DECLARE vs SET @user_variable
-- MySQL 8.0+
-- =====================================================================
--
-- Learning outcomes:
-- 1. Distinguish local stored-program variables from session user variables.
-- 2. Declare and initialize local variables with DECLARE.
-- 3. Assign values with SET and SELECT ... INTO.
-- 4. Understand scope and lifetime.
-- 5. Use variables in procedures and ordinary SQL statements.
--
-- Run this script in a practice environment. It creates demo_variables.
-- =====================================================================

DROP DATABASE IF EXISTS demo_variables;
CREATE DATABASE demo_variables;
USE demo_variables;

-- ---------------------------------------------------------------------
-- SECTION 1: USER-DEFINED SESSION VARIABLES (@variable)
-- ---------------------------------------------------------------------
-- No DECLARE statement is required.
-- A user variable belongs to the current connection/session.
-- Its value remains available to later statements in this same session.

SET @employee_name = 'Asha';
SET @monthly_salary = 45000;
SET @annual_salary = @monthly_salary * 12;

SELECT
    @employee_name AS employee_name,
    @monthly_salary AS monthly_salary,
    @annual_salary AS annual_salary;

-- User variables can be used in normal SQL statements.
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    department VARCHAR(40) NOT NULL,
    salary DECIMAL(10,2) NOT NULL
);

INSERT INTO employees VALUES
(101, 'Asha', 'IT', 45000),
(102, 'Rohan', 'Sales', 52000),
(103, 'Meera', 'IT', 60000),
(104, 'Kabir', 'HR', 40000);

SET @minimum_salary = 50000;

SELECT *
FROM employees
WHERE salary >= @minimum_salary;

-- Assign a query result to a user variable with SELECT ... INTO.
SELECT AVG(salary)
INTO @company_average
FROM employees;

SELECT @company_average AS company_average_salary;

-- A user variable that has not been initialized evaluates to NULL.
SELECT @not_initialized AS uninitialized_variable;

-- Reset a user variable to NULL.
SET @employee_name = NULL;
SELECT @employee_name AS reset_variable;

-- IMPORTANT:
-- User variables are session-specific, not global application variables.
-- Another connection has its own independent @variables.
-- Do not rely on evaluation order when assigning and reading a user
-- variable in the same SELECT statement.


-- ---------------------------------------------------------------------
-- SECTION 2: LOCAL VARIABLES WITH DECLARE
-- ---------------------------------------------------------------------
-- DECLARE is used inside a stored program or BEGIN ... END compound block.
-- Local variables must be declared at the start of the block, before
-- executable statements.
-- A local variable does not use the @ prefix.

DELIMITER //

CREATE PROCEDURE sp_local_variable_demo()
BEGIN
    DECLARE v_employee_count INT DEFAULT 0;
    DECLARE v_average_salary DECIMAL(10,2) DEFAULT 0;
    DECLARE v_message VARCHAR(100);

    SELECT COUNT(*), AVG(salary)
    INTO v_employee_count, v_average_salary
    FROM employees;

    SET v_message = 'Company salary statistics calculated';

    SELECT
        v_employee_count AS employee_count,
        v_average_salary AS average_salary,
        v_message AS message;
END //

DELIMITER ;

CALL sp_local_variable_demo();

-- v_employee_count, v_average_salary and v_message are local.
-- They cannot be selected directly after CALL from outside the procedure.


-- ---------------------------------------------------------------------
-- SECTION 3: DECLARE + SET + SELECT ... INTO
-- ---------------------------------------------------------------------
DELIMITER //

CREATE PROCEDURE sp_employee_salary(IN p_emp_id INT)
BEGIN
    DECLARE v_name VARCHAR(50);
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_annual_salary DECIMAL(12,2);

    -- Fetch table values into local variables.
    SELECT emp_name, salary
    INTO v_name, v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    -- Assign a calculated value.
    SET v_annual_salary = v_salary * 12;

    SELECT
        p_emp_id AS employee_id,
        v_name AS employee_name,
        v_salary AS monthly_salary,
        v_annual_salary AS annual_salary;
END //

DELIMITER ;

CALL sp_employee_salary(101);


-- ---------------------------------------------------------------------
-- SECTION 4: SAME TASK USING A USER VARIABLE
-- ---------------------------------------------------------------------
-- This version runs directly in the current SQL session.
SET @requested_emp_id = 102;

SELECT emp_name, salary
INTO @selected_name, @selected_salary
FROM employees
WHERE emp_id = @requested_emp_id;

SET @selected_annual_salary = @selected_salary * 12;

SELECT
    @requested_emp_id AS employee_id,
    @selected_name AS employee_name,
    @selected_salary AS monthly_salary,
    @selected_annual_salary AS annual_salary;

-- Compare:
-- Stored procedure: DECLARE v_salary ...; SET v_salary = ...
-- Session SQL:      SET @salary = ...
-- Both can hold values, but their scope and lifetime are different.


-- ---------------------------------------------------------------------
-- SECTION 5: LOCAL VARIABLE SCOPE
-- ---------------------------------------------------------------------
DELIMITER //

CREATE PROCEDURE sp_scope_demo()
BEGIN
    DECLARE v_message VARCHAR(100) DEFAULT 'I exist inside this procedure';

    SELECT v_message AS local_variable_inside_procedure;
END //

DELIMITER ;

CALL sp_scope_demo();

-- This will fail because v_message is not visible outside its procedure:
-- SELECT v_message;


-- ---------------------------------------------------------------------
-- SECTION 6: USING LOCAL VARIABLES WITH IF / ELSE
-- ---------------------------------------------------------------------
DELIMITER //

CREATE PROCEDURE sp_salary_category(IN p_emp_id INT)
BEGIN
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_category VARCHAR(30);

    SELECT salary
    INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    IF v_salary >= 55000 THEN
        SET v_category = 'High Salary';
    ELSEIF v_salary >= 45000 THEN
        SET v_category = 'Medium Salary';
    ELSE
        SET v_category = 'Entry Salary';
    END IF;

    SELECT p_emp_id AS employee_id,
           v_salary AS salary,
           v_category AS salary_category;
END //

DELIMITER ;

CALL sp_salary_category(103);
CALL sp_salary_category(104);


-- ---------------------------------------------------------------------
-- SECTION 7: PROCEDURE PARAMETERS vs VARIABLES
-- ---------------------------------------------------------------------
-- IN:    input value passed by caller
-- OUT:   procedure writes a value for the caller
-- INOUT: caller passes a value and procedure can modify it
--
-- OUT and INOUT commonly use session variables at the CALL site.

DELIMITER //

CREATE PROCEDURE sp_calculate_bonus(
    IN p_emp_id INT,
    IN p_bonus_rate DECIMAL(5,2),
    OUT p_bonus_amount DECIMAL(10,2),
    INOUT p_adjusted_salary DECIMAL(10,2)
)
BEGIN
    DECLARE v_salary DECIMAL(10,2);

    SELECT salary
    INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    SET p_bonus_amount = v_salary * p_bonus_rate;
    SET p_adjusted_salary = p_adjusted_salary + p_bonus_amount;
END //

DELIMITER ;

SET @bonus = 0;
SET @adjusted_salary = 50000;

CALL sp_calculate_bonus(101, 0.10, @bonus, @adjusted_salary);

SELECT
    @bonus AS calculated_bonus,
    @adjusted_salary AS adjusted_salary_after_bonus;


-- ---------------------------------------------------------------------
-- SECTION 8: DECLARE IS ALSO USED FOR CURSORS AND HANDLERS
-- ---------------------------------------------------------------------
-- Within a stored-program block, declaration order matters:
-- 1. Variables and named conditions
-- 2. Cursors
-- 3. Handlers
-- All declarations must appear before executable statements.
--
-- This small example demonstrates a cursor and a NOT FOUND handler.

DELIMITER //

CREATE PROCEDURE sp_cursor_declaration_demo()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_emp_name VARCHAR(50);

    DECLARE cur_employees CURSOR FOR
        SELECT emp_name
        FROM employees
        ORDER BY emp_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    OPEN cur_employees;

    read_loop: LOOP
        FETCH cur_employees INTO v_emp_name;

        IF v_done THEN
            LEAVE read_loop;
        END IF;

        SELECT v_emp_name AS employee_processed;
    END LOOP;

    CLOSE cur_employees;
END //

DELIMITER ;

CALL sp_cursor_declaration_demo();


-- ---------------------------------------------------------------------
-- SECTION 9: COMPARISON SUMMARY
-- ---------------------------------------------------------------------
-- DECLARE v_total INT DEFAULT 0;
--   * Local variable.
--   * Declared inside a stored-program block.
--   * Must be declared before executable statements.
--   * Available only within its declaring block.
--
-- SET v_total = 10;
--   * Assigns a value to an already-declared local variable
--     (or a routine parameter).
--
-- SET @total = 10;
--   * Creates/assigns a user-defined session variable.
--   * No prior DECLARE is required.
--   * Available to subsequent statements in the same connection.
--
-- SELECT column_name INTO v_total FROM ...;
--   * Assigns a query result to a local variable inside a stored program.
--
-- SELECT column_name INTO @total FROM ...;
--   * Assigns a query result to a user variable in the current session.


-- ---------------------------------------------------------------------
-- SECTION 10: PRACTICE TASKS
-- ---------------------------------------------------------------------
-- TASK 1:
-- Create @dept_name and use it to filter employees by department.
--
-- TASK 2:
-- Write a procedure that accepts an employee ID, fetches salary into
-- a local variable, calculates a 15% increment, and returns both values.
--
-- TASK 3:
-- Create a procedure with an OUT parameter that returns the number of
-- employees in a department. Call it using a user variable.
--
-- TASK 4:
-- Create an INOUT example that receives a number and doubles it.
--
-- TASK 5:
-- Explain why this statement is invalid outside a stored procedure:
-- DECLARE v_total INT;
--
-- TASK 6:
-- Open two separate MySQL connections. Set @session_value in the first
-- connection and check whether it exists in the second connection.
--
-- =====================================================================
-- END OF DAY 6
-- =====================================================================
