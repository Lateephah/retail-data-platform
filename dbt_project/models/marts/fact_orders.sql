
SELECT
    o.order_id,
    c.customer_key,
    a.address_key,
    d.date_key AS order_date_key,
    o.status AS order_status,
    o.total_amount,
    o.updated_at AS source_updated_at

FROM {{ ref('stg_orders') }} o

JOIN {{ ref('dim_customers') }} c
    ON o.customer_id = c.customer_id

LEFT JOIN {{ ref('dim_addresses') }} a
    ON o.shipping_address_id = a.address_id

JOIN {{ ref('dim_dates') }} d
    ON o.order_date::date = d.full_date
