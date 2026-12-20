
{{ config(materialized='table') }}

SELECT
    review_id,
    order_id,
    score,
    title,
    message,
    creation_date,
    answer_timestamp
FROM {{ source('olist_staging', 'order_reviews') }}
