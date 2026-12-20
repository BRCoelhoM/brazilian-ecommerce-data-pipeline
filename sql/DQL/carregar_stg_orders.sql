SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    CAST(order_purchase_timestamp AS DATE) AS order_purchase_date
FROM raw.orders
WHERE id_carga = (
    SELECT TOP (1)
        id_carga
    FROM audit.log_carga_raw
    WHERE status = 'Success'
    ORDER BY
        data_fim DESC,
        data_inicio DESC
)