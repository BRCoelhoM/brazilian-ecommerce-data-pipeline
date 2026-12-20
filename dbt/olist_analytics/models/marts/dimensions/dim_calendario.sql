{{ config(materialized='table') }}

SELECT
data,
CAST(CONVERT(CHAR(8), data, 112) AS INT) AS date_key,
anomes,
ano,
mes,
dia,
diasemana,
diautil
FROM {{ source('olist_staging', 'calendario') }}