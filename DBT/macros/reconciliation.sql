{% macro finance_reconciliation() %}
with ledger as (
    select distinct payment_event_id, event_at, event_type, amount
    from {{ source('raw', 'payment_events') }}
),
expected as (
    select
        event_at::date as sales_date,
        sum(case when event_type = 'payment' then amount else 0 end) as gross_payments,
        sum(case when event_type = 'refund' then amount else 0 end) as refunds,
        count(*) as event_count
    from ledger
    group by event_at::date
),
reported as (
    select sales_date, gross_payments, refunds, net_sales, event_count
    from {{ ref('daily_net_sales', version=2) }}
)

select
    coalesce(expected.sales_date, reported.sales_date) as sales_date,
    expected.gross_payments as expected_gross_payments,
    reported.gross_payments as reported_gross_payments,
    expected.refunds as expected_refunds,
    reported.refunds as reported_refunds,
    expected.gross_payments - expected.refunds as expected_net_sales,
    reported.net_sales as reported_net_sales,
    expected.event_count as expected_event_count,
    reported.event_count as reported_event_count
from expected
full outer join reported using (sales_date)
where expected.gross_payments is distinct from reported.gross_payments
    or expected.refunds is distinct from reported.refunds
    or expected.gross_payments - expected.refunds is distinct from reported.net_sales
    or expected.event_count is distinct from reported.event_count
{% endmacro %}
