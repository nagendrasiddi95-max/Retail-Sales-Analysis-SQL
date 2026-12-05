-- ============================================================
-- PROJECT: RETAIL SALES ANALYSIS
-- DATABASE: retail
-- SQL DIALECT: MySQL 8.0+
-- PURPOSE: Data inspection, cleaning, validation, and analysis
-- ============================================================

-- IMPORTANT:
-- This script does NOT drop or recreate an existing table.
-- Run the CREATE TABLE statement only if the table does not exist.
-- Import your CSV data into retail.retail_sales before running
-- the analysis queries.

-- ============================================================
-- SECTION 1: DATABASE SETUP
-- ============================================================

CREATE DATABASE IF NOT EXISTS retail;
USE retail;

-- ============================================================
-- SECTION 2: TABLE CREATION
-- ============================================================

CREATE TABLE IF NOT EXISTS retail_sales (
    transaction_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(15),
    age INT,
    category VARCHAR(50),
    price_per_unit DECIMAL(10,2),
    quantity INT,
    cogs DECIMAL(10,2),
    total_sale DECIMAL(10,2)
);

-- Inspect the table
SELECT *
FROM retail_sales
LIMIT 10;


-- ============================================================
-- SECTION 3: INITIAL DATA VALIDATION
-- ============================================================

-- 3.1 Count all records
SELECT COUNT(*) AS total_records
FROM retail_sales;

-- 3.2 Check the table structure
DESCRIBE retail_sales;

-- 3.3 Inspect distinct gender values
SELECT DISTINCT gender
FROM retail_sales;

-- 3.4 Inspect distinct product categories
SELECT DISTINCT category
FROM retail_sales;


-- ============================================================
-- SECTION 4: DATA CLEANING
-- ============================================================

-- 4.1 Find rows containing NULL values
SELECT *
FROM retail_sales
WHERE transaction_id IS NULL
   OR sale_date IS NULL
   OR sale_time IS NULL
   OR customer_id IS NULL
   OR gender IS NULL
   OR age IS NULL
   OR category IS NULL
   OR price_per_unit IS NULL
   OR quantity IS NULL
   OR cogs IS NULL
   OR total_sale IS NULL;

-- 4.2 Count NULL values in each column
SELECT
    COUNT(*) AS total_rows,
    SUM(transaction_id IS NULL) AS transaction_id_nulls,
    SUM(sale_date IS NULL) AS sale_date_nulls,
    SUM(sale_time IS NULL) AS sale_time_nulls,
    SUM(customer_id IS NULL) AS customer_id_nulls,
    SUM(gender IS NULL) AS gender_nulls,
    SUM(age IS NULL) AS age_nulls,
    SUM(category IS NULL) AS category_nulls,
    SUM(price_per_unit IS NULL) AS price_per_unit_nulls,
    SUM(quantity IS NULL) AS quantity_nulls,
    SUM(cogs IS NULL) AS cogs_nulls,
    SUM(total_sale IS NULL) AS total_sale_nulls
FROM retail_sales;

-- 4.3 Check blank or whitespace-only text values
SELECT *
FROM retail_sales
WHERE TRIM(COALESCE(gender, '')) = ''
   OR TRIM(COALESCE(category, '')) = '';

-- 4.4 Standardize gender labels
-- Run these updates only if the source data contains M/F values.
-- Safe-update mode may block updates that do not filter by a key.
-- If blocked, use the primary-key subquery pattern shown below.

-- UPDATE retail_sales
-- SET gender = 'Male'
-- WHERE gender = 'M'
--   AND transaction_id IN (
--       SELECT transaction_id
--       FROM (
--           SELECT transaction_id
--           FROM retail_sales
--           WHERE gender = 'M'
--       ) AS rows_to_update
--   );

-- UPDATE retail_sales
-- SET gender = 'Female'
-- WHERE gender = 'F'
--   AND transaction_id IN (
--       SELECT transaction_id
--       FROM (
--           SELECT transaction_id
--           FROM retail_sales
--           WHERE gender = 'F'
--       ) AS rows_to_update
--   );

