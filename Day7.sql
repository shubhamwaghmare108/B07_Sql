-- =====================================================================
-- DAY 7: MYSQL BUILT-IN FUNCTIONS FOR DATA PROFESSIONALS
-- Data Analyst | Data Scientist | Data Engineer
-- MySQL 8.0+
-- =====================================================================
--
-- Learning outcomes:
-- 1. Clean and standardize messy text data.
-- 2. Transform, parse and validate dates and numeric values.
-- 3. Handle NULLs and build business rules with conditional functions.
-- 4. Summarize, profile and segment data using aggregate functions.
-- 5. Use JSON functions to inspect semi-structured data.
-- 6. Apply functions in analytics, feature preparation and ETL tasks.
--
-- Run this script in a practice environment. It creates demo_functions.
-- =====================================================================

DROP DATABASE IF EXISTS demo_functions;
CREATE DATABASE demo_functions;
USE demo_functions;

-- =====================================================================
-- SECTION 1: DATASET SETUP
-- =====================================================================

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(150),
    phone VARCHAR(30),
    city VARCHAR(60),
    signup_date DATE,
    birth_date DATE,
    customer_segment VARCHAR(30),
    attributes JSON
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    stock_quantity INT
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_datetime DATETIME,
    shipped_datetime DATETIME NULL,
    delivered_datetime DATETIME NULL,
    order_status VARCHAR(30),
    payment_method VARCHAR(30),
    discount_amount DECIMAL(10,2) NULL,
    shipping_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1, '  Asha Sharma  ', 'ASHA@MAIL.COM', '98765-43210', 'Nagpur', '2023-01-15', '1995-04-12', 'Regular', '{"preferred_channel":"email","loyalty_points":450}'),
(2, 'rohan patil', 'rohan@mail.com', NULL, 'Pune', '2022-06-20', '1990-11-02', 'Premium', '{"preferred_channel":"sms","loyalty_points":1200}'),
(3, 'MEERA JOSHI', 'meera@mail.com', '91234 56789', 'Mumbai', '2024-02-10', '2000-08-25', 'New', '{"preferred_channel":"app","loyalty_points":100}'),
(4, '  Kabir Khan', 'kabir@mail.com', '9988776655', 'Nashik', '2021-09-05', '1988-01-30', 'Regular', '{"preferred_channel":"email","loyalty_points":700}'),
(5, 'Sneha Deshmukh  ', NULL, '90000-11111', 'Nagpur', '2025-03-01', '1998-06-18', 'New', '{"preferred_channel":"app","loyalty_points":50}'),
(6, 'Arjun Rao', 'arjun@mail.com', NULL, 'Pune', '2020-12-15', '1985-12-08', 'Premium', '{"preferred_channel":"phone","loyalty_points":2000}');

INSERT INTO products VALUES
(101, 'Laptop Pro', 'Electronics', 65000, 52000, 25),
(102, 'Wireless Mouse', 'Electronics', 800, 350, 150),
(103, 'Office Chair', 'Furniture', 8500, 5600, 40),
(104, 'Notebook Pack', 'Stationery', 250, 120, 300),
(105, 'Monitor 27 inch', 'Electronics', 18000, 14000, 18),
(106, 'Desk Lamp', 'Furniture', 1200, 650, 75);

INSERT INTO orders VALUES
(1001, 1, '2025-01-05 10:15:00', '2025-01-06 09:00:00', '2025-01-08 16:00:00', 'Delivered', 'UPI', 500, 100),
(1002, 2, '2025-01-10 14:30:00', '2025-01-11 12:00:00', '2025-01-15 17:00:00', 'Delivered', 'Card', NULL, 150),
(1003, 1, '2025-02-02 11:00:00', NULL, NULL, 'Processing', 'UPI', 0, 100),
(1004, 3, '2025-02-15 09:45:00', '2025-02-16 10:00:00', NULL, 'Shipped', 'Wallet', 250, 100),
(1005, 4, '2025-03-01 18:20:00', '2025-03-02 11:00:00', '2025-03-05 13:00:00', 'Delivered', 'Cash', 0, 200),
(1006, 5, '2025-03-11 12:00:00', NULL, NULL, 'Cancelled', 'UPI', NULL, 0),
(1007, 6, '2025-04-20 15:10:00', '2025-04-21 10:00:00', '2025-04-24 18:00:00', 'Delivered', 'Card', 1000, 150),
(1008, 2, '2025-04-25 10:00:00', '2025-04-26 09:00:00', '2025-04-29 17:00:00', 'Delivered', 'UPI', 300, 100),
(1009, 3, '2025-05-02 16:00:00', NULL, NULL, 'Processing', 'Card', 0, 100),
(1010, 4, '2025-05-10 13:00:00', '2025-05-11 08:00:00', '2025-05-13 12:00:00', 'Delivered', 'UPI', NULL, 100);

