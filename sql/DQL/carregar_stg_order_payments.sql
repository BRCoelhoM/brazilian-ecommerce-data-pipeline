SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM raw.order_payments
WHERE id_carga = (
    SELECT TOP (1)
        id_carga
    FROM audit.log_carga_raw
    WHERE status = 'Success'
    ORDER BY
        data_fim DESC,
        data_inicio DESC
)