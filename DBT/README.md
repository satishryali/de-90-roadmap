# Retail Sales & Refund Reconciliation

A production-style Snowflake and dbt learning project. Finance gets daily gross payments, refunds, and net sales. Support gets current order status. The stable Finance view advances only after freshness, build, and reconciliation checks pass.

**Start here:** Set up the connection and run the baseline below. Then follow the [55 numbered labs](docs/labs.md). You don't need external data: the project includes deterministic fixtures and an optional million-row workload.

**What you're building for:** Finance needs to trust its daily sales and refund numbers. Open the [browser dashboard](dashboard/README.md) or the [Power BI starter report and business assignment](powerbi/README.md) to see what the dbt models feed and why you'd change them.

To create the raw tables and load the fixtures through OpenCode, use the [Snowflake lab MCP server](mcp/README.md).

## The pipeline

```text
                       status_codes.csv
                              │
orders → stg_orders ──────────┴────────────────────→ daily_order_status
               └──┐
items → stg_order_items → int_order_item_totals ────→ fct_orders

payment deliveries → stg_payment_events → fct_payment_events
    → int_daily_payment_totals → daily_net_sales v1 / v2
    → checked v2 release table → stable Finance view

customers → stg_customers → customer_tier_history
```

| Output | Grain and business meaning |
|---|---|
| `daily_order_status` | One row per UTC order date and current status. Historical order counts can move between statuses. |
| `fct_orders` | One row per order. Merchandise total is based on line items; it can differ from money collected. |
| `fct_payment_events` | One row per immutable payment or refund. An event can arrive multiple times. A correction to money is a new compensating event, not a rewrite of the original event. |
| `daily_net_sales` | One row per UTC payment/refund date with activity. Gross and refunds are positive USD amounts; net equals gross minus refunds. This is an activity report, not accrual accounting. Version 2 adds event count; version 1 remains available. |
| `customer_tier_history` | One row per observed customer version, including a record for a hard delete. Snapshots only capture states they actually observe. |

The loader owns `RETAIL_RAW`; dbt owns staging and model schemas. `loaded_at` is UTC warehouse ingestion time, separate from event time. The facts use a two-day ingestion lookback, deterministic deduplication, and `merge`. An event from months ago still qualifies when it arrives today. Records delivered with an ingestion timestamp outside the lookback require a repair. The order feed uses monotonically increasing business versions per order; item rows are immutable and item deletes are not propagated automatically.

## Set up

Use Python 3.12 and a separate environment: this project pins **dbt Core 1.12.8** and **dbt Snowflake 1.12.6**. Run commands from the top-level `DBT` folder.

```bash
cd DBT
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt

export DBT_PROFILES_DIR="$HOME/.config/dbt/retail-finance"
mkdir -p -m 700 "$DBT_PROFILES_DIR"
cp -n profiles.example.yml "$DBT_PROFILES_DIR/profiles.yml"

export DBT_SNOWFLAKE_ACCOUNT='<organization>-<account>'
export DBT_SNOWFLAKE_USER='<your-Snowflake-user>'
export DBT_SNOWFLAKE_ROLE='<your-lab-role>'
export DBT_SNOWFLAKE_DATABASE=DBT_LAB
export DBT_SNOWFLAKE_WAREHOUSE=DBT_LAB_WH
export DBT_DEV_SCHEMA=DEV_SATISH

dbt --version
dbt deps
dbt parse
dbt debug --target dev
```

The profile uses Snowflake `externalbrowser` by default for SAML SSO. If you use the same local browser OAuth sign-in as the MCP server, set `DBT_SNOWFLAKE_AUTHENTICATOR=OAUTH_AUTHORIZATION_CODE`. A noninteractive job should use a dedicated user and an approved credential mechanism in its private profile. No credentials belong in the checkout. `dbt parse` and `dbt ls` can run without a warehouse login: supply dummy values for account, user, and role if you only want to inspect the project.

## Run the first build

