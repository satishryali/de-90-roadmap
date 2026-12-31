{{ config(group='finance') }}

select
    sales_date,
    sum(gross_payment)::number(18, 2) as gross_payments,
    sum(refund_amount)::number(18, 2) as refunds,
    sum(net_sales)::number(18, 2) as net_sales,
    count(*)::number(38, 0) as event_count
from {{ ref('fct_payment_events') }}
group by sales_date