-- 4.5 Verify standardized gender values
SELECT gender, COUNT(*) AS total
FROM retail_sales
GROUP BY gender
ORDER BY gender;


-- ============================================================
-- SECTION 5: BUSINESS QUESTIONS AND SQL ANALYSIS
-- ============================================================

-- QUESTION 1:
-- Retrieve all transactions recorded on November 5, 2022.
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';


-- QUESTION 2:
-- Find Clothing transactions with quantity greater than 2
-- during November 2022.
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantity > 2
  AND sale_date >= '2022-11-01'
  AND sale_date < '2022-12-01'
ORDER BY quantity ASC;


-- QUESTION 3:
-- Calculate sales revenue and transaction count by category.
SELECT
    category,
    SUM(total_sale) AS net_sales,
    COUNT(transaction_id) AS total_transactions
FROM retail_sales
GROUP BY category
ORDER BY net_sales DESC;


-- QUESTION 4:
-- Calculate the average age of customers in the Beauty category.
SELECT
    ROUND(AVG(age), 2) AS avg_customer_age
FROM retail_sales
WHERE category = 'Beauty';


-- QUESTION 5:
-- Find transactions with total sales greater than 1,000.
SELECT *
FROM retail_sales
WHERE total_sale > 1000
ORDER BY total_sale DESC;


-- QUESTION 6:
-- Count transactions by gender and product category.
SELECT
    gender,
    category,
    COUNT(transaction_id) AS total_transactions
FROM retail_sales
GROUP BY gender, category
ORDER BY category, gender;


-- QUESTION 7:
-- Find the best-selling month in each year.
-- RANK() returns all months tied for the highest sales.
WITH monthly_sales AS (
    SELECT
        YEAR(sale_date) AS sales_year,
        MONTH(sale_date) AS sales_month,
        SUM(total_sale) AS total_sales,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY SUM(total_sale) DESC
        ) AS sales_rank
    FROM retail_sales
    GROUP BY YEAR(sale_date), MONTH(sale_date)
)
SELECT
    sales_year,
    sales_month,
    total_sales,
    sales_rank
FROM monthly_sales
WHERE sales_rank = 1
ORDER BY sales_year;


-- QUESTION 8:
-- Find the top five customers by total sales.
SELECT
    customer_id,
    SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC
LIMIT 5;


-- QUESTION 9:
-- Count unique customers in each product category.
SELECT
    category,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category
ORDER BY unique_customers DESC;


-- QUESTION 10:
-- Count transactions by time-of-day shift.
-- Morning: before 12:00
-- Afternoon: 12:00 to before 18:00
-- Evening: 18:00 onwards
SELECT
    CASE
        WHEN sale_time < '12:00:00' THEN 'MORNING'
        WHEN sale_time < '18:00:00' THEN 'AFTERNOON'
        ELSE 'EVENING'
    END AS shift,
    COUNT(*) AS total_transactions
FROM retail_sales
GROUP BY shift
ORDER BY total_transactions DESC;


-- ============================================================
-- SECTION 6: ADDITIONAL VALIDATION
-- ============================================================

-- 6.1 Total records
SELECT COUNT(*) AS total_records
FROM retail_sales;

-- 6.2 Overall sales revenue
SELECT SUM(total_sale) AS overall_sales
FROM retail_sales;

-- 6.3 Check duplicate transaction IDs.
-- The primary key should prevent duplicates in this table.
SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM retail_sales
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- 6.4 Overall business performance
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_quantity_sold,
    SUM(total_sale) AS total_revenue,
    ROUND(AVG(total_sale), 2) AS average_transaction_sale,
    SUM(cogs) AS total_cost,
    SUM(total_sale - cogs) AS total_profit
FROM retail_sales;


-- ============================================================
-- END OF PROJECT
-- ============================================================
