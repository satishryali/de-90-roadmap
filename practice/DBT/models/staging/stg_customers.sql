SELECT
    customer_id,
    first_name,
    last_name,
    city
FROM
    {{ ref('customers') }}
ORDER BY
    customer_id
