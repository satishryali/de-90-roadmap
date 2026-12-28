-- depends_on: {{ ref('stg_orders') }}
{{ config(enabled=var('enable_labs'), materialized='view') }}

{% if execute %}
    select count(*) as orders_seen from {{ ref('stg_orders') }}
{% else %}
    select 0 as orders_seen
{% endif %}
