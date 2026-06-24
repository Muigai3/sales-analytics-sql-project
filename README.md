# sales-analytics-sql-project
SQL project for sales and customer analysis


# 📊 Sales & Customer Analytics SQL Project

## 📌 Project Overview

This project demonstrates end-to-end SQL data analysis on a retail sales dataset.  
It transforms raw transactional data into meaningful business insights using PostgreSQL.

The analysis focuses on **sales performance, customer behavior, product trends, and advanced customer segmentation** to simulate real-world data analytics workflows.

---

## 🎯 Business Objectives

This project answers key business questions such as:

- What are the total sales, orders, and customer base?
- How do sales perform over time (monthly and yearly trends)?
- Which products and categories generate the most revenue?
- Which countries contribute the most customers and sales?
- Who are the most valuable customers?
- How can customers be segmented based on behavior and value?

---

## 🧠 Key Insights

✔ Total customers, orders, and revenue  
✔ Sales trends over time (yearly & monthly)  
✔ Top and bottom performing products  
✔ Revenue by product category  
✔ Customer-level revenue analysis  
✔ Customer segmentation (VIP, Regular, New)  
✔ Recency, frequency, and monetary behavior analysis  

---

## 🛠️ Tools & Technologies

- PostgreSQL
- SQL (Advanced querying)
- Window Functions (LAG, SUM OVER, AVG OVER)
- Common Table Expressions (CTEs)
- Data aggregation & transformation
- Analytical thinking & KPI design

---

## 📁 Project Structure

```text
📂 sales-analytics-sql-project
│
├── 01_kpi_analysis.sql
│   → Key business KPIs (sales, orders, customers, products)
│
├── 02_business_analysis.sql
│   → Revenue analysis, product performance, customer insights
│
├── 03_customer_report_view.sql
│   → Customer segmentation view (VIP, AOV, Recency, Spend)
│
├── data/
│   ├── fact_sales.csv
│   ├── dim_customers.csv
│   ├── dim_products.csv
│
└── README.md
