select sales_date, gross_payments, refunds, net_sales, event_count
from {{ ref('int_daily_payment_totals') }}
