select
    orders.order_at::date as order_date,
    statuses.status_label,
    count(*) as order_count
from {{ ref('stg_orders') }} as orders
inner join {{ ref('status_codes') }} as statuses
    on orders.status_code = statuses.status_code
group by orders.order_at::date, statuses.status_label
