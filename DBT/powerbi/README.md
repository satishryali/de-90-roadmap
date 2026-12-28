# Retail Finance — Daily Sales & Refunds

**The request from Finance:** “Give me one report I can use to check how much customers paid, how much we refunded, and why an earlier day's total changed. I need to trust the numbers before I share them.”

That request drives the dbt project. Snowflake holds the incoming records and runs the SQL. dbt turns those records into shared, tested totals. Power BI shows those totals to the people who use them. If a duplicated delivery appears in the raw feed, we fix it upstream in dbt so every report gets the same answer.

## Open and refresh the report

1. Open [`Retail Finance.pbip`](Retail%20Finance.pbip) in **Power BI Desktop on Windows**. Keep the adjacent `.Report` and `.SemanticModel` folders together with the `.pbip` file.
2. In **Transform data → Manage parameters**, set `SnowflakeServer` to your account's `organization-account.snowflakecomputing.com` hostname. If your default Snowflake role lacks access, set `SnowflakeRole` to a role with warehouse usage and read access to the reporting tables. Apply the changes.
3. Use **Home → Refresh** and sign in using an authentication method supported by your Snowflake account and the Power BI Snowflake connector. Power BI manages its own credentials; it does not use the MCP connection or dbt profile.
4. Check that you see **$100 gross payments, $0 refunds, and $100 net sales** on January 6, 2025, and **1 Complete / 2 Pending** in the order-status table.

The report uses **Import** mode. After a change, finish the dbt build and then refresh Power BI. If Desktop isn't available on your machine, open the [browser dashboard](../dashboard/README.md) or verify what the visuals read in a Snowsight worksheet:

```sql
select sales_date, gross_payments, refunds, net_sales, event_count
from DBT_LAB.DEV_SATISH_RETAIL_MARTS.DAILY_NET_SALES_V2
order by sales_date;

select order_date, status_label, order_count
from DBT_LAB.DEV_SATISH_RETAIL_MARTS.DAILY_ORDER_STATUS
order by order_date, status_label;
```

| Visual | dbt input | What it answers |
|---|---|---|
| Gross payments, refunds, and net sales cards | `DAILY_NET_SALES_V2` | How much money moved across the visible activity dates? |
| Daily payments and refunds | `DAILY_NET_SALES_V2` | On which UTC date did each payment or refund affect the totals? |
| Order status by order date | `DAILY_ORDER_STATUS` | How many orders from each UTC order date are currently in each status? |

The two tables are deliberately independent. A payment or refund **activity date** is not the **date the order was placed**. Power BI sums the net values calculated by dbt rather than implementing a second net-sales rule.

## Your assignment: explain the first change to Finance

Keep the baseline first. Trace its $100 card through `daily_net_sales` → `int_daily_payment_totals` → `fct_payment_events` → the raw payment feed. Ask: **Which delivery created the $100, and where would a duplicate become a problem?** This gives `source()`, `ref()`, and model grain a concrete purpose.

When you reach the incremental exercise, Finance receives a **$30 refund for Tuesday, January 7**, delivered after the original report. Before you load the [late-refund fixture](../snowflake/03_late_refund.sql), predict these outcomes and compare them with the report after dbt finishes and Power BI refreshes:

| What Finance should see | Expected |
|---|---:|
| January 6 net sales | $100.00 |
| January 7 net sales | −$30.00 |
| Net sales across both days | $70.00 |
| Net sales after replaying the refund fixture | Still $70.00 |

The subsequent [labs](../docs/labs.md) start from report problems:

| What happened to the report? | What you learn in dbt |
|---|---|
| It still shows the old totals after ingestion. | Follow source → model dependencies; check freshness and refresh order. |
| A $100 order with two items looks like $200. | Check the grain of a join and reconcile the mart before publishing. |
| The same $30 refund arrived twice. | Deduplicate by event ID and verify that incremental reruns are safe. |
| A business rule changed and broke a consumer. | Test and version the mart contract; build changes in an isolated CI schema. |
| A broken run is about to update Finance. | Stop publication at the release gate and investigate the failed checks. |

This starter points at the **development** marts. In the production-release lab, the Finance consumer uses the stable published view, `DBT_LAB.RETAIL_PUBLISHED.DAILY_NET_SALES`, so it stays on the last successful release when validation fails.
