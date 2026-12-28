{{ config(enabled=var('enable_microbatch_lab'), group='finance', materialized='view') }}

select sales_date, net_sales
from {{ ref('fct_payment_events') }}