INSERT INTO order_items VALUES
(1,1001,101,1,65000),(2,1001,102,2,800),
(3,1002,103,1,8500),(4,1002,104,4,250),
(5,1003,105,1,18000),(6,1003,102,1,800),
(7,1004,104,5,250),(8,1004,106,2,1200),
(9,1005,103,2,8500),(10,1005,106,1,1200),
(11,1006,102,3,800),(12,1007,101,1,65000),
(13,1008,105,2,18000),(14,1009,104,10,250),
(15,1010,106,3,1200);

SELECT 'DAY 7 DATASET READY' AS status;
SELECT COUNT(*) AS customer_count FROM customers;
SELECT COUNT(*) AS order_count FROM orders;
SELECT COUNT(*) AS product_count FROM products;

-- =====================================================================
-- SECTION 2: STRING FUNCTIONS
-- Data Analyst: standardize names, email and category labels.
-- Data Engineer: normalize incoming source fields before loading.
-- =====================================================================

-- UPPER, LOWER, TRIM, LTRIM, RTRIM
SELECT
    customer_name,
    TRIM(customer_name) AS cleaned_name,
    UPPER(TRIM(customer_name)) AS standardized_name,
    LOWER(email) AS normalized_email
FROM customers;

-- CONCAT, CONCAT_WS
SELECT
    CONCAT(TRIM(customer_name), ' <', COALESCE(email, 'no email'), '>') AS contact_label,
    CONCAT_WS(' - ', city, customer_segment) AS customer_group
FROM customers;

-- LENGTH vs CHAR_LENGTH: bytes vs characters
SELECT customer_name,
       LENGTH(customer_name) AS byte_length,
       CHAR_LENGTH(customer_name) AS character_length
FROM customers;

-- LEFT, RIGHT, SUBSTRING, SUBSTRING_INDEX
SELECT
    email,
    SUBSTRING_INDEX(email, '@', 1) AS email_username,
    SUBSTRING_INDEX(email, '@', -1) AS email_domain,
    LEFT(phone, 5) AS phone_prefix,
    RIGHT(phone, 4) AS phone_last_four
FROM customers;

-- REPLACE, LOCATE, INSTR
SELECT
    phone,
    REPLACE(REPLACE(phone, '-', ''), ' ', '') AS normalized_phone,
    LOCATE('@', email) AS at_position
FROM customers;

-- LPAD/RPAD: create consistent business identifiers
SELECT customer_id, LPAD(customer_id, 6, '0') AS customer_code
FROM customers;

