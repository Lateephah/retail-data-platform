-- ==================================
-- CREATE WAREHOUSE SCHEMAS
-- ==================================

CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- Verify the schemas
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('staging', 'analytics');


-- ==========================================
-- ONLINE RETAIL DATA WAREHOUSE
-- DIMENSIONAL MODEL
-- ==========================================

CREATE SCHEMA IF NOT EXISTS analytics;

-- 1. CUSTOMER DIMENSION
CREATE TABLE IF NOT EXISTS analytics.dim_customers (
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id BIGINT UNIQUE NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    signup_date DATE,
    is_active BOOLEAN
);

-- 2. CATEGORY DIMENSION
CREATE TABLE IF NOT EXISTS analytics.dim_categories (
    category_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER UNIQUE NOT NULL,
    category_name TEXT NOT NULL,
    description TEXT
);

-- 3. PRODUCT DIMENSION
CREATE TABLE IF NOT EXISTS analytics.dim_products (
    product_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id BIGINT UNIQUE NOT NULL,
    category_key BIGINT REFERENCES analytics.dim_categories(category_key),
    sku TEXT NOT NULL,
    product_name TEXT NOT NULL,
    unit_price NUMERIC(12,2),
    cost_price NUMERIC(12,2),
    is_active BOOLEAN
);

-- 4. ADDRESS DIMENSION
CREATE TABLE IF NOT EXISTS analytics.dim_addresses (
    address_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    address_id BIGINT UNIQUE NOT NULL,
    customer_id BIGINT,
    address_type TEXT,
    address_line TEXT,
    city TEXT,
    state TEXT,
    country TEXT,
    postal_code TEXT,
    is_default BOOLEAN
);

-- 5. DATE DIMENSION
CREATE TABLE IF NOT EXISTS analytics.dim_dates (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    day_number INTEGER,
    month_number INTEGER,
    month_name TEXT,
    quarter_number INTEGER,
    year_number INTEGER,
    day_name TEXT,
    is_weekend BOOLEAN
);

-- ==========================================
-- FACT TABLES
-- ==========================================

-- 6. ORDERS FACT
-- Grain: one row per order

CREATE TABLE IF NOT EXISTS analytics.fact_orders (
    order_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT UNIQUE NOT NULL,
    customer_key BIGINT REFERENCES analytics.dim_customers(customer_key),
    address_key BIGINT REFERENCES analytics.dim_addresses(address_key),
    order_date_key INTEGER REFERENCES analytics.dim_dates(date_key),
    order_status TEXT,
    total_amount NUMERIC(12,2),
    source_updated_at TIMESTAMP
);

-- 7. ORDER ITEMS FACT
-- Grain: one row per order item

CREATE TABLE IF NOT EXISTS analytics.fact_order_items (
    order_item_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_item_id BIGINT UNIQUE NOT NULL,
    order_id BIGINT NOT NULL,
    customer_key BIGINT REFERENCES analytics.dim_customers(customer_key),
    product_key BIGINT REFERENCES analytics.dim_products(product_key),
    order_date_key INTEGER REFERENCES analytics.dim_dates(date_key),
    quantity INTEGER,
    unit_price NUMERIC(12,2),
    discount_pct NUMERIC(5,2),
    gross_amount NUMERIC(14,2),
    discount_amount NUMERIC(14,2),
    net_amount NUMERIC(14,2),
    source_updated_at TIMESTAMP
);

-- 8. PAYMENTS FACT
-- Grain: one row per payment

CREATE TABLE IF NOT EXISTS analytics.fact_payments (
    payment_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id BIGINT UNIQUE NOT NULL,
    order_id BIGINT NOT NULL,
    customer_key BIGINT REFERENCES analytics.dim_customers(customer_key),
    payment_date_key INTEGER REFERENCES analytics.dim_dates(date_key),
    payment_method TEXT,
    payment_status TEXT,
    amount NUMERIC(12,2),
    transaction_ref TEXT,
    source_updated_at TIMESTAMP
);

-- Helpful indexes
CREATE INDEX IF NOT EXISTS idx_fact_orders_customer
ON analytics.fact_orders(customer_key);

CREATE INDEX IF NOT EXISTS idx_fact_orders_date
ON analytics.fact_orders(order_date_key);

CREATE INDEX IF NOT EXISTS idx_fact_items_product
ON analytics.fact_order_items(product_key);

CREATE INDEX IF NOT EXISTS idx_fact_payments_customer
ON analytics.fact_payments(customer_key);
