{{ config(enabled=var('enable_labs'), materialized='view') }}

select
    {{ dbt_utils.generate_surrogate_key(['order_id', 'customer_id']) }} as example_key,
    order_id,
    customer_id
from {{ ref('stg_orders') }}
