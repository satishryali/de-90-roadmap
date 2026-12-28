select sales_date, gross_payments, refunds, net_sales
from {{ ref('int_daily_payment_totals') }}
