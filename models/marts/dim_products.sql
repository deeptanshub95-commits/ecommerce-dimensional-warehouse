-- models/marts/dim_products.sql
SELECT
    MD5(CAST(product_id AS VARCHAR)) AS product_sk,
    product_id,
    product_name,
    category,
    {{ cents_to_dollars('price_cents') }} AS unit_price_usd
FROM {{ ref('stg_products') }}