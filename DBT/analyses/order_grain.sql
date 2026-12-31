-- The header amount repeats once per item. Compare it with the one-row-per-order fact.
select
    orders.order_id,
    count(items.item_id) as item_count,
    sum(orders.merchandise_total) as inflated_total,
    max(orders.merchandise_total) as one_order_total
from {{ ref('fct_orders') }} as orders
inner join {{ ref('stg_order_items') }} as items on orders.order_id = items.order_id
group by orders.order_id
having count(items.item_id) > 1
