-- =============================================


-- Ecommerce Insights Delivery Optimization Analysis  - SQL QUERIES


-- =============================================


-- Developed by Ryadul Seam** — Data Analytics & Power BI Consultant, Founder of Seam Analytics 


-- =============================================


-- check the data type  


-- =============================================

SELECT column_name
FROM information_schema.columns
WHERE table_name = 'ecommerce_data' ;

SELECT column_name
FROM information_schema.columns
WHERE table_name = 'us_state_long_lat_codes' ;

select * from ecommerce_data 
limit 15 ;


select * from us_state_long_lat_codes
limit 15 ;



-- Overall KPIs (YTD style – adjust year filter as needed)
WITH params AS (
    SELECT 
        DATE '2022-01-01' AS ytd_start,
        DATE '2022-12-31' AS ytd_end,
        DATE_TRUNC('month', CURRENT_DATE)::DATE AS mtd_start,
        CURRENT_DATE AS mtd_end
)
SELECT
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS ytd_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS ytd_profit,
    SUM(order_quantity) AS ytd_quantity,
    ROUND(
        (SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 
        2
    ) AS ytd_profit_margin_pct
FROM ecommerce_data e
CROSS JOIN params
WHERE TO_DATE(e.order_date, 'DD-MM-YYYY') 
      BETWEEN params.ytd_start AND params.ytd_end;

--  Month-to-Date (MTD) Sales, Profit, Quantity, and Margin
WITH date_bounds AS (
    SELECT 
        DATE_TRUNC('month', CURRENT_DATE)::DATE AS mtd_start,
        CURRENT_DATE::DATE AS mtd_end
)
SELECT
    COALESCE(ROUND(SUM(e.sales_per_order)::NUMERIC, 2), 0) AS mtd_sales,
    COALESCE(ROUND(SUM(e.profit_per_order)::NUMERIC, 2), 0) AS mtd_profit,
    COALESCE(SUM(e.order_quantity), 0) AS mtd_quantity,
    COALESCE(
        ROUND(
            (SUM(e.profit_per_order) / NULLIF(SUM(e.sales_per_order), 0) * 100)::NUMERIC, 
            2
        ), 
        0
    ) AS mtd_profit_margin_pct
FROM ecommerce_data e
CROSS JOIN date_bounds d
WHERE TO_DATE(e.order_date, 'DD-MM-YYYY') 
      BETWEEN d.mtd_start AND d.mtd_end;


--  City-wise Sales Trend
SELECT
    customer_city,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS ytd_sales,
    ROUND(SUM(
        CASE WHEN EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = EXTRACT(YEAR FROM CURRENT_DATE) - 1
             THEN sales_per_order ELSE 0 END
    )::NUMERIC, 2) AS pytd_sales,
    ROUND(
        (
            SUM(sales_per_order)::NUMERIC -
            SUM(CASE WHEN EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = EXTRACT(YEAR FROM CURRENT_DATE) - 1
                     THEN sales_per_order ELSE 0 END)::NUMERIC
        )
        / NULLIF(
            SUM(CASE WHEN EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = EXTRACT(YEAR FROM CURRENT_DATE) - 1
                     THEN sales_per_order ELSE 0 END)::NUMERIC, 0
        ) * 100, 
        2
    ) AS yoy_sales_pct,
    CASE 
        WHEN SUM(sales_per_order) > SUM(
            CASE WHEN EXTRACT(YEAR FROM TO_DATE(order_date, 'DD-MM-YYYY')) = EXTRACT(YEAR FROM CURRENT_DATE) - 1
                 THEN sales_per_order ELSE 0 END
        ) THEN '▲' ELSE '▼'
    END AS trend
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2021-01-01'
GROUP BY customer_city
ORDER BY ytd_sales DESC;


--  Top 5 Products by Year-to-Date (YTD) Sales
SELECT
    product_name,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS ytd_sales
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY product_name
ORDER BY ytd_sales DESC
LIMIT 5;

--  Top 5 Products by Year-to-Date (YTD) Profit
SELECT
    product_name,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS ytd_profit
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY product_name
ORDER BY ytd_profit DESC
LIMIT 5;

--  Bottom 5 Products by Year-to-Date (YTD) Sales
SELECT
    product_name,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS ytd_sales
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY product_name
ORDER BY ytd_sales ASC
LIMIT 5;

--  Bottom 5 Products by Year-to-Date (YTD) Profit
SELECT
    product_name,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS ytd_profit
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY product_name
ORDER BY ytd_profit ASC
LIMIT 5;


-- YTD Sales by Delivery Status
WITH sales_data AS (
    SELECT 
        delivery_status,
        SUM(sales_per_order) AS total_sales
    FROM ecommerce_data
    WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
    GROUP BY delivery_status
)
SELECT
    delivery_status,
    ROUND(total_sales::NUMERIC, 2) AS total_sales,
    ROUND((total_sales::NUMERIC * 100) / (SUM(total_sales) OVER ())::NUMERIC, 2) AS pct_of_total
FROM sales_data
ORDER BY total_sales DESC;


--  Weekday Sales Trend (YTD)
SELECT
    TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Dy') AS weekday,
    EXTRACT(DOW FROM TO_DATE(order_date, 'DD-MM-YYYY')) AS dow,  -- 0 = Sunday
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Dy'),
         EXTRACT(DOW FROM TO_DATE(order_date, 'DD-MM-YYYY'))
ORDER BY dow;


-- Month-wise Sales Trend (YTD)
SELECT
    TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Month') AS month_name,
    EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')) AS month_num,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY 
    TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Month'),
    EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY'))
ORDER BY month_num;


-- Customer Segment Performance (YTD)
SELECT
    customer_segment,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    SUM(order_quantity) AS total_quantity
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY customer_segment
ORDER BY total_sales DESC;


-- Category-wise Sales Distribution (YTD)
WITH category_sales AS (
    SELECT 
        category_name,
        SUM(sales_per_order) AS total_sales
    FROM ecommerce_data
    WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
    GROUP BY category_name
)
SELECT
    category_name,
    ROUND(total_sales::NUMERIC, 2) AS total_sales,
    ROUND((total_sales::NUMERIC * 100) / (SUM(total_sales) OVER ())::NUMERIC, 2) AS pct_of_total
FROM category_sales
ORDER BY total_sales DESC;


-- State-wise Sales and Order Count (YTD)
SELECT
    e.customer_state,
    s.name AS state_name,
    s.latitude,
    s.longitude,
    ROUND(SUM(e.sales_per_order)::NUMERIC, 2) AS total_sales,
    COUNT(DISTINCT e.order_id) AS order_count
FROM ecommerce_data e
JOIN us_state_long_lat_codes s 
    ON UPPER(e.customer_state) = UPPER(s.state)
WHERE TO_DATE(e.order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY e.customer_state, s.name, s.latitude, s.longitude
ORDER BY total_sales DESC;


-- Customer Order Export (Latest 1000 Orders)
SELECT
    customer_id,
    customer_first_name || ' ' || customer_last_name AS customer_name,
    customer_city,
    customer_country,
    customer_segment,
    category_name,
    customer_state,
    TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Day') AS order_day,
    order_id,
    product_name,
    sales_per_order,
    profit_per_order,
    order_quantity,
    delivery_status,
    shipping_type
FROM ecommerce_data
ORDER BY TO_DATE(order_date, 'DD-MM-YYYY') DESC
LIMIT 1000;   -- remove limit for full export


-- Late Delivery Impact on Profit
SELECT
    delivery_status,
    COUNT(*) AS orders,
    ROUND(AVG(profit_per_order)::NUMERIC, 2) AS avg_profit,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND(AVG(days_for_shipment_real - days_for_shipment_scheduled)::NUMERIC, 1) AS avg_delay_days
FROM ecommerce_data
GROUP BY delivery_status
ORDER BY total_profit DESC;

-- High-Discount Low-Profit Products (potential optimization)
SELECT
    product_name,
    category_name,
    ROUND(AVG(order_item_discount)::NUMERIC, 2) AS avg_discount,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
GROUP BY product_name, category_name
HAVING SUM(profit_per_order) < 0 OR AVG(order_item_discount) > 50
ORDER BY total_profit ASC
LIMIT 20;

-- Customer Lifetime Value Proxy (top customers)
SELECT
    customer_id,
    customer_first_name || ' ' || customer_last_name AS customer_name,
    customer_segment,
    customer_city,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND(AVG(sales_per_order)::NUMERIC, 2) AS avg_order_value
FROM ecommerce_data
GROUP BY customer_id, customer_first_name, customer_last_name, customer_segment, customer_city
ORDER BY total_profit DESC
LIMIT 25;

-- Shipping Type Efficiency
SELECT
    shipping_type,
    delivery_status,
    COUNT(*) AS shipments,
    ROUND(AVG(days_for_shipment_real)::NUMERIC, 1) AS avg_actual_days,
    ROUND(AVG(days_for_shipment_scheduled)::NUMERIC, 1) AS avg_scheduled_days,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit
FROM ecommerce_data
GROUP BY shipping_type, delivery_status
ORDER BY shipping_type, total_profit DESC;

-- Regional Performance + Growth Opportunity
SELECT
    customer_region,
    customer_state,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
WHERE TO_DATE(order_date, 'DD-MM-YYYY') >= DATE '2022-01-01'
GROUP BY customer_region, customer_state
ORDER BY total_sales DESC;

-- Month-over-Month Growth with Category Breakdown
SELECT
    DATE_TRUNC('month', TO_DATE(order_date, 'DD-MM-YYYY')) AS month,
    category_name,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS profit
FROM ecommerce_data
GROUP BY DATE_TRUNC('month', TO_DATE(order_date, 'DD-MM-YYYY')), category_name
ORDER BY month, sales DESC;

-- Products with High Quantity but Low Margin (upsell / bundle candidates)
SELECT
    product_name,
    category_name,
    SUM(order_quantity) AS total_qty,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
GROUP BY product_name, category_name
HAVING SUM(order_quantity) > 50
ORDER BY margin_pct ASC, total_qty DESC
LIMIT 15;


-- Customers with multiple orders (loyalty indicator)
SELECT
    customer_id,
    customer_first_name || ' ' || customer_last_name AS customer_name,
    customer_segment,
    customer_city,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS lifetime_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS lifetime_profit,
    MIN(TO_DATE(order_date, 'DD-MM-YYYY')) AS first_order,
    MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order,
    (MAX(TO_DATE(order_date, 'DD-MM-YYYY')) - MIN(TO_DATE(order_date, 'DD-MM-YYYY'))) AS customer_lifespan_days
FROM ecommerce_data
GROUP BY customer_id, customer_first_name, customer_last_name, customer_segment, customer_city
HAVING COUNT(DISTINCT order_id) >= 2
ORDER BY lifetime_profit DESC
LIMIT 30;


-- One-time buyers who haven't ordered recently
SELECT
    customer_id,
    customer_first_name || ' ' || customer_last_name AS customer_name,
    customer_segment,
    customer_city,
    customer_state,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_spent,
    MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order_date,
    (CURRENT_DATE - MAX(TO_DATE(order_date, 'DD-MM-YYYY'))) AS days_since_last_order
FROM ecommerce_data
GROUP BY customer_id, customer_first_name, customer_last_name, customer_segment, customer_city, customer_state
HAVING COUNT(DISTINCT order_id) = 1
   AND MAX(TO_DATE(order_date, 'DD-MM-YYYY')) < CURRENT_DATE - INTERVAL '90 days'
ORDER BY total_spent DESC
LIMIT 50;



-- Does higher discount actually drive more profit?
SELECT
    CASE 
        WHEN order_item_discount = 0 THEN 'No Discount'
        WHEN order_item_discount <= 20 THEN 'Low (1-20)'
        WHEN order_item_discount <= 50 THEN 'Medium (21-50)'
        WHEN order_item_discount <= 100 THEN 'High (51-100)'
        ELSE 'Very High (100+)'
    END AS discount_bucket,
    COUNT(*) AS order_items,
    ROUND(AVG(sales_per_order)::NUMERIC, 2) AS avg_sales,
    ROUND(AVG(profit_per_order)::NUMERIC, 2) AS avg_profit,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
GROUP BY 1
ORDER BY 1;



-- Shipping Type Efficiency + Late Delivery Impact
SELECT
    shipping_type,
    delivery_status,
    COUNT(*) AS shipments,
    ROUND(AVG(days_for_shipment_real - days_for_shipment_scheduled)::NUMERIC, 1) AS avg_delay_days,
    ROUND(AVG(profit_per_order)::NUMERIC, 2) AS avg_profit,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) * 100.0 / COUNT(*))::NUMERIC, 1) AS late_delivery_pct
