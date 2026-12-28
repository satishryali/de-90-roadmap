select
    order_id,
    sum(quantity * unit_price)::number(18, 2) as merchandise_total,
    max(loaded_at) as last_item_loaded_at
from {{ ref('stg_order_items') }}
group by order_id
