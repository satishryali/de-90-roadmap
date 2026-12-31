{{ config(tags = ['finance']) }}
select
    stg_orders.order_id,
    stg_orders.customer_id,
    stg_orders.status_code,
    stg_orders.amount,
    stg_orders.order_date,
    stg_orders.loaded_at,
    status_codes.status_label
from {{ ref('stg_orders') }} as stg_orders
inner join
    {{ ref('status_codes') }} as status_codes
    on stg_orders.status_code = status_codes.status_code
