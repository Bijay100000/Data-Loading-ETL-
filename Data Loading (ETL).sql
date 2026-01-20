-- =========================================================
-- DATA LOADING (ETL) – ASSIGNMENT
-- =========================================================

-- Q1. Data Understanding
-- The dataset has multiple data quality issues:
-- 1. Duplicate Order_ID values
-- 2. Missing Sales_Amount values
-- 3. Invalid text value in Sales_Amount ("Three Thousand")
-- 4. Inconsistent date formats
-- 5. Risk of incorrect aggregations during loading

-- Q2. Primary Key Validation
-- Assume Order_ID is the Primary Key.
-- a) Yes, the dataset violates the Primary Key rule.
-- b) Order_ID 'O101' appears more than once and causes the violation.

-- Q3. Missing Value Analysis
-- Column with missing values: Sales_Amount
-- a) Affected record: Order_ID 'O102'
-- b) Loading without handling NULLs can cause incorrect totals
--    and unreliable BI metrics.

-- Q4. Data Type Validation
-- a) Record 'O104' will fail numeric validation
--    because Sales_Amount = 'Three Thousand'
-- b) If loaded into DECIMAL column, the load may fail
--    or the value may be converted to NULL.

-- Q5. Date Format Consistency
-- a) Date formats present:
--    - DD-MM-YYYY (12-01-2024)
--    - YYYY/MM/DD (2024/01/18)
-- b) Multiple formats cause parsing errors and incorrect sorting.

-- Q6. Load Readiness Decision
-- a) Should this dataset be loaded directly? NO
-- b) Reasons:
--    1. Duplicate primary keys
--    2. Missing and invalid Sales_Amount
--    3. Inconsistent date formats

-- =========================================================
-- CREATE DATABASE
-- =========================================================

CREATE DATABASE IF NOT EXISTS etl_data_loading;
USE etl_data_loading;

-- =========================================================
-- CREATE Orders TABLE
-- =========================================================

CREATE TABLE Orders (
    Order_ID VARCHAR(10),
    Customer_ID VARCHAR(10),
    Sales_Amount VARCHAR(50),
    Order_Date VARCHAR(20)
);

-- =========================================================
-- INSERT DATA
-- =========================================================

INSERT INTO Orders VALUES
('O101', 'C001', '4500', '12-01-2024'),
('O102', 'C002', NULL, '15-01-2024'),
('O103', 'C003', '3200', '2024/01/18'),
('O101', 'C001', '4500', '12-01-2024'),
('O104', 'C004', 'Three Thousand', '20-01-2024'),
('O105', 'C005', '5100', '25-01-2024');

-- =========================================================
-- Q7. Pre-Load Validation Checklist
-- Checks to perform before loading:
-- 1. Primary key uniqueness check
-- 2. NULL value detection
-- 3. Numeric validation for Sales_Amount
-- 4. Date format standardization
-- 5. Duplicate record detection

-- Duplicate Order_ID check
SELECT Order_ID, COUNT(*) AS cnt
FROM Orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

-- Missing Sales_Amount check
SELECT *
FROM Orders
WHERE Sales_Amount IS NULL;

-- Invalid numeric Sales_Amount check
SELECT *
FROM Orders
WHERE Sales_Amount REGEXP '[^0-9]';

-- =========================================================
-- Q8. Cleaning Strategy
-- Steps:
-- 1. Remove or fix duplicate Order_ID rows
-- 2. Handle NULL Sales_Amount values
-- 3. Convert text Sales_Amount to numeric
-- 4. Standardize Order_Date to YYYY-MM-DD
-- 5. Revalidate data before loading

-- =========================================================
-- Q9. Loading Strategy Selection
-- a) Incremental Load should be used
-- b) Because data is daily, incremental loading is faster,
--    avoids reprocessing old data, and improves performance.

-- =========================================================
-- Q10. BI Impact Scenario
-- a) Total Sales KPI may be incorrect (inflated or reduced)
-- b) Records causing issues:
--    - Duplicate O101
--    - NULL Sales_Amount (O102)
--    - Invalid Sales_Amount (O104)
-- c) BI tools assume data is clean and do not
--    automatically detect data quality issues.
