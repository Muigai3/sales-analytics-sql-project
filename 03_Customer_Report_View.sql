
/* ==================================================================================================================
   CUSTOMERS ANALYTICS REPORT (POSTGRESQL VIEW)

   Purpose:
   This view consolidates key customer metrics, behavior patterns,
   and segmentation logic for business reporting and dashboarding.

   Highlights:
   1. Collects core customer and transaction data
   2. Builds customer-level aggregates
   3. Segments customers by age and value (VIP / REGULAR / NEW)
   4. Calculates key KPIs:
        - Total orders
        - Total sales
        - Total quantity purchased
        - Customer lifespan (months)
        - Recency (months since last order)
        - Average order value
        - Average monthly spend

   Output is designed for BI tools like Power BI
================================================================================================================== */

CREATE OR REPLACE VIEW report_customers AS 

WITH base_query AS 
(
    /* ==========================================================
       BASE DATASET
       Combines sales and customer information
       ========================================================== */

    SELECT 
        s.order_number,
        s.product_key,
        s.order_date,
        s.sales_amount,
        s.quantity,
        c.customer_key,
        c.customer_number,
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customers_name,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, c.birthdate))::INT AS customers_age
    FROM fact_sales s
    LEFT JOIN dim_customers c
        ON s.customer_key = c.customer_key
    LEFT JOIN dim_products p
        ON s.product_key = p.product_key
    WHERE s.order_date IS NOT NULL 
),

customers_aggregation AS 
(
    /* ==========================================================
       CUSTOMER-LEVEL METRICS
       Aggregates transactional data per customer
       ========================================================== */

    SELECT 
        customer_key,
        customer_number,
        customers_name,
        customers_age,

        COUNT(DISTINCT order_number) AS total_orders,
        COUNT(DISTINCT product_key) AS total_product,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,

        MAX(order_date) AS last_order_date,
        MIN(order_date) AS first_order_date,

        (
            EXTRACT(YEAR FROM AGE(MAX(order_date), MIN(order_date))) * 12
            +
            EXTRACT(MONTH FROM AGE(MAX(order_date), MIN(order_date)))
        ) AS life_span_months

    FROM base_query 
    GROUP BY 
        customer_key,
        customer_number,
        customers_name,
        customers_age
)

SELECT 
    customer_key,
    customer_number,
    customers_name,
    customers_age,

    total_orders,
    total_product,
    total_sales,
    total_quantity,
    life_span_months,

    /* ==========================================================
       AGE GROUP SEGMENTATION
       ========================================================== */
    CASE
        WHEN customers_age < 20 THEN 'Under 20'
        WHEN customers_age BETWEEN 20 AND 29 THEN '20 - 29'
        WHEN customers_age BETWEEN 30 AND 39 THEN '30 - 39'
        WHEN customers_age BETWEEN 40 AND 49 THEN '40 - 49'
        ELSE 'Above 50'
    END AS age_group,

    /* ==========================================================
       CUSTOMER VALUE SEGMENTATION
       ========================================================== */
    CASE 
        WHEN life_span_months >= 12 AND total_sales > 5000 THEN 'VIP'
        WHEN life_span_months >= 12 AND total_sales <= 5000 THEN 'REGULAR'
        ELSE 'NEW'
    END AS customers_segments,

    /* ==========================================================
       RECENCY (MONTHS SINCE LAST ORDER)
       ========================================================== */
    (
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, last_order_date)) * 12
        +
        EXTRACT(MONTH FROM AGE(CURRENT_DATE, last_order_date))
    ) AS recency,

    /* ==========================================================
       AVERAGE ORDER VALUE
       ========================================================== */
    CASE
        WHEN total_orders = 0 THEN 0
        ELSE total_sales / NULLIF(total_orders, 0)
    END AS avg_order_value,

    /* ==========================================================
       AVERAGE MONTHLY SPEND
       ========================================================== */
    CASE
        WHEN life_span_months = 0 THEN total_sales
        ELSE ROUND(total_sales / NULLIF(life_span_months, 0))
    END AS avg_monthly_spend

FROM customers_aggregation;


























SELECT *
FROM report_customers rc ;



