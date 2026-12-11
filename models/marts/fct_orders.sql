-- models/marts/fct_orders.sql
{% set payment_methods = ['credit_card', 'upi', 'wallet', 'bank_transfer'] %}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT * FROM {{ ref('dim_products') }}
),

order_payments AS (
    SELECT
        order_id,
        {% for method in payment_methods %}
        SUM(
            CASE
                WHEN payment_method = '{{ method }}' AND payment_status = 'success'
                THEN {{ cents_to_dollars('amount_cents') }}
                ELSE 0
            END
        ) AS {{ method }}_amount_usd{% if not loop.last %},{% endif %}
        {% endfor %},
        SUM(
            CASE WHEN payment_status = 'success' THEN {{ cents_to_dollars('amount_cents') }} ELSE 0 END
        ) AS total_paid_usd
    FROM {{ ref('stg_payments') }}
    GROUP BY 1
)

SELECT
    MD5(CAST(o.order_id AS VARCHAR)) AS order_sk,
    o.order_id,
    MD5(CAST(o.customer_id AS VARCHAR)) AS customer_sk,
    o.customer_id,
    p.product_sk,
    o.product_id,
    o.order_date,
    o.order_status,
    o.quantity,
    (o.quantity * p.unit_price_usd) AS gross_order_amount_usd,
    COALESCE(pay.total_paid_usd, 0) AS total_paid_usd,
    {% for method in payment_methods %}
    COALESCE(pay.{{ method }}_amount_usd, 0) AS {{ method }}_amount_usd{% if not loop.last %},{% endif %}
    {% endfor %}
FROM orders o
LEFT JOIN products p ON o.product_id = p.product_id
LEFT JOIN order_payments pay ON o.order_id = pay.order_id