FROM ecommerce_data
GROUP BY shipping_type, delivery_status
ORDER BY shipping_type, total_profit DESC;


-- Category + Segment Performance
SELECT
    category_name,
    customer_segment,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    SUM(order_quantity) AS total_qty,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
GROUP BY category_name, customer_segment
ORDER BY total_profit DESC;


-- City/State/Region Performance (filtered for meaningful volume)
SELECT
    customer_city,
    customer_state,
    customer_region,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
FROM ecommerce_data
GROUP BY customer_city, customer_state, customer_region
HAVING SUM(sales_per_order) > 5000          -- only meaningful volume
ORDER BY margin_pct ASC, total_sales DESC
LIMIT 20;


-- Simple version: products often appearing in same order
WITH order_products AS (
    SELECT order_id, product_name
    FROM ecommerce_data
)
SELECT
    a.product_name AS product_a,
    b.product_name AS product_b,
    COUNT(*) AS times_bought_together
FROM order_products a
JOIN order_products b 
    ON a.order_id = b.order_id 
   AND a.product_name < b.product_name
GROUP BY a.product_name, b.product_name
HAVING COUNT(*) >= 5
ORDER BY times_bought_together DESC
LIMIT 20;


-- Month + Category Performance
SELECT
    EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')) AS month_num,
    TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Month') AS month_name,
    category_name,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS profit,
    SUM(order_quantity) AS quantity