1. As the lab database owner or ingestion role, run [`01_create_raw.sql`](snowflake/01_create_raw.sql) and [`02_baseline.sql`](snowflake/02_baseline.sql) in Snowflake. The SQL assumes `DBT_LAB` exists. If you use another database, update the `USE DATABASE` statements and profile accordingly. These fixtures use `RETAIL_RAW`, separate from the old practice feed.
2. Give the dbt dev role `USAGE` on the database, warehouse, and raw schema; `SELECT` on the raw tables; and permission to create its development schemas and objects, or have an admin pre-create `DEV_SATISH`, `DEV_SATISH_STAGING`, and `DEV_SATISH_MARTS` with object creation grants. The dbt role does not need permission to write raw data.

```bash
dbt source freshness --select source:raw
dbt ls --select +daily_order_status
dbt build --select +daily_order_status --indirect-selection cautious
dbt build --selector release
```

With default dev settings, inspect the results:

```sql
select * from DBT_LAB.DEV_SATISH_MARTS.DAILY_ORDER_STATUS order by status_label;
select * from DBT_LAB.DEV_SATISH_MARTS.DAILY_NET_SALES_V2 order by sales_date;
```

On the baseline, January 6, 2025 has **one Complete and two Pending orders**, and the Finance report has **$100 gross, $0 refunds, and $100 net**. Run [`03_late_refund.sql`](snowflake/03_late_refund.sql), then build again. January 6 stays at $100 net; January 7 now has **$0 gross, $30 refunds, and −$30 net**. Replay the SQL and rebuild: the financial totals and the two business-event IDs should be unchanged. Order 101 should still be the latest business version with status `R`.

The fixed dates are business dates; initial fixture deliveries get the current load time. Re-running an already ingested fixture intentionally doesn't reset its load time. If your fixtures age out, use a fresh clone or run the freshness failure lab. The release job uses freshness as a publication gate; a simple development `dbt build` doesn't invoke that gate.

## Simulated production

[`05_publication_and_roles.sql`](snowflake/05_publication_and_roles.sql) provisions the candidate schemas, release storage, and public-view schema with separate transformer and reporter grants. The lab administrator creates/assigns the roles first. `prod` means **simulated prod inside the lab database**. Grant the dev and CI roles write access only to their own namespaces.

```bash
# After ingestion has succeeded, using the approved lab transformer identity:
bash scripts/release.sh
```

The job checks raw freshness, builds the candidate, runs its tests, and copies the checked report into a new table under `RETAIL_RELEASES`. It then replaces the secure `RETAIL_PUBLISHED.DAILY_NET_SALES` view in one statement, preserving its grants. A failed build can leave partially updated candidate models; readers of the stable view still see the prior release. A failure between creating the release table and replacing the view can leave an unpublished table. The job saves separate artifacts under `artifacts/` and never overwrites a release table. Grant retention and release-table cleanup are administrator tasks.

The release script takes a same-host lock. In a multi-host scheduler, put **build, publish, and rollback** in the same single-writer job group. Run against a completed ingestion batch whose inputs won’t change during validation, or supply a batch-pinned raw snapshot. The freshness thresholds are for a frequent-ingestion example; use an ingestion heartbeat or batch manifest to distinguish a valid quiet day from a missed delivery in a real deployment.

## Where to look

- [55 hands-on labs](docs/labs.md): steps, prerequisites, and what to verify.
- [Practice notes editor](../practice/DBT/dbt-notes.html): open the local HTML file to write notes and add screenshots.
- [`models/`](models/), [`tests/`](tests/), and [`snapshots/`](snapshots/): the actual graph, tests, and customer history.
- [`snowflake/`](snowflake/): lab bootstrap, ingest/replay fixtures, and scale SQL.
- [`scripts/ci.sh`](scripts/ci.sh) and [`scripts/release.sh`](scripts/release.sh): isolated PR build and gated publication entry points. Connect them to your runner; no cloud jobs are created by this repository.
