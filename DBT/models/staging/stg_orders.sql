select
    order_id,
    customer_id,
    order_version,
    order_at,
    {{ normalize_status('status_code') }} as status_code,
    max(orders.loaded_at) over (partition by order_id) as loaded_at
from {{ source('raw', 'orders') }} as orders
qualify row_number() over (
    partition by order_id
    order by order_version desc, orders.loaded_at desc, ingestion_id desc
) = 1
