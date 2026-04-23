-- ============================================
-- Project: Customer Retention & Revenue Analysis
-- Dataset: Online Retail II (UCI Machine Learning Repository)
-- Description: Data cleaning, revenue analysis, customer ranking, and cohort retention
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
-- Purpose: Validate dataset structure and sample records
-- Result: Confirms successful data load
-- ============================================
SELECT * FROM retail_data LIMIT 10;


-- ============================================
-- Query 2: Identify Return Transactions
-- Purpose: Detect refund transactions (Invoice starts with 'C')
-- Result: Confirms returns exist and must be excluded
-- ============================================
SELECT * FROM retail_data 
WHERE Invoice LIKE 'C%' 
LIMIT 5;


-- ============================================
-- Query 3: Identify Missing Customer IDs
-- Purpose: Detect transactions without CustomerID
-- Result: Confirms presence of anonymous transactions (to be removed)
-- ============================================
SELECT * FROM retail_data 
WHERE CustomerID IS NULL 
LIMIT 5;


-- ============================================
-- Query 4: Create Clean Transactions Table
-- Purpose: Remove invalid data (returns, null customers, negative/zero values)
-- Result: Clean dataset ready for analysis (~805K rows)
-- ============================================
CREATE TABLE clean_transactions AS
SELECT * FROM retail_data
WHERE CustomerID IS NOT NULL
AND Quantity > 0
AND Price > 0
AND Invoice NOT LIKE 'C%';


-- ============================================
-- Query 5: Revenue by Country
-- Purpose: Analyze geographic revenue distribution
-- Result: UK contributes ~92% (~£14.7M) → high dependency risk
-- ============================================
SELECT 
    Country,
    SUM(Quantity * Price) AS total_revenue
FROM clean_transactions
GROUP BY Country
ORDER BY total_revenue DESC;


-- ============================================
-- Query 6: Top 10 Customers by Revenue
-- Purpose: Identify highest-value customers
-- Result: Strong revenue concentration among top customers
-- ============================================
SELECT 
    CustomerID, 
    SUM(Quantity * Price) AS total_revenue 
FROM clean_transactions 
GROUP BY CustomerID 
ORDER BY total_revenue DESC 
LIMIT 10;


-- ============================================
-- Query 7: Customer Ranking (RANK)
-- Purpose: Rank all customers by revenue (ties allowed)
-- Result: Full customer ranking distribution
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
-- Query 8: Top 5 Customers (ROW_NUMBER)
-- Purpose: Get exact top 5 customers (no ties)
-- Result: Clean prioritization list for key account management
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
-- Purpose: Analyze revenue trend over time
-- Result: Identifies seasonality (Oct-Nov peaks, Feb dip)
-- ============================================
SELECT 
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS month_key,    
    DATE_FORMAT(InvoiceDate, '%b %Y') AS month_display,
    SUM(Quantity * Price) AS total_revenue
FROM clean_transactions
GROUP BY month_key, month_display
ORDER BY month_key;


-- ============================================
-- Query 10: Month-over-Month Growth
-- Purpose: Calculate revenue growth % using LAG
-- Result: Highlights growth spikes and declines
-- ============================================
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(InvoiceDate, '%Y-%m') AS month_key,
        SUM(Quantity * Price) AS total_revenue
    FROM clean_transactions
    GROUP BY month_key
),
with_lag AS (
    SELECT 
        month_key,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY month_key) AS prev_month_revenue
    FROM monthly_revenue
)
SELECT 
    month_key,
    total_revenue,
    prev_month_revenue,
    ROUND(
        (total_revenue - prev_month_revenue) / prev_month_revenue * 100, 
        2
    ) AS growth_pct
FROM with_lag
ORDER BY month_key;


-- ============================================
-- Query 11: Cohort Retention Analysis (FINAL)
-- Purpose: Measure customer retention over time by cohort
-- Result: Reveals retention decay, cohort quality, and churn patterns
-- ============================================

WITH customer_cohorts AS (
    -- Step 1: Assign each customer to their first purchase month
    SELECT 
        CustomerID,
        DATE_FORMAT(MIN(InvoiceDate), '%Y-%m') AS cohort_month
    FROM clean_transactions
    GROUP BY CustomerID
),

customer_purchases AS (
    -- Step 2: Calculate months since first purchase
    SELECT          
        ct.CustomerID,         
        cc.cohort_month,         
        TIMESTAMPDIFF(
            MONTH,
            STR_TO_DATE(CONCAT(cc.cohort_month, '-01'), '%Y-%m-%d'),
            ct.InvoiceDate
        ) AS month_number
    FROM clean_transactions ct 
    JOIN customer_cohorts cc 
        ON ct.CustomerID = cc.CustomerID 
),

cohort_retention AS (
    -- Step 3: Count customers per cohort per month
    SELECT
        cohort_month,
        month_number,
        COUNT(DISTINCT CustomerID) AS customer_count
    FROM customer_purchases
    GROUP BY cohort_month, month_number
),

cohort_pivot AS (
    -- Step 4: Pivot into cohort table format
    SELECT
        cohort_month,
        SUM(CASE WHEN month_number = 0 THEN customer_count END) AS M0,
        SUM(CASE WHEN month_number = 1 THEN customer_count END) AS M1,
        SUM(CASE WHEN month_number = 2 THEN customer_count END) AS M2,
        SUM(CASE WHEN month_number = 3 THEN customer_count END) AS M3,
        SUM(CASE WHEN month_number = 4 THEN customer_count END) AS M4,
        SUM(CASE WHEN month_number = 5 THEN customer_count END) AS M5,
        SUM(CASE WHEN month_number = 6 THEN customer_count END) AS M6,
        SUM(CASE WHEN month_number = 7 THEN customer_count END) AS M7,
        SUM(CASE WHEN month_number = 8 THEN customer_count END) AS M8,
        SUM(CASE WHEN month_number = 9 THEN customer_count END) AS M9,
        SUM(CASE WHEN month_number = 10 THEN customer_count END) AS M10,
        SUM(CASE WHEN month_number = 11 THEN customer_count END) AS M11,
        SUM(CASE WHEN month_number = 12 THEN customer_count END) AS M12
    FROM cohort_retention
    GROUP BY cohort_month
)

-- Final Output: Retention percentages
SELECT
    cohort_month,
    M0,
    ROUND(M1/M0*100, 1) AS M1_pct,
    ROUND(M2/M0*100, 1) AS M2_pct,
    ROUND(M3/M0*100, 1) AS M3_pct,
    ROUND(M4/M0*100, 1) AS M4_pct,
    ROUND(M5/M0*100, 1) AS M5_pct,
    ROUND(M6/M0*100, 1) AS M6_pct,
    ROUND(M7/M0*100, 1) AS M7_pct,
    ROUND(M8/M0*100, 1) AS M8_pct,
    ROUND(M9/M0*100, 1) AS M9_pct,
    ROUND(M10/M0*100, 1) AS M10_pct,
    ROUND(M11/M0*100, 1) AS M11_pct,
    ROUND(M12/M0*100, 1) AS M12_pct
FROM cohort_pivot
ORDER BY cohort_month;
