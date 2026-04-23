# Customer Retention & Revenue Analysis
**Tools:** SQL (MySQL) · Python · Pandas · Seaborn · Matplotlib  
**Domain:** E-commerce / Retail  
**Dataset:** Online Retail II — UCI Machine Learning Repository (1M+ transactions)

---

## Business Problem
This retailer operates across 6 countries with 4,000+ customers. Despite strong revenue numbers, there was no visibility into:
- Why revenue fluctuates month to month
- Which customers drive long-term value vs one-time purchases
- How many customers are lost after their first purchase

This analysis answers all three questions using SQL and Python.

---

## Key Business Findings

**1. Geographic Revenue Concentration Risk**
The UK generates 92% of total revenue (£14.7M of £16M).
A single market dependency creates significant business risk.
→ EIRE, Netherlands, and Germany show organic demand — prime expansion targets.

**2. Customer Retention Crisis**
65% of new customers never return after their first purchase.
The business spends heavily on acquisition but loses 2 in 3 customers immediately.
→ A post-purchase email sequence targeting first-time buyers within 30 days is recommended.

**3. Seasonal Revenue Predictability**
Revenue peaks consistently in October-November (+13% to +25% MoM) and drops in January-February (-18% to -35%) every year without exception.
→ Marketing budgets should be front-loaded to September-October to amplify peak season.

**4. High-Value Customer Concentration**
Top customer generates £608K — 4.14% of total revenue alone.
Top 3 customers combined = £1.45M (9.8% of revenue).
→ Key account management and dedicated retention programs required immediately.

**5. Seasonal Repeat Buyer Pattern**
December 2009 cohort shows peak retention at Month 11 (49.5%) — returning for the next Christmas season.
These customers operate on an annual cycle, not monthly.
→ Annual re-engagement campaigns every October targeting previous Christmas buyers.

---

## Technical Approach

### Data Cleaning (SQL)
- Removed 243,007 rows with NULL CustomerID (guest transactions)
- Separated return transactions (Invoice prefix 'C')
- Removed zero-price and negative quantity records
- Final clean dataset: 805,531 rows (75% of raw data)

### Analysis (SQL)
- Revenue aggregation by country and customer
- Customer ranking using RANK() and ROW_NUMBER() window functions
- Month-over-month growth using LAG() window function
- Cohort assignment using MIN(InvoiceDate) per customer
- Retention calculation using TIMESTAMPDIFF and CASE WHEN pivot

### Visualization (Python)
- Cohort retention heatmap using Seaborn
- Color-coded by retention rate (red = low, yellow = high)

---

## Repository Structure

| File | Description |
|---|---|
| `retail_queries.sql` | All SQL queries with business context |
| `cohort_heatmap.py` | Python cohort visualization code |
| `cohort_data.csv` | Exported cohort retention data |
| `cohort_heatmap.png` | Final retention heatmap |
| `data_preparation.py` | Data loading and combining script |
| `README.md` | This file |

---

## Cohort Retention Heatmap
![Cohort Heatmap](cohort_heatmap.png)