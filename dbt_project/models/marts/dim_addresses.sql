
SELECT
    ROW_NUMBER() OVER (ORDER BY address_id) AS address_key,
    address_id,
    customer_id,
    address_type,
    address_line,
    city,
    state,
    country,
    postal_code,
    is_default
FROM {{ ref('stg_addresses') }}
