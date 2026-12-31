SELECT
    order_id,
    {{ normalize_status('status_code') }} AS status_code,
    amount
FROM
    {{ ref('stg_orders') }}
