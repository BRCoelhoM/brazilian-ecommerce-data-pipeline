SELECT 
customer_id,
customer_unique_id,
customer_zip_code_prefix,
customer_city,
customer_state      
FROM raw.customers
WHERE id_carga = (
    SELECT TOP (1)
        id_carga
    FROM audit.log_carga_raw
    WHERE status = 'Success'
    ORDER BY
        data_fim DESC,
        data_inicio DESC
)