FROM ecommerce_data
GROUP BY EXTRACT(MONTH FROM TO_DATE(order_date, 'DD-MM-YYYY')),
         TO_CHAR(TO_DATE(order_date, 'DD-MM-YYYY'), 'Month'),
         category_name
ORDER BY month_num, sales DESC;

-- Delivery Status Performance
SELECT
    delivery_status,
    COUNT(*) AS orders,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS profit,
    ROUND(AVG(profit_per_order)::NUMERIC, 2) AS avg_profit_per_order
FROM ecommerce_data
GROUP BY delivery_status
ORDER BY profit DESC;

-- City/State Profitability (only meaningful volume)
SELECT
    customer_city,
    customer_state,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
    ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM ecommerce_data
GROUP BY customer_city, customer_state
HAVING SUM(sales_per_order) > 10000
ORDER BY margin_pct DESC
LIMIT 15;

-- Monthly Order Trends
SELECT
    DATE_TRUNC('month', TO_DATE(order_date, 'DD-MM-YYYY')) AS month,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
    ROUND((SUM(sales_per_order) / COUNT(DISTINCT order_id))::NUMERIC, 2) AS avg_order_value,
    ROUND((SUM(profit_per_order) / COUNT(DISTINCT order_id))::NUMERIC, 2) AS avg_profit_per_order
