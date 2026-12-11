-- models/staging/stg_orders.sql
SELECT
    order_id,
    customer_id,
    product_id,
    quantity,
    LOWER(TRIM(order_status)) AS order_status,
    order_date,
    updated_at
FROM {{ source('raw_ecommerce', 'raw_orders') }}
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY updated_at DESC
) = 1