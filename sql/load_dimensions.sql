
-- ==========================================
-- LOAD DIMENSION TABLES
-- ==========================================

-- 1. CUSTOMER DIMENSION

INSERT INTO analytics.dim_customers (
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    signup_date,
    is_active
)
SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    signup_date,
    is_active
FROM staging.customers
ON CONFLICT (customer_id)
DO UPDATE SET
    first_name = EXCLUDED.first_name,
    last_name = EXCLUDED.last_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    signup_date = EXCLUDED.signup_date,
    is_active = EXCLUDED.is_active;


-- 2. CATEGORY DIMENSION

INSERT INTO analytics.dim_categories (
    category_id,
    category_name,
    description
)
SELECT
    category_id,
    category_name,
    description
FROM staging.categories
ON CONFLICT (category_id)
DO UPDATE SET
    category_name = EXCLUDED.category_name,
    description = EXCLUDED.description;


-- 3. PRODUCT DIMENSION

INSERT INTO analytics.dim_products (
    product_id,
    category_key,
    sku,
    product_name,
    unit_price,
    cost_price,
    is_active
)
SELECT
    p.product_id,
    c.category_key,
    p.sku,
    p.product_name,
    p.unit_price,
    p.cost_price,
    p.is_active
FROM staging.products p
JOIN analytics.dim_categories c
    ON p.category_id = c.category_id
ON CONFLICT (product_id)
DO UPDATE SET
    category_key = EXCLUDED.category_key,
    sku = EXCLUDED.sku,
    product_name = EXCLUDED.product_name,
    unit_price = EXCLUDED.unit_price,
    cost_price = EXCLUDED.cost_price,
    is_active = EXCLUDED.is_active;


-- 4. ADDRESS DIMENSION

INSERT INTO analytics.dim_addresses (
    address_id,
    customer_id,
    address_type,
    address_line,
    city,
    state,
    country,
    postal_code,
    is_default
)
SELECT
    address_id,
    customer_id,
    address_type,
    address_line,
    city,
    state,
    country,
    postal_code,
    is_default
FROM staging.addresses
ON CONFLICT (address_id)
DO UPDATE SET
    customer_id = EXCLUDED.customer_id,
    address_type = EXCLUDED.address_type,
    address_line = EXCLUDED.address_line,
    city = EXCLUDED.city,
    state = EXCLUDED.state,
    country = EXCLUDED.country,
    postal_code = EXCLUDED.postal_code,
    is_default = EXCLUDED.is_default;


-- 5. DATE DIMENSION

INSERT INTO analytics.dim_dates (
    date_key,
    full_date,
    day_number,
    month_number,
    month_name,
    quarter_number,
    year_number,
    day_name,
    is_weekend
)
SELECT DISTINCT
    TO_CHAR(d::date, 'YYYYMMDD')::INTEGER,
    d::date,
    EXTRACT(DAY FROM d)::INTEGER,
    EXTRACT(MONTH FROM d)::INTEGER,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(QUARTER FROM d)::INTEGER,
    EXTRACT(YEAR FROM d)::INTEGER,
    TO_CHAR(d, 'FMDay'),
    EXTRACT(ISODOW FROM d) IN (6, 7)
FROM (
    SELECT order_date::date AS d
    FROM staging.orders

    UNION

    SELECT paid_at::date
    FROM staging.payments
    WHERE paid_at IS NOT NULL
) dates
ON CONFLICT (date_key)
DO NOTHING;
