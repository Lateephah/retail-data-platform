SELECT
    p.payment_id,
    p.order_id,
    c.customer_key,
    d.date_key AS payment_date_key,

    p.payment_method,
    p.payment_status,
    p.amount,
    p.transaction_ref,

    p.updated_at AS source_updated_at

FROM {{ ref('stg_payments') }} p

JOIN {{ ref('stg_orders') }} o
    ON p.order_id = o.order_id

JOIN {{ ref('dim_customers') }} c
    ON o.customer_id = c.customer_id

LEFT JOIN {{ ref('dim_dates') }} d
    ON p.paid_at::date = d.full_date
