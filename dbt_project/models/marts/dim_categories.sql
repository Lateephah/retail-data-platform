
SELECT
    ROW_NUMBER() OVER (ORDER BY category_id) AS category_key,
    category_id,
    category_name,
    description
FROM {{ ref('stg_categories') }}
