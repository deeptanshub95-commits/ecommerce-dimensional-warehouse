-- models/staging/stg_products.sql
SELECT
    product_id,
    TRIM(product_name) AS product_name,
    category,
    price_cents
FROM {{ source('raw_ecommerce', 'raw_products') }}