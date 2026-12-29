{{ config(tags = ['finance','management']) }}
select status_label, count(order_id) as total_orders
from {{ ref('order_status') }}
group by status_label
order by status_label
