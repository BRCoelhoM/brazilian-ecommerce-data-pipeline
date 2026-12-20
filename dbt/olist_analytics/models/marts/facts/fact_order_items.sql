
{{ config(materialized='table') }}

WITH order_items AS (

    SELECT
        oi.order_id,
        oi.order_item_id,
        o.customer_id,
        oi.product_id,
        oi.seller_id,
        o.order_purchase_timestamp,
        oi.shipping_limit_date,
        oi.price,
        oi.freight_value,
        o.order_purchase_date

    FROM {{ source('olist_staging', 'order_items') }} AS oi

    INNER JOIN {{ source('olist_staging', 'orders') }} AS o
        ON oi.order_id = o.order_id

)

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.customer_id,
    oi.product_id,
    oi.seller_id,
    oi.order_purchase_date,
   CAST(CONVERT(CHAR(8), oi.order_purchase_date, 112) AS INT) AS date_key,
    oi.shipping_limit_date,
    oi.price,
    oi.freight_value,
    oi.price + oi.freight_value AS total_item_value

FROM order_items AS oi

LEFT JOIN {{ ref('dim_customers') }} AS c
    ON oi.customer_id = c.customer_id

LEFT JOIN {{ ref('dim_products') }} AS p
    ON oi.product_id = p.product_id

LEFT JOIN {{ ref('dim_sellers') }} AS s
    ON oi.seller_id = s.seller_id
