-- models/marts/dim_customers.sql
WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

customer_orders AS (
    SELECT
        customer_id,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS most_recent_order_date,
        COUNT(order_id) AS total_orders,
        SUM(CASE WHEN order_status = 'completed' THEN total_paid_usd ELSE 0 END) AS lifetime_value_usd
    FROM {{ ref('fct_orders') }}
    GROUP BY 1
)

SELECT
    MD5(CAST(c.customer_id AS VARCHAR)) AS customer_sk,
    c.customer_id,
    c.full_name,
    c.email,
    c.country,
    c.created_at AS signup_timestamp,
    co.first_order_date,
    co.most_recent_order_date,
    COALESCE(co.total_orders, 0) AS total_orders,
    COALESCE(co.lifetime_value_usd, 0) AS lifetime_value_usd,
    CASE
        WHEN COALESCE(co.lifetime_value_usd, 0) >= 250 THEN 'Gold'
        WHEN COALESCE(co.lifetime_value_usd, 0) >= 100 THEN 'Silver'
        ELSE 'Standard'
    END AS customer_tier
FROM customers c
LEFT JOIN customer_orders co ON c.customer_id = co.customer_id