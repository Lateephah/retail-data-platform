
SELECT
    oi.order_item_id,
    oi.order_id,
    c.customer_key,
    p.product_key,
    d.date_key AS order_date_key,

    oi.quantity,
    oi.unit_price,
    oi.discount_pct,

    (oi.quantity * oi.unit_price) AS gross_amount,

    (oi.quantity * oi.unit_price * oi.discount_pct / 100)
        AS discount_amount,

    (oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100))
        AS net_amount,

    oi.updated_at AS source_updated_at

FROM {{ ref('stg_order_items') }} oi

JOIN {{ ref('stg_orders') }} o
    ON oi.order_id = o.order_id

JOIN {{ ref('dim_customers') }} c
    ON o.customer_id = c.customer_id

JOIN {{ ref('dim_products') }} p
    ON oi.product_id = p.product_id

JOIN {{ ref('dim_dates') }} d
    ON o.order_date::date = d.full_date