FROM ecommerce_data
GROUP BY DATE_TRUNC('month', TO_DATE(order_date, 'DD-MM-YYYY'))
ORDER BY month;



-- RFM Analysis (Recency, Frequency, Monetary) – Customer Segmentation
WITH rfm_base AS (
    SELECT
        customer_id,
        customer_first_name || ' ' || customer_last_name AS customer_name,
        customer_segment,
        customer_city,
        customer_state,
        MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order_date,
        (CURRENT_DATE - MAX(TO_DATE(order_date, 'DD-MM-YYYY'))) AS recency_days,
        COUNT(DISTINCT order_id) AS frequency,
        ROUND(SUM(sales_per_order)::NUMERIC, 2) AS monetary
    FROM ecommerce_data
    GROUP BY customer_id, customer_first_name, customer_last_name, 
             customer_segment, customer_city, customer_state
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days ASC) AS r_score,      -- lower days = better
        NTILE(5) OVER (ORDER BY frequency DESC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC) AS m_score
    FROM rfm_base
)
SELECT
    customer_id,
    customer_name,
    customer_segment,
    customer_city,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS rfm_total,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Promising'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Lost'
        WHEN m_score >= 4 THEN 'Big Spenders'
        ELSE 'Others'
    END AS customer_segment_rfm
