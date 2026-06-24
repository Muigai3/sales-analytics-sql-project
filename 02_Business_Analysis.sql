
/* ==========================================================
   ADVANCED SALES ANALYTICS PROJECT (POSTGRESQL)

   Project Overview:
   This project performs advanced SQL analysis on sales data,
   including time series analysis, product performance,
   customer segmentation, and part-to-whole analysis.

   Key Skills Demonstrated:
   • Data type transformation
   • Time series analysis (yearly & monthly trends)
   • Window functions (LAG, SUM OVER, AVG OVER)
   • Running totals
   • Cohort-style product performance analysis
   • Customer segmentation (RFM-style logic)
   • Part-to-whole (percentage contribution analysis)

   Database: PostgreSQL
   Schema: ANALYSIS
   ========================================================== */


/* ==========================================================
   TASK 1 | SALES PERFORMANCE OVER TIME (YEARLY ANALYSIS)
   Analyzes total sales performance by year
   ========================================================== */

SELECT
    EXTRACT(YEAR FROM s.order_date) AS year,
    SUM(s.sales_amount) AS total_sales
FROM fact_sales s
GROUP BY EXTRACT(YEAR FROM s.order_date)
ORDER BY year DESC;


/* Quick validation: checking distinct years in dataset */

SELECT DISTINCT 
    EXTRACT(YEAR FROM order_date)
FROM fact_sales;


/* ==========================================================
   TASK 2 | MONTHLY SALES + RUNNING TOTAL
   Calculates monthly sales and cumulative sales over time
   ========================================================== */

SELECT
    year,
    month,
    total_sales,
    SUM(total_sales) OVER (
        PARTITION BY year
        ORDER BY month_number
    ) AS running_total
FROM (
    SELECT
        EXTRACT(YEAR FROM order_date) AS year,
        EXTRACT(MONTH FROM order_date) AS month_number,
        TO_CHAR(order_date, 'FMMonth') AS month,
        SUM(sales_amount) AS total_sales
    FROM fact_sales
    GROUP BY 1, 2, 3
) t
ORDER BY year, month_number;


/* ==========================================================
   TASK 3 | PRODUCT PERFORMANCE YEAR-OVER-YEAR ANALYSIS
   Compares product sales across years and against averages
   using window functions (AVG, LAG)
   ========================================================== */

WITH yearly_product_sale AS (
    SELECT 
        p.product_name,
        EXTRACT(YEAR FROM s.order_date)::INT AS order_year,
        SUM(s.sales_amount) AS current_sales
    FROM fact_sales s
    LEFT JOIN dim_products p
        ON s.product_key = p.product_key
    WHERE s.order_date IS NOT NULL
    GROUP BY p.product_name, EXTRACT(YEAR FROM s.order_date)
),

sales_analysis AS (
    SELECT
        *,
        ROUND(AVG(current_sales) OVER (PARTITION BY product_name)) AS average_sales,
        LAG(current_sales) OVER (
            PARTITION BY product_name 
            ORDER BY order_year
        ) AS previous_year
    FROM yearly_product_sale
)

SELECT
    order_year,
    product_name,
    current_sales,
    average_sales,
    current_sales - average_sales AS diff_avg,

    CASE
        WHEN current_sales > average_sales THEN 'Above Avg'
        WHEN current_sales < average_sales THEN 'Below Avg'
        ELSE 'Avg'
    END AS avg_change,

    previous_year,
    current_sales - previous_year AS diff_previous_year,

    CASE
        WHEN previous_year IS NULL THEN 'N/A'
        WHEN current_sales > previous_year THEN 'Increase'
        WHEN current_sales < previous_year THEN 'Decrease'
        ELSE 'No Change'
    END AS previous_change

FROM sales_analysis
ORDER BY product_name, order_year;


/* ==========================================================
   TASK 4 | PART-TO-WHOLE ANALYSIS (CATEGORY CONTRIBUTION)
   Measures how much each category contributes to total sales
   ========================================================== */

WITH performance_sales AS (
    SELECT
        p.category,
        SUM(sales_amount) AS total_sales
    FROM fact_sales s
    LEFT JOIN dim_products p
        ON s.product_key = p.product_key
    GROUP BY p.category
)

SELECT 
    category,
    total_sales,
    SUM(total_sales) OVER() AS overall_sales,
    CONCAT(
        ROUND((total_sales / SUM(total_sales) OVER()) * 100, 2),
        '%'
    ) AS percentage_sales
FROM performance_sales
ORDER BY total_sales DESC;


/* ==========================================================
   TASK 5 | PRODUCT COST SEGMENTATION
   Groups products into cost ranges and counts distribution
   ========================================================== */

WITH product_segment AS (
    SELECT 
        product_key,
        product_name,
        cost,
        CASE
            WHEN cost < 100 THEN 'Below 100'
            WHEN cost BETWEEN 100 AND 500 THEN '100-500'
            WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS cost_range
    FROM dim_products
)

SELECT 
    cost_range,
    COUNT(product_key) AS total_products
FROM product_segment
GROUP BY cost_range
ORDER BY total_products DESC;


/* ==========================================================
   TASK 6 | CUSTOMER SEGMENTATION (VIP / REGULAR / NEW)
   Groups customers based on tenure and spending behavior
   ========================================================== */

WITH customers_spending AS (
    SELECT 
        c.customer_key,
        SUM(s.sales_amount) AS total_sales,
        MAX(s.order_date) AS latest_date,
        MIN(s.order_date) AS earliest_date,
        (
            EXTRACT(YEAR FROM AGE(MAX(s.order_date), MIN(s.order_date))) * 12
            +
            EXTRACT(MONTH FROM AGE(MAX(s.order_date), MIN(s.order_date)))
        )::INT AS life_span
    FROM fact_sales s
    LEFT JOIN dim_customers c
        ON s.customer_key = c.customer_key
    GROUP BY c.customer_key
)

SELECT 
    customers_segments,
    COUNT(customer_key) AS total_customers
FROM (
    SELECT 
        customer_key,
        total_sales,
        life_span,
        CASE 
            WHEN life_span >= 12 AND total_sales > 5000 THEN 'VIP'
            WHEN life_span >= 12 AND total_sales <= 5000 THEN 'REGULAR'
            ELSE 'NEW'
        END AS customers_segments
    FROM customers_spending
) t
GROUP BY customers_segments
ORDER BY total_customers DESC;

















