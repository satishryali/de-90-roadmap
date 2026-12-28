{# Group access is intentional: this lab reads Finance's private fact. #}
{{ config(
    enabled=var('enable_microbatch_lab'),
    group='finance',
    materialized='incremental',
    incremental_strategy='microbatch',
    event_time='sales_date',
    batch_size='day',
    begin='2025-01-06',
    lookback=2
) }}

select sales_date, sum(net_sales) as net_sales
from {{ ref('microbatch_payment_days') }}
group by sales_date