FROM rfm_scores
ORDER BY rfm_total DESC, monetary DESC;



-- Customer Cohort Analysis (Retention by First Purchase Month)
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(TO_DATE(order_date, 'DD-MM-YYYY'))) AS cohort_month
    FROM ecommerce_data
    GROUP BY customer_id
),
customer_orders AS (
    SELECT
        e.customer_id,
        fp.cohort_month,
        DATE_TRUNC('month', TO_DATE(e.order_date, 'DD-MM-YYYY')) AS order_month,
        SUM(e.sales_per_order) AS sales
    FROM ecommerce_data e
    JOIN first_purchase fp ON e.customer_id = fp.customer_id
    GROUP BY e.customer_id, fp.cohort_month, DATE_TRUNC('month', TO_DATE(e.order_date, 'DD-MM-YYYY'))
),
cohort_summary AS (
    SELECT
        cohort_month,
        order_month,
        COUNT(DISTINCT customer_id) AS active_customers,
        ROUND(SUM(sales)::NUMERIC, 2) AS cohort_sales
    FROM customer_orders
    GROUP BY cohort_month, order_month
)
SELECT
    cohort_month,
    order_month,
    active_customers,
    cohort_sales,
    ROUND(
        (active_customers * 100.0 / 
         FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY order_month))::NUMERIC, 1
    ) AS retention_pct
FROM cohort_summary
ORDER BY cohort_month, order_month;


-- Customer Lifetime Value (CLV) Approximation
WITH customer_metrics AS (
    SELECT
        customer_id,
        customer_first_name || ' ' || customer_last_name AS customer_name,
        customer_segment,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
        ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
        MIN(TO_DATE(order_date, 'DD-MM-YYYY')) AS first_order,
        MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order,
        (MAX(TO_DATE(order_date, 'DD-MM-YYYY')) - MIN(TO_DATE(order_date, 'DD-MM-YYYY'))) AS lifespan_days,
        ROUND((SUM(sales_per_order) / COUNT(DISTINCT order_id))::NUMERIC, 2) AS avg_order_value
    FROM ecommerce_data
    GROUP BY customer_id, customer_first_name, customer_last_name, customer_segment
)
SELECT
    customer_id,
    customer_name,
    customer_segment,
    total_orders,
    total_sales,
    total_profit,
    avg_order_value,
    lifespan_days,
    CASE 
        WHEN lifespan_days > 0 
            THEN ROUND((total_sales / (lifespan_days / 30.0)) * 12, 2)  -- annualized CLV
        ELSE total_sales
    END AS estimated_annual_clv,
    ROUND((total_profit / NULLIF(total_sales, 0) * 100)::NUMERIC, 2) AS profit_margin_pct
FROM customer_metrics
ORDER BY estimated_annual_clv DESC
LIMIT 50;