-- REGEXP_LIKE: validate patterns (MySQL 8.0+)
SELECT customer_id, email,
       REGEXP_LIKE(email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$') AS email_looks_valid
FROM customers
WHERE email IS NOT NULL;

-- =====================================================================
-- SECTION 3: NUMERIC FUNCTIONS
-- Analyst: financial metrics. Scientist: feature transformation.
-- Engineer: consistent numeric precision and data quality.
-- =====================================================================

SELECT
    unit_price,
    ROUND(unit_price * 1.18, 2) AS price_with_tax,
    CEIL(unit_price / 1000) AS rounded_up_thousands,
    FLOOR(unit_price / 1000) AS rounded_down_thousands,
    TRUNCATE(unit_price / 3, 2) AS truncated_value,
    ABS(unit_price - cost_price) AS absolute_difference,
    MOD(product_id, 2) AS even_odd_remainder,
    POWER(stock_quantity, 2) AS stock_squared,
    SQRT(stock_quantity) AS stock_root
FROM products;

-- GREATEST and LEAST across expressions
SELECT product_name,
       GREATEST(unit_price - cost_price, 0) AS non_negative_margin,
       LEAST(stock_quantity, 50) AS capped_stock
FROM products;

-- RAND is non-deterministic; useful for sampling demonstrations only.
SELECT product_id, RAND() AS random_value
FROM products;

-- =====================================================================
-- SECTION 4: DATE AND TIME FUNCTIONS
-- Analyst: cohort, trend and delivery analysis.
-- Engineer: parse dates and calculate processing durations.
-- =====================================================================

SELECT
    order_id,
    order_datetime,
    DATE(order_datetime) AS order_date,
    TIME(order_datetime) AS order_time,
    YEAR(order_datetime) AS order_year,
    QUARTER(order_datetime) AS order_quarter,
    MONTH(order_datetime) AS order_month,
    MONTHNAME(order_datetime) AS month_name,
    DAYNAME(order_datetime) AS weekday_name,
    DAYOFWEEK(order_datetime) AS weekday_number,
    DAYOFYEAR(order_datetime) AS day_of_year,
    WEEK(order_datetime, 3) AS iso_style_week
FROM orders;

-- DATE_FORMAT for reporting labels
SELECT
    DATE_FORMAT(order_datetime, '%Y-%m') AS order_month,
    COUNT(*) AS order_count
FROM orders
GROUP BY DATE_FORMAT(order_datetime, '%Y-%m')
ORDER BY order_month;

-- DATE_ADD, DATE_SUB, LAST_DAY, DATEDIFF
SELECT
    order_id,
    DATE_ADD(order_datetime, INTERVAL 7 DAY) AS follow_up_date,
    DATE_SUB(order_datetime, INTERVAL 1 MONTH) AS one_month_before,
    LAST_DAY(order_datetime) AS month_end,
    DATEDIFF(delivered_datetime, DATE(order_datetime)) AS delivery_days
FROM orders
WHERE delivered_datetime IS NOT NULL;

-- TIMESTAMPDIFF and TIMEDIFF
SELECT
    order_id,
    TIMESTAMPDIFF(HOUR, order_datetime, shipped_datetime) AS hours_to_ship,
    TIMESTAMPDIFF(DAY, order_datetime, delivered_datetime) AS days_to_deliver,
    TIMEDIFF(delivered_datetime, order_datetime) AS delivery_duration
FROM orders
WHERE delivered_datetime IS NOT NULL;

-- STR_TO_DATE: parse text from a source file
SELECT STR_TO_DATE('09-12-2026', '%d-%m-%Y') AS parsed_date;

-- Current date/time functions; results depend on server/session time zone.
SELECT NOW() AS current_datetime,
       CURDATE() AS current_date,
       CURTIME() AS current_time,
       CURRENT_TIMESTAMP() AS current_timestamp;

-- =====================================================================
-- SECTION 5: NULL HANDLING AND CONDITIONAL FUNCTIONS
-- Data cleaning, robust reporting and feature construction.
-- =====================================================================

-- COALESCE: first non-NULL expression
SELECT customer_id,
       COALESCE(email, phone, 'No contact detail') AS available_contact
FROM customers;

-- IFNULL: replace one NULL expression
SELECT order_id, IFNULL(discount_amount, 0) AS discount
FROM orders;

-- NULLIF: prevent division by zero
SELECT product_name,
       ROUND((unit_price - cost_price) / NULLIF(cost_price, 0) * 100, 2) AS markup_pct
FROM products;

-- IF and CASE
SELECT
    product_name,
    unit_price,
    IF(stock_quantity < 30, 'Reorder', 'Sufficient') AS stock_flag,
    CASE
        WHEN unit_price >= 50000 THEN 'Premium'
        WHEN unit_price >= 5000 THEN 'Mid-range'
        ELSE 'Economy'
    END AS price_band
FROM products;

-- IS NULL / IS NOT NULL
SELECT * FROM customers WHERE email IS NULL;
SELECT * FROM orders WHERE shipped_datetime IS NOT NULL;

-- =====================================================================
-- SECTION 6: AGGREGATE AND STATISTICAL FUNCTIONS
-- Analyst: KPIs and profiling. Scientist: distribution summaries.
-- =====================================================================

SELECT
    COUNT(*) AS product_count,
    COUNT(DISTINCT category) AS category_count,
    SUM(stock_quantity) AS total_units,
    AVG(unit_price) AS average_price,
    MIN(unit_price) AS min_price,
    MAX(unit_price) AS max_price,
    STDDEV_POP(unit_price) AS population_stddev,
    VAR_POP(unit_price) AS population_variance
FROM products;

-- GROUP_CONCAT: create category summaries
SELECT category,
       GROUP_CONCAT(product_name ORDER BY product_name SEPARATOR ', ') AS products
FROM products
GROUP BY category;

-- Sales by month and order status (exclude cancelled orders from net sales)
SELECT
    DATE_FORMAT(o.order_datetime, '%Y-%m') AS sales_month,
    o.order_status,
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(oi.quantity * oi.unit_price) AS gross_item_value,
    SUM(oi.quantity * oi.unit_price) - SUM(COALESCE(o.discount_amount, 0)) AS value_after_discount
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_datetime, '%Y-%m'), o.order_status
ORDER BY sales_month, o.order_status;

