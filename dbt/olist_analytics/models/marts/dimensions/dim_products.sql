{{ config(materialized='table') }}

SELECT
    p.product_id,
    coalesce(p.product_category_name,'Não Categorizado') AS product_category_name,
    t.product_category_name_english,
    p.product_name_lenght AS product_name_length,
    p.product_description_lenght AS product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm

FROM {{ source('olist_staging', 'products') }} AS p

LEFT JOIN {{ source('olist_staging', 'product_category_translation') }} AS t
    ON p.product_category_name = t.product_category_name