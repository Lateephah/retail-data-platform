-- 1. Overall business performance

SELECT
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_order_value,
    ROUND(AVG(total_amount)::numeric, 2) AS average_order_value
FROM dbt_dev.fact_orders;


-- 2. Monthly sales performance

SELECT
    d.year,
    d.month,
    TO_CHAR(d.full_date, 'Month') AS month_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.quantity) AS units_sold,
    SUM(f.gross_amount) AS gross_sales,
    SUM(f.discount_amount) AS total_discounts,
    SUM(f.net_amount) AS net_sales
FROM dbt_dev.fact_order_items f
JOIN dbt_dev.dim_dates d
    ON f.order_date_key = d.date_key
GROUP BY
    d.year,
    d.month,
    TO_CHAR(d.full_date, 'Month')
ORDER BY
    d.year,
    d.month;



-- 3. Top 10 best-selling products

SELECT
    p.product_name,
    SUM(f.quantity) AS units_sold,
    SUM(f.net_amount) AS net_sales
FROM dbt_dev.fact_order_items f
JOIN dbt_dev.dim_products p
    ON f.product_key = p.product_key
GROUP BY
    p.product_name
ORDER BY
    net_sales DESC
LIMIT 10;


-- 4. Sales by product category

SELECT
    c.category_name,
    SUM(f.quantity) AS units_sold,
    SUM(f.gross_amount) AS gross_sales,
    SUM(f.discount_amount) AS total_discounts,
    SUM(f.net_amount) AS net_sales
FROM dbt_dev.fact_order_items f
JOIN dbt_dev.dim_products p
    ON f.product_key = p.product_key
JOIN dbt_dev.dim_categories c
    ON p.category_key = c.category_key
GROUP BY
    c.category_name
ORDER BY
    net_sales DESC;



-- 5. Top 10 customers by spending

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT f.order_id) AS total_orders,
    SUM(f.net_amount) AS total_spent
FROM dbt_dev.fact_order_items f
JOIN dbt_dev.dim_customers c
    ON f.customer_key = c.customer_key
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY
    total_spent DESC
LIMIT 10;



-- 6. Order status analysis

SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_order_value
FROM dbt_dev.fact_orders
GROUP BY
    order_status
ORDER BY
    total_orders DESC;



-- 7. Payment method and status analysis

SELECT
    payment_method,
    payment_status,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_payment_amount
FROM dbt_dev.fact_payments
GROUP BY
    payment_method,
    payment_status
ORDER BY
    payment_method,
    total_transactions DESC;