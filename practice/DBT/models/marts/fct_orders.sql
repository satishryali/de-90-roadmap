select
    stg_orders.order_id,
    stg_orders.customer_id,
    stg_orders.status_code,
    stg_orders.order_date,
    stg_orders.amount,
    coalesce(int_order_item_totals.total_quantity,0) as total_quantity,
    coalesce(int_order_item_totals.total_item_amount,0) as total_item_amount,
    case when int_order_item_totals.order_id is null then true else false end as is_item_data_missing
from {{ ref('stg_orders') }}
left join
    {{ ref('int_order_item_totals') }}
    on stg_orders.order_id = int_order_item_totals.order_id