-- =====================================================================
-- SECTION 7: CONVERSION AND TYPE CASTING
-- Engineer: enforce contracts and convert source values.
-- Analyst: format and compare values safely.
-- =====================================================================

SELECT
    CAST('1250' AS UNSIGNED) AS integer_value,
    CAST('1250.75' AS DECIMAL(10,2)) AS decimal_value,
    CAST('2026-12-09' AS DATE) AS date_value,
    CONVERT('42', UNSIGNED) AS converted_integer,
    DATE(NOW()) AS date_part,
    TIME(NOW()) AS time_part;

-- =====================================================================
-- SECTION 8: JSON FUNCTIONS
-- Data Engineer: handle API/event payloads and semi-structured data.
-- Data Scientist: extract attributes for feature tables.
-- =====================================================================

SELECT
    customer_id,
    JSON_EXTRACT(attributes, '$.preferred_channel') AS preferred_channel_json,
    JSON_UNQUOTE(JSON_EXTRACT(attributes, '$.preferred_channel')) AS preferred_channel,
    JSON_VALUE(attributes, '$.loyalty_points') AS loyalty_points,
    JSON_KEYS(attributes) AS attribute_names,
    JSON_LENGTH(attributes) AS attribute_count,
    JSON_TYPE(attributes) AS payload_type
FROM customers;

-- JSON_CONTAINS and JSON_SET demonstrations
SELECT customer_id,
       JSON_CONTAINS(attributes, '"app"', '$.preferred_channel') AS prefers_app,
       JSON_SET(attributes, '$.source', 'web') AS enriched_payload
FROM customers;

-- Validate a JSON source string
SELECT JSON_VALID('{"event":"purchase","value":1200}') AS is_valid_json;

-- =====================================================================
-- SECTION 9: INFORMATION AND UTILITY FUNCTIONS
-- Useful for debugging and operational scripts.
-- =====================================================================

SELECT VERSION() AS mysql_version,
       DATABASE() AS current_database,
       CURRENT_USER() AS authenticated_account,
       USER() AS connection_user,
       CONNECTION_ID() AS connection_id,
       UUID() AS generated_uuid;

-- LAST_INSERT_ID is meaningful after an AUTO_INCREMENT insert.
-- Example:
-- INSERT INTO some_auto_increment_table(...) VALUES (...);
-- SELECT LAST_INSERT_ID();

-- =====================================================================
-- SECTION 10: ROLE-BASED MINI CASE STUDIES
-- =====================================================================

-- A. DATA ANALYST: customer lifetime / cohort-style summary.
-- Age is approximate in completed years as of today.
SELECT
    customer_segment,
    COUNT(*) AS customers,
    AVG(TIMESTAMPDIFF(YEAR, birth_date, CURDATE())) AS average_age,
    MIN(signup_date) AS earliest_signup,
    MAX(signup_date) AS latest_signup
FROM customers
GROUP BY customer_segment;

-- B. DATA ANALYST: delivery SLA report.
SELECT
    order_id,
    DATEDIFF(delivered_datetime, DATE(order_datetime)) AS delivery_days,
    CASE
        WHEN delivered_datetime IS NULL THEN 'Not delivered'
        WHEN DATEDIFF(delivered_datetime, DATE(order_datetime)) <= 3 THEN 'On time'
        ELSE 'Delayed'
    END AS delivery_sla
FROM orders;

-- C. DATA SCIENTIST: customer features for downstream modelling.
-- This is feature preparation, not model training.
SELECT
    c.customer_id,
    TIMESTAMPDIFF(YEAR, c.birth_date, CURDATE()) AS age_years,
    TIMESTAMPDIFF(DAY, c.signup_date, CURDATE()) AS tenure_days,
    COUNT(o.order_id) AS order_count,
    SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    AVG(oi.quantity * oi.unit_price) AS average_item_value,
    COALESCE(MAX(CAST(JSON_UNQUOTE(JSON_EXTRACT(c.attributes, '$.loyalty_points')) AS UNSIGNED)), 0) AS loyalty_points
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.birth_date, c.signup_date, c.attributes;

