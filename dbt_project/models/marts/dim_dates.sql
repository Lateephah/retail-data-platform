
WITH all_dates AS (
    SELECT order_date::date AS full_date
    FROM {{ ref('stg_orders') }}
    WHERE order_date IS NOT NULL

    UNION

    SELECT paid_at::date AS full_date
    FROM {{ ref('stg_payments') }}
    WHERE paid_at IS NOT NULL
)

SELECT
    TO_CHAR(full_date, 'YYYYMMDD')::INTEGER AS date_key,
    full_date,
    EXTRACT(DAY FROM full_date)::INTEGER AS day,
    EXTRACT(MONTH FROM full_date)::INTEGER AS month,
    EXTRACT(QUARTER FROM full_date)::INTEGER AS quarter,
    EXTRACT(YEAR FROM full_date)::INTEGER AS year,
    TO_CHAR(full_date, 'FMDay') AS day_name,
    EXTRACT(ISODOW FROM full_date) IN (6, 7) AS is_weekend
FROM all_dates