-- Product Profitability Matrix (Stars / Cash Cows / Dogs / Question Marks)
WITH product_stats AS (
    SELECT
        product_name,
        category_name,
        ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_sales,
        ROUND(SUM(profit_per_order)::NUMERIC, 2) AS total_profit,
        SUM(order_quantity) AS total_qty,
        ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct,
        COUNT(DISTINCT order_id) AS order_count
    FROM ecommerce_data
    GROUP BY product_name, category_name
),
ranked AS (
    SELECT *,
        NTILE(2) OVER (ORDER BY total_sales DESC) AS sales_half,      -- 1 = high sales
        NTILE(2) OVER (ORDER BY margin_pct DESC) AS margin_half       -- 1 = high margin
    FROM product_stats
)
SELECT
    product_name,
    category_name,
    total_sales,
    total_profit,
    margin_pct,
    total_qty,
    CASE
        WHEN sales_half = 1 AND margin_half = 1 THEN 'Star (High Sales + High Margin)'
        WHEN sales_half = 1 AND margin_half = 2 THEN 'Cash Cow (High Sales + Low Margin)'
        WHEN sales_half = 2 AND margin_half = 1 THEN 'Question Mark (Low Sales + High Margin)'
        ELSE 'Dog (Low Sales + Low Margin)'
    END AS product_matrix
FROM ranked
ORDER BY 
    CASE 
        WHEN sales_half = 1 AND margin_half = 1 THEN 1
        WHEN sales_half = 1 AND margin_half = 2 THEN 2
        WHEN sales_half = 2 AND margin_half = 1 THEN 3
        ELSE 4
    END,
    total_profit DESC;



-- Late Delivery Impact on Customer Repeat Rate
WITH customer_delivery AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN delivery_status = 'Late delivery' THEN 1 ELSE 0 END) AS late_orders,
        SUM(CASE WHEN delivery_status = 'Shipping on time' THEN 1 ELSE 0 END) AS ontime_orders,
        MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order
    FROM ecommerce_data
    GROUP BY customer_id
)
SELECT
    CASE 
        WHEN late_orders = 0 THEN 'Never Late'
        WHEN late_orders * 1.0 / total_orders < 0.3 THEN 'Occasionally Late'
        ELSE 'Frequently Late'
    END AS late_experience,
    COUNT(*) AS customers,
    ROUND(AVG(total_orders)::NUMERIC, 1) AS avg_orders_per_customer,
    ROUND(AVG(CURRENT_DATE - last_order)::NUMERIC, 0) AS avg_days_since_last_order,
    SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND((SUM(CASE WHEN total_orders >= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*))::NUMERIC, 1) AS repeat_rate_pct
FROM customer_delivery
GROUP BY 1
ORDER BY repeat_rate_pct DESC;



-- Price Sensitivity / Discount Elasticity by Segment
SELECT
    customer_segment,
    CASE 
        WHEN order_item_discount = 0 THEN '0%'
        WHEN order_item_discount <= 25 THEN '1-25%'
        WHEN order_item_discount <= 50 THEN '26-50%'
        WHEN order_item_discount <= 100 THEN '51-100%'
        ELSE '100%+'
    END AS discount_range,
    COUNT(*) AS items_sold,
    ROUND(AVG(sales_per_order)::numeric, 2) AS avg_selling_price,
    ROUND(AVG(profit_per_order)::numeric, 2) AS avg_profit,
    ROUND(SUM(profit_per_order)::numeric, 2) AS total_profit,
    ROUND(SUM(order_quantity)::numeric, 0) AS total_qty
FROM ecommerce_data
GROUP BY customer_segment, 2
ORDER BY customer_segment, discount_range;



