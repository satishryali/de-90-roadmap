{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='order_id',
    on_schema_change='fail'
) }}

with order_state as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_at,
        orders.order_version,
        orders.status_code,
        coalesce(items.merchandise_total, 0)::number(18, 2) as merchandise_total,
        greatest_ignore_nulls(orders.loaded_at, items.last_item_loaded_at) as loaded_at
    from {{ ref('stg_orders') }} as orders
    left join {{ ref('int_order_item_totals') }} as items
        on orders.order_id = items.order_id
)

select * from order_state
{% if is_incremental() %}
where loaded_at >= {{ ingestion_watermark(this) }}
{% endif %}
