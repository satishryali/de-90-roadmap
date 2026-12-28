# Retail Finance browser dashboard

Use this dashboard on Linux or any machine with a browser. It reads the same two Snowflake marts as the [Power BI report](../powerbi/README.md). It gives you KPI cards, a date range filter, payment and refund bars, an order status breakdown, and the daily ledger.

From the repository root:

```bash
DBT/.venv/bin/python DBT/dashboard/server.py
```

Open [http://127.0.0.1:8765](http://127.0.0.1:8765). The dashboard uses your existing local `retail_lab` Snowflake connection. If Snowflake opens a browser sign-in, finish it on the same machine. For a fresh installation, install `DBT/mcp/requirements.txt` in `DBT/.venv` and follow the [Snowflake connection setup](../mcp/README.md). Press `Ctrl+C` in the server terminal when you’re done. If the port is in use, pass `--port 8766` and use that address instead.

The dashboard reads `DAILY_NET_SALES_V2` and `DAILY_ORDER_STATUS` in `DBT_LAB.DEV_SATISH_RETAIL_MARTS` through `DBT_LAB_WH`. For another developer target, set `RETAIL_MART_SCHEMA` before starting it. Only `SELECT` permission on the marts is needed, along with usage on the database, schema, and warehouse. The server listens on localhost and contains no credentials.

## Use it to learn dbt

1. On the untouched baseline, confirm the three Finance cards read **$100.00 gross, $0.00 refunds, $100.00 net**, and the order panel shows **1 Complete / 2 Pending**.
2. Expand **Where do these numbers come from?** and trace the `$100` from the daily mart back to the raw payment feed. The dashboard displays the value calculated upstream.
3. In the late-refund exercise, finish the dbt build and click **Refresh from Snowflake**. With **All dates** selected, expect **$70.00 net**. Filter to **January 7, 2025** and expect **−$30.00 net** and no orders placed that day. The refund's activity date and the order's placement date are separate.
4. Replay the fixture and refresh once more. The numbers should stay the same.

The date filter only changes what you see; it does not rerun dbt. Refresh reloads the latest built marts. The timestamp on the page is the time of that read, separate from dbt’s source freshness checks.