-- D. DATA ENGINEER: build a cleaned customer staging view.
CREATE OR REPLACE VIEW vw_customer_clean AS
SELECT
    customer_id,
    TRIM(customer_name) AS customer_name,
    LOWER(TRIM(email)) AS email,
    NULLIF(REPLACE(REPLACE(TRIM(phone), '-', ''), ' ', ''), '') AS phone_digits,
    TRIM(city) AS city,
    signup_date,
    attributes
FROM customers;

SELECT * FROM vw_customer_clean;

-- E. DATA ENGINEER: identify invalid / incomplete records.
SELECT customer_id, customer_name, email, phone
FROM vw_customer_clean
WHERE email IS NULL
   OR email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$'
   OR phone_digits IS NULL;

-- =====================================================================
-- SECTION 11: PRACTICE EXERCISES
-- Try solving these before checking documentation or examples.
-- =====================================================================

-- 1. Standardize every customer name into Proper Case.
--    Hint: MySQL has no built-in INITCAP(); use string operations or explain
--    why proper-case conversion may require application logic.

-- 2. Extract each email username and domain into separate columns.
-- 3. Remove spaces and hyphens from phone numbers.
-- 4. Find products with a gross margin percentage above 20%.
-- 5. Calculate the age of every customer in completed years.
-- 6. Display order month as YYYY-MMM and sort chronologically.
-- 7. Calculate hours between order creation and shipment.
-- 8. Find orders that have not been delivered after 3 days.
-- 9. Replace missing discounts with zero and calculate order item value.
-- 10. Classify products into Economy, Mid-range and Premium price bands.
-- 11. Find the average, median (research an approach), minimum and maximum
--     order value. Do not assume AVG is the median.
-- 12. Return one comma-separated product list per category.
-- 13. Extract preferred_channel and loyalty_points from customer JSON.
-- 14. Create a customer feature dataset with age, tenure, order count,
--     delivered-order count and total spend.
-- 15. Create a cleaned staging view that standardizes name, email and phone.
-- 16. Identify malformed email values and missing contact fields.
-- 17. Calculate month-wise delivered revenue, excluding cancelled orders.
-- 18. Find customers who signed up in the current calendar year.
-- 19. Use NULLIF to safely calculate margin percentage when cost is zero.
-- 20. Create a data-quality summary with total rows, missing email count,
--     missing phone count and invalid email count.

-- =====================================================================
-- SECTION 12: ROLE-SPECIFIC CHALLENGE
-- =====================================================================

-- DATA ANALYST CHALLENGE:
-- Build a monthly performance report containing month, total orders,
-- delivered orders, cancelled orders, gross item sales, discounts and
-- average delivery days. Use date, conditional and aggregate functions.

-- DATA SCIENTIST CHALLENGE:
-- Build one row per customer for a modelling dataset. Include age,
-- tenure_days, order_frequency, delivered_ratio, average_item_value,
-- total_spend and loyalty_points. Handle NULLs explicitly and avoid
-- duplicate customers caused by joins.

-- DATA ENGINEER CHALLENGE:
-- Build a repeatable staging transformation. Normalize email and phone,
-- parse source date strings with STR_TO_DATE, validate email patterns,
-- replace blank strings with NULL, extract JSON attributes and produce
-- a data-quality exception query. Explain which transformations should
-- happen in SQL and which belong in an upstream pipeline.

-- =====================================================================
-- SECTION 13: IMPORTANT FUNCTION NOTES
-- =====================================================================
-- 1. LENGTH() returns bytes; CHAR_LENGTH() returns characters.
-- 2. DATEDIFF() returns a difference in days; TIMESTAMPDIFF() accepts a unit.
-- 3. COALESCE() returns the first non-NULL expression.
-- 4. NULLIF(x, 0) is a common guard against division by zero.
-- 5. DATE_FORMAT() returns a string; keep a real date for date filtering.
-- 6. Functions on indexed columns in WHERE may prevent efficient index use.
--    Prefer a half-open date range where possible:
--    WHERE order_datetime >= '2025-01-01'
--      AND order_datetime <  '2026-01-01'
-- 7. NOW(), CURDATE() and RAND() can make results context-dependent.
-- 8. Do not use floating-point types for exact financial amounts.
-- 9. Function availability can vary by MySQL version; this lesson targets
--    MySQL 8.0+.
-- 10. Aggregate queries should group every selected non-aggregated column.

-- =====================================================================
-- END OF DAY 7
-- =====================================================================
