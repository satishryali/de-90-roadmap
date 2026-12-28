{{ config(enabled=var('enable_labs'), materialized='lab_transient_refresh') }}

{% if var('fail_materialization_lab', false) %}
    select invalid_column from {{ ref('stg_orders') }}
{% else %}
    select order_id from {{ ref('stg_orders') }}
{% endif %}
