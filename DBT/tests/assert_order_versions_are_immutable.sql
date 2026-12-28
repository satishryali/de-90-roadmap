with payloads as (
    select distinct
        order_id, order_version, customer_id, order_at, {{ normalize_status('status_code') }} as status_code
    from {{ source('raw', 'orders') }}
)

select order_id, order_version
from payloads
group by order_id, order_version
having count(*) > 1
