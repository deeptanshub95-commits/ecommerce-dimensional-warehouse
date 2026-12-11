-- models/staging/stg_payments.sql
SELECT
    payment_id,
    order_id,
    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(status)) AS payment_status,
    amount_cents
FROM {{ source('raw_ecommerce', 'raw_payments') }}