{{ config(
    enabled=var('enable_labs'),
    materialized='table',
    transient=false,
    copy_grants=true,
    cluster_by=['sales_date'],
    query_tag='retail_settings_lab',
    snowflake_warehouse=var('settings_lab_warehouse', target.warehouse)
) }}

select * from {{ ref('daily_net_sales', version=2) }}
