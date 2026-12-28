select 1 as missing_finance_data
where not exists (select 1 from {{ ref('daily_net_sales', version=2) }})
