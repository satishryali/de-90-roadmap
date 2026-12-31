select
    item_id,
    order_id,
    quantity,
    unit_price,
    loaded_at
from {{ source('raw', 'order_items') }}
