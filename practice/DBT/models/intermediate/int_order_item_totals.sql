select
    order_id,
    sum(quantity) as total_quantity,
    sum(unit_price * quantity) as total_item_amount
from {{ ref('stg_order_items') }}
group by order_id
order by order_id
