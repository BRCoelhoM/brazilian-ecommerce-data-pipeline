SELECT
    review_id,
    order_id,
    review_score,
    review_creation_date,
    review_answer_timestamp,
    review_comment_title,
    review_comment_message
FROM raw.order_reviews
WHERE id_carga = (
    SELECT TOP (1)
        id_carga
    FROM audit.log_carga_raw
    WHERE status = 'Success'
    ORDER BY
        data_fim DESC,
        data_inicio DESC
)