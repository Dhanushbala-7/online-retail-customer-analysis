-- ============================================
-- Project: Customer Retention & Revenue Analysis
-- Dataset: Online Retail II (UCI Machine Learning Repository)
-- Description: Data cleaning, revenue analysis, customer ranking, and growth trends
-- ============================================

CREATE DATABASE retail_analysis;
USE retail_analysis;

CREATE TABLE retail_data (
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME,
    Price DECIMAL(10,2),
    CustomerID INT,
    Country VARCHAR(100)
);

-- ============================================
-- Query 1: Preview Raw Data
-- Purpose: Inspect structure and sample records from raw dataset
-- Result: Confirms dataset loaded correctly with expected columns
-- ============================================
SELECT * FROM retail_data LIMIT 10;


-- ============================================
-- Query 2: Identify Return Transactions
-- Purpose: Detect refund transactions (Invoice starts with 'C')
-- Result: Confirms presence of returns that must be excluded
-- ============================================
SELECT * FROM retail_data 
WHERE Invoice LIKE 'C%' 
LIMIT 5;


-- ============================================
-- Query 3: Identify Missing Customer IDs
-- Purpose: Find transactions with NULL CustomerID (invalid for customer analysis)
-- Result: Confirms data quality issue requiring filtering
-- ============================================
SELECT * FROM retail_data 
WHERE CustomerID IS NULL 
LIMIT 5;


-- ============================================
-- Query 4: Create Clean Transactions Table
-- Purpose: Remove invalid records (returns, NULL customers, negative/zero values)
-- Result: Clean dataset created for accurate analysis
-- ============================================
CREATE TABLE clean_transactions AS
SELECT * FROM retail_data
WHERE CustomerID IS NOT NULL
AND Quantity > 0
AND Price > 0
AND Invoice NOT LIKE 'C%';


-- ============================================
-- Query 5: Total Revenue by Country
-- Purpose: Calculate revenue distribution across countries
-- Result: UK dominates revenue (~£14.7M, majority share)
-- ============================================
SELECT 
    Country,
    SUM(Quantity * Price) AS total_revenue
FROM clean_transactions
GROUP BY Country
ORDER BY total_revenue DESC;


-- ============================================
-- Query 6: Top 10 Customers by Revenue
-- Purpose: Identify highest-value customers based on total spend
-- Result: Highlights revenue concentration among top customers
-- ============================================
SELECT 
    CustomerID, 
    SUM(Quantity * Price) AS total_revenue 
FROM clean_transactions 
GROUP BY CustomerID 
ORDER BY total_revenue DESC 
LIMIT 10;


-- ============================================
-- Query 7: Rank All Customers by Revenue
-- Purpose: Rank customers using window function (RANK)
-- Result: Full customer ranking (ties allowed)
-- ============================================
WITH customer_revenue AS (
    SELECT 
        CustomerID,
        SUM(Quantity * Price) AS total_revenue
    FROM clean_transactions
    GROUP BY CustomerID
)
SELECT 
    CustomerID,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM customer_revenue
ORDER BY revenue_rank;


-- ============================================
-- Query 8: Top 5 Customers (Strict Ranking)
-- Purpose: Retrieve exact top 5 customers using ROW_NUMBER (no ties)
-- Result: Clean top-5 list for business focus
-- ============================================
WITH customer_revenue AS (
    SELECT 
        CustomerID,
        SUM(Quantity * Price) AS total_revenue
    FROM clean_transactions
    GROUP BY CustomerID
),
ranked AS (
    SELECT 
        CustomerID,
        total_revenue,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM customer_revenue
)
SELECT * 
FROM ranked 
WHERE revenue_rank <= 5;


-- ============================================
-- Query 9: Monthly Revenue Trend
-- Purpose: Aggregate total revenue by month for trend analysis
-- Result: Time-series view of business performance
-- ============================================
SELECT 
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS month_key,    
    DATE_FORMAT(InvoiceDate, '%b %Y') AS month_display,
    SUM(Quantity * Price) AS total_revenue
FROM clean_transactions
GROUP BY month_key, month_display
ORDER BY month_key;


-- ============================================
-- Query 10: Month-over-Month Growth (Using LAG)
-- Purpose: Calculate previous month revenue and growth %
-- Result: Identifies growth trends and performance fluctuations over time
-- ============================================
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(InvoiceDate, '%Y-%m') AS month_key,
        DATE_FORMAT(InvoiceDate, '%b %Y') AS month_display,
        SUM(Quantity * Price) AS total_revenue
    FROM clean_transactions
    GROUP BY month_key, month_display
),

with_lag AS (
    SELECT 
        month_key,
        month_display,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY month_key) AS prev_month_revenue
    FROM monthly_revenue
),

growth AS (
    SELECT 
		month_key,
        month_display,
        total_revenue,
        prev_month_revenue,
        ROUND(
            (total_revenue - prev_month_revenue) / prev_month_revenue * 100, 
            2
        ) AS growth_pct
    FROM with_lag
)

SELECT * FROM growth
ORDER BY month_key;

-- ============================================
-- Query 11: Cohort Retention Analysis
-- Purpose: Track how many customers return each month after first purchase
-- Result: Shows retention rates per cohort over time
-- ============================================

WITH customer_cohorts AS (
    SELECT 
        CustomerID,
        DATE_FORMAT(MIN(InvoiceDate), '%Y-%m') AS cohort_month
    FROM clean_transactions
    GROUP BY CustomerID
),

customer_purchases AS (     
SELECT          
ct.CustomerID,         
cc.cohort_month,         
DATE_FORMAT(ct.InvoiceDate, '%Y-%m') AS purchase_month, 
TIMESTAMPDIFF(
    MONTH,
    STR_TO_DATE(CONCAT(cc.cohort_month, '-01'), '%Y-%m-%d'),
    ct.InvoiceDate
) AS month_number
    FROM clean_transactions ct 
    JOIN customer_cohorts cc ON ct.CustomerID = cc.CustomerID 
),
cohort_retention AS (
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT CustomerID) AS customer_count
    FROM customer_purchases
    GROUP BY cohort_month, month_number
)
Select * from cohort_retention;
