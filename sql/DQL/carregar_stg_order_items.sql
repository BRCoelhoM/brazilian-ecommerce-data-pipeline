SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM raw.order_items
WHERE id_carga = (
    SELECT TOP (1)
        id_carga
    FROM audit.log_carga_raw
    WHERE status = 'Success'
    ORDER BY
        data_fim DESC,
        data_inicio DESC
)