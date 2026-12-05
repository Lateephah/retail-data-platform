
-- ==========================================
-- LOAD FACT TABLES
-- ==========================================

-- 1. FACT ORDERS
-- Grain: one row per order

INSERT INTO analytics.fact_orders (
    order_id,
    customer_key,
    address_key,
    order_date_key,
    order_status,
    total_amount,
    source_updated_at
)
SELECT
    o.order_id,
    c.customer_key,
    a.address_key,
    d.date_key,
    o.status,
    o.total_amount,
    o.updated_at
FROM staging.orders o
JOIN analytics.dim_customers c
    ON o.customer_id = c.customer_id
LEFT JOIN analytics.dim_addresses a
    ON o.shipping_address_id = a.address_id
JOIN analytics.dim_dates d
    ON o.order_date::date = d.full_date

ON CONFLICT (order_id)
DO UPDATE SET
    customer_key = EXCLUDED.customer_key,
    address_key = EXCLUDED.address_key,
    order_date_key = EXCLUDED.order_date_key,
    order_status = EXCLUDED.order_status,
    total_amount = EXCLUDED.total_amount,
    source_updated_at = EXCLUDED.source_updated_at;


-- 2. FACT ORDER ITEMS
-- Grain: one row per order item

INSERT INTO analytics.fact_order_items (
    order_item_id,
    order_id,
    customer_key,
    product_key,
    order_date_key,
    quantity,
    unit_price,
    discount_pct,
    gross_amount,
    discount_amount,
    net_amount,
    source_updated_at
)
SELECT
    oi.order_item_id,
    oi.order_id,
    c.customer_key,
    p.product_key,
    d.date_key,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,

    oi.quantity * oi.unit_price,

    (oi.quantity * oi.unit_price)
        * oi.discount_pct / 100.0,

    (oi.quantity * oi.unit_price)
        * (1 - oi.discount_pct / 100.0),

    oi.updated_at

FROM staging.order_items oi
JOIN staging.orders o
    ON oi.order_id = o.order_id
JOIN analytics.dim_customers c
    ON o.customer_id = c.customer_id
JOIN analytics.dim_products p
    ON oi.product_id = p.product_id
JOIN analytics.dim_dates d
    ON o.order_date::date = d.full_date

ON CONFLICT (order_item_id)
DO UPDATE SET
    order_id = EXCLUDED.order_id,
    customer_key = EXCLUDED.customer_key,
    product_key = EXCLUDED.product_key,
    order_date_key = EXCLUDED.order_date_key,
    quantity = EXCLUDED.quantity,
    unit_price = EXCLUDED.unit_price,
    discount_pct = EXCLUDED.discount_pct,
    gross_amount = EXCLUDED.gross_amount,
    discount_amount = EXCLUDED.discount_amount,
    net_amount = EXCLUDED.net_amount,
    source_updated_at = EXCLUDED.source_updated_at;


-- 3. FACT PAYMENTS
-- Grain: one row per payment

INSERT INTO analytics.fact_payments (
    payment_id,
    order_id,
    customer_key,
    payment_date_key,
    payment_method,
    payment_status,
    amount,
    transaction_ref,
    source_updated_at
)
SELECT
    p.payment_id,
    p.order_id,
    c.customer_key,
    d.date_key,
    p.payment_method,
    p.payment_status,
    p.amount,
    p.transaction_ref,
    p.updated_at

FROM staging.payments p
JOIN staging.orders o
    ON p.order_id = o.order_id
JOIN analytics.dim_customers c
    ON o.customer_id = c.customer_id
LEFT JOIN analytics.dim_dates d
    ON p.paid_at::date = d.full_date

ON CONFLICT (payment_id)
DO UPDATE SET
    order_id = EXCLUDED.order_id,
    customer_key = EXCLUDED.customer_key,
    payment_date_key = EXCLUDED.payment_date_key,
    payment_method = EXCLUDED.payment_method,
    payment_status = EXCLUDED.payment_status,
    amount = EXCLUDED.amount,
    transaction_ref = EXCLUDED.transaction_ref,
    source_updated_at = EXCLUDED.source_updated_at;
