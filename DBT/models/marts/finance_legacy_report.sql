{{ config(materialized='view') }}

select sales_date, gross_payments, refunds, net_sales
from {{ ref('daily_net_sales', version=1) }}
