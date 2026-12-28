{{ config(
    enabled=var('enable_dynamic_lab'),
    materialized='dynamic_table',
    target_lag='1 hour',
    snowflake_warehouse=target.warehouse,
    on_configuration_change='apply'
) }}

select sales_date, net_sales
from {{ ref('daily_net_sales', version=2) }}
