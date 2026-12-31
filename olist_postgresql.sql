CREATE SCHEMA IF NOT EXISTS olist;

DROP TABLE IF EXISTS olist.customers;
--1st Table
CREATE TABLE olist.customers (
    customer_id              VARCHAR(50) PRIMARY KEY,
    customer_unique_id       VARCHAR(50) NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city            VARCHAR(100),
    customer_state           CHAR(2)
);
 SELECT * FROM olist.customers;

 -- Total rows & distinct counts
SELECT
    COUNT(*)                        AS total_rows,
    COUNT(DISTINCT customer_id)     AS distinct_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS distinct_unique_customers
FROM olist.customers;

-- Missing / blank values check
SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL OR TRIM(customer_id) = '')               AS null_customer_id,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL OR TRIM(customer_unique_id) = '') AS null_unique_id,
    COUNT(*) FILTER (WHERE customer_zip_code_prefix IS NULL)                             AS null_zip,
    COUNT(*) FILTER (WHERE customer_city IS NULL OR TRIM(customer_city) = '')             AS null_city,
    COUNT(*) FILTER (WHERE customer_state IS NULL OR TRIM(customer_state) = '')           AS null_state
FROM olist.customers;



WITH customer_order_counts AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS order_records
    FROM olist.customers
    GROUP BY customer_unique_id
)
SELECT
    CASE WHEN order_records = 1 THEN 'One-Time' ELSE 'Repeat' END AS customer_type,
    COUNT(*) AS unique_customers,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS pct_share
FROM customer_order_counts
GROUP BY 1
ORDER BY unique_customers DESC;


-- Top 10 states by unique customers
SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(*)                           AS customer_rows
FROM olist.customers
GROUP BY customer_state
ORDER BY unique_customers DESC
LIMIT 10;

-- Index for faster joins later
CREATE INDEX IF NOT EXISTS idx_customers_unique_id
    ON olist.customers (customer_unique_id);


--2nd Table
CREATE TABLE olist.orders (
    order_id                      VARCHAR(50) PRIMARY KEY,
    customer_id                   VARCHAR(50) REFERENCES olist.customers(customer_id),
    order_status                  VARCHAR(20),
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

 SELECT * FROM olist.orders;
--3rd Table
CREATE TABLE olist.order_items (
    order_id            VARCHAR(50) REFERENCES olist.orders(order_id),
    order_item_id       INT,
    product_id          VARCHAR(50),
    seller_id           VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10, 2),
    freight_value       NUMERIC(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);

 SELECT * FROM olist.order_items;


 -- Total Orders, Revenue aur Average Order Value (AOV) by State
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM olist.orders o
JOIN olist.customers c ON o.customer_id = c.customer_id
JOIN olist.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_sales DESC
LIMIT 10;

--Delivery Time & Delay Analysis (SQL)

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_estimated_delivery_date)) / 86400.0)::numeric, 2) AS avg_delay_vs_estimate_days,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE o.order_delivered_customer_date > o.order_estimated_delivery_date)
        / NULLIF(COUNT(*), 0),
        2
    ) AS late_order_pct
FROM olist.orders o
JOIN olist.customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY delivered_orders DESC
LIMIT 10;



--Power BI Ke Liye Clean Analytical VIEW

CREATE OR REPLACE VIEW olist.vw_sales_orders AS
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    ROUND(
        EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0
    )::int AS actual_delivery_days,
    CASE
        WHEN o.order_delivered_customer_date IS NULL OR o.order_estimated_delivery_date IS NULL THEN NULL
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
        ELSE 'On-Time'
    END AS delivery_status,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN olist.order_items oi
    ON o.order_id = oi.order_id;


SELECT 
    delivery_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM olist.vw_sales_orders
GROUP BY delivery_status
ORDER BY total_orders DESC;
	