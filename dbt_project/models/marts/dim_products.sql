
SELECT
    ROW_NUMBER() OVER (ORDER BY p.product_id) AS product_key,
    p.product_id,
    c.category_key,
    p.sku,
    p.product_name,
    p.unit_price,
    p.cost_price,
    p.is_active
FROM {{ ref('stg_products') }} p
LEFT JOIN {{ ref('dim_categories') }} c
    ON p.category_id = c.category_id