-- Geographic Opportunity Score (Under-penetrated High-Potential States)
WITH state_performance AS (
    SELECT
        customer_state,
        COUNT(DISTINCT customer_id) AS customers,
        COUNT(DISTINCT order_id) AS orders,
        ROUND(SUM(sales_per_order)::NUMERIC, 2) AS sales,
        ROUND(SUM(profit_per_order)::NUMERIC, 2) AS profit,
        ROUND((SUM(profit_per_order) / NULLIF(SUM(sales_per_order), 0) * 100)::NUMERIC, 2) AS margin_pct
    FROM ecommerce_data
    GROUP BY customer_state
),
ranked AS (
    SELECT *,
        RANK() OVER (ORDER BY sales DESC) AS sales_rank,
        RANK() OVER (ORDER BY margin_pct DESC) AS margin_rank,
        RANK() OVER (ORDER BY customers ASC) AS penetration_rank  -- lower customers = less penetrated
    FROM state_performance
)
SELECT
    customer_state,
    customers,
    orders,
    sales,
    profit,
    margin_pct,
    sales_rank,
    margin_rank,
    penetration_rank,
    (penetration_rank + margin_rank) AS opportunity_score  -- higher = better opportunity
FROM ranked
ORDER BY opportunity_score DESC
LIMIT 15;



-- Basket Analysis – Average Items & Value per Order
SELECT
    DATE_TRUNC('month', order_date) AS month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(AVG(items_per_order)::NUMERIC, 2) AS avg_items_per_order,
    ROUND(AVG(order_value)::NUMERIC, 2) AS avg_order_value,
    ROUND(AVG(order_profit)::NUMERIC, 2) AS avg_order_profit
FROM (
    SELECT
        order_id,
        TO_DATE(order_date, 'DD-MM-YYYY') AS order_date,  -- cast once here
        COUNT(*) AS items_per_order,
        SUM(sales_per_order) AS order_value,
        SUM(profit_per_order) AS order_profit
    FROM ecommerce_data
    GROUP BY order_id, order_date
) t
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;




-- Shipping Cost Efficiency vs Profit Leakage
SELECT
    shipping_type,
    delivery_status,
    COUNT(*) AS shipments,
    ROUND(AVG(days_for_shipment_real)::numeric, 1) AS avg_actual_days,
    ROUND(AVG(days_for_shipment_scheduled)::numeric, 1) AS avg_promised_days,
    ROUND(AVG(days_for_shipment_real - days_for_shipment_scheduled)::numeric, 1) AS avg_delay,
    ROUND(SUM(profit_per_order)::numeric, 2) AS total_profit,
    ROUND(AVG(profit_per_order)::numeric, 2) AS avg_profit,
    ROUND(SUM(CASE WHEN delivery_status = 'Late delivery' THEN profit_per_order ELSE 0 END)::numeric, 2) AS profit_from_late_orders
FROM ecommerce_data
GROUP BY shipping_type, delivery_status
ORDER BY shipping_type, total_profit DESC;



-- Next Best Action – Customers Ready for Upsell / Cross-sell
WITH customer_summary AS (
    SELECT
        customer_id,
        customer_first_name || ' ' || customer_last_name AS customer_name,
        customer_segment,
        customer_city,
        COUNT(DISTINCT order_id) AS orders,
        ROUND(SUM(sales_per_order)::NUMERIC, 2) AS total_spent,
        ROUND(AVG(sales_per_order)::NUMERIC, 2) AS avg_order_value,
        MAX(TO_DATE(order_date, 'DD-MM-YYYY')) AS last_order_date,
        (CURRENT_DATE - MAX(TO_DATE(order_date, 'DD-MM-YYYY'))) AS days_since_last_order,
        STRING_AGG(DISTINCT category_name, ', ') AS categories_bought
    FROM ecommerce_data
    GROUP BY customer_id, customer_first_name, customer_last_name, customer_segment, customer_city
)
SELECT *
FROM customer_summary
WHERE orders >= 2
  AND days_since_last_order BETWEEN 30 AND 120          -- still warm
  AND avg_order_value > (SELECT AVG(sales_per_order) FROM ecommerce_data)
ORDER BY total_spent DESC
LIMIT 40;