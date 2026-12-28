{{ config(enabled=var('enable_labs'), materialized='view', secure=true, copy_grants=true) }}

select sales_date, net_sales
from {{ ref('settings_table') }}
