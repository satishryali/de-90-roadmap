# 55 production dbt labs

Run these from `DBT` after completing the [baseline setup](../README.md). Each exercise has a check: predict the result, run the command or fault injection, and record what changed. Repeat failure drills in disposable namespaces.

```bash
export LAB_VARS='{enable_labs: true}'
```

Opt-in models are tagged `lab` and excluded from the release selector. For source mutations, clone `RETAIL_RAW` (for example, `create schema DBT_LAB.RETAIL_RAW_DRILL clone DBT_LAB.RETAIL_RAW`), set `DBT_RAW_SCHEMA=RETAIL_RAW_DRILL`, and use a separate `DBT_DEV_SCHEMA`. In Snowflake worksheets, explicitly use the clone. Return to the defaults with `unset DBT_RAW_SCHEMA` and `export DBT_DEV_SCHEMA=DEV_SATISH`.

## 1–8 · Setup, sources, and dependencies

| # | Exercise | Verify |
|---|---|---|
| 1 | Use the [example profile](../profiles.example.yml). Run `dbt debug --target dev`, then `dbt build --select +daily_order_status --indirect-selection cautious`. Repeat with `DBT_DEV_SCHEMA=DEV_SATISH_2`. | The account, role, and warehouse are correct and the builds create separate schemas. Compare with `--target ci` and an explicitly assigned PR schema. |
| 2 | Inspect [`dbt_project.yml`](../dbt_project.yml). Run `dbt ls --select stg_orders fct_orders daily_net_sales --output json`, then query `INFORMATION_SCHEMA.TABLES`. | Staging inherits views and most marts inherit tables. `fct_orders` overrides the folder config with incremental `merge`; its warehouse object is a table. |
| 3 | Run `dbt seed --select status_codes`, update a label in the CSV in a working copy, reseed, and query the report after rebuilding. | The label changes. The reference set is small and versioned; ingestion load times and raw orders stay in Snowflake. |
| 4 | Run the rename section of [`labs.sql`](../snowflake/labs.sql). `dbt compile --select stg_orders --vars '{orders_identifier: ORDERS_FEED_RENAMED}'`. | Compiled SQL points to the renamed table and the model's `source()` call is unchanged. |
| 5 | Run the stale-clone section in `labs.sql`. `DBT_RAW_SCHEMA=RETAIL_RAW_STALE dbt source freshness --select source:raw.orders`. Change the clone's age to 13 hours and rerun. | At 25 hours the command fails; at 13 hours it warns with these thresholds. Inspect `target/sources.json`. The job deliberately allows warning-level freshness. |
| 6 | `dbt ls --select +daily_net_sales`; `dbt compile --select daily_net_sales`; `dbt build --selector finance`. | Trace the raw payment feed to the fact, shared rollup, and report versions. Compare `depends_on.nodes` in `manifest.json` with the actual Snowflake relations in compiled SQL. |
| 7 | In [`dependency_probe.sql`](../models/labs/dependency_probe.sql), remove the first SQL comment temporarily. Parse with `--vars "$LAB_VARS"`, inspect the edge, then restore `-- depends_on: {{ ref('stg_orders') }}` and reparse. | The parse-only graph initially misses the hidden `ref()`. After the comment is restored, `dbt ls --select +dependency_probe --vars "$LAB_VARS"` includes staging. |
| 8 | Compare `dbt ls --select stg_orders`, `+stg_orders`, `stg_orders+`, `tag:finance`, and `dbt ls --selector finance`. | The prefix includes ancestors; the suffix includes descendants; the named selector includes the Finance models and their parents. |

## 9–15 · Modeling and materializations

| # | Exercise | Verify |
|---|---|---|
| 9 | Compile [`order_grain.sql`](../analyses/order_grain.sql) and run the compiled query. Follow `stg_order_items` → `int_order_item_totals` → `fct_orders`. | Order 101 has two items. Summing its header amount after the join yields $200; the order-grain balance is $100. Financial revenue comes from the payment events, not merchandise. |
| 10 | Run `dbt ls --select naming_probe --output json --vars '{enable_labs: true, naming_lab_alias: example_alias, naming_lab_database: DBT_LAB}'` for two dev schema values and `--target prod`. | See `DEV_SATISH_MARTS`, a second developer namespace, and `RETAIL_BUILD_MARTS`. To demonstrate database routing, supply another existing lab database (listing only needs its name). The alias changes independently. |
| 11 | Use `status_sql` as a view, then set `status_sql_materialization: table` in `--vars`. Change a source value in a clone. | The view reads the update immediately. The table changes after rebuilding. Look at the stored objects and query history. |
| 12 | Compile `fct_orders` and `reconcile_daily_net_sales`. | `int_order_item_totals` becomes a CTE; the analysis compiles to SQL without creating a Snowflake object. |
| 13 | Build `status_sql` with lab vars, then `dbt run --select status_snowpark --vars '{enable_python_lab: true}'`. | Compare results by `ingestion_id` and Snowflake execution history. The Python example materializes as a table; try a view only as a controlled compilation failure. Snowpark execution and package access require account support. |
| 14 | Create the UDF from `labs.sql` in your lab schema. Compare a direct call to `NORMALIZE_STATUS` with compiled `status_sql`. | Macro output is part of the query text; the UDF is a named Snowflake object invoked in SQL. |
| 15 | Build `materialization_probe` twice. Set `fail_materialization_lab: true` for the third run. | First run creates a transient table; rerun replaces it; invalid SQL fails before a successful replacement. Query the existing table afterward. |

## 16–22 · Tests, contracts, and governance

| # | Exercise | Verify |
|---|---|---|
| 16 | In a raw clone insert a duplicate order delivery ID, set an unknown order status on the latest version, and give an order a missing customer ID. To try a null key, use a disposable table with a nullable column and point `orders_identifier` at it; baseline DDL prevents nulls. | `unique`, `accepted_values` (try an invalid payment type), `relationships`, and `not_null` each diagnose their own fault. See `staging.yml` for the status seed relationship. |
| 17 | Insert a negative payment in a clone. Separately change a reported total in a disposable candidate mart, then run `dbt test --select assert_daily_net_sales_reconciles`. | The generic `nonnegative` test finds the amount; the reconciliation test returns the bad date and expected vs. reported values. Rebuild to restore the mart. |
| 18 | Run `dbt test --select test_type:unit` after building the inputs. Modify an expected row in [`unit_tests.yml`](../models/marts/unit_tests.yml) and rerun. | Mock rows cover Complete/Pending/Refunded. CSV payment fixtures test replay, and `is_incremental` overrides exercise both incremental and full paths. The tests use mocked row content; dbt may introspect warehouse column types. |
| 19 | `dbt build --select audit_probe+ --vars '{enable_labs: true, audit_test_severity: warn}'`; repeat with `audit_test_severity: error`. | A warning allows the downstream model; an error skips it. Locate the failing row in the stored test relation. Change `warn_if` and `error_if` to experiment with thresholds. |
| 20 | Change `daily_net_sales_v2` to return `net_sales` as a string in a disposable working copy. Run its build. | dbt fails the type contract. Compare Snowflake's enforced `NOT NULL` with informational primary/foreign key constraints on standard tables. Restore the SQL before continuing. |
| 21 | Build both Finance versions and the [`finance_legacy_report`](../models/marts/finance_legacy_report.sql). Temporarily point that Reporting-owned view at private `fct_payment_events` and parse. | The v1 consumer is unchanged by v2's added `event_count`; a direct cross-group `ref()` to the private fact is rejected. |
| 22 | Bootstrap the role example and publish once. Query the public view as `RETAIL_REPORTER` and attempt to read the candidate table. | Snowflake grants allow only the published view. dbt `access` still governs project-level references separately. |

## 23–29 · Incremental processing, backfills, and history

| # | Exercise | Verify |
|---|---|---|
| 23 | Build once, ingest [`03_late_refund.sql`](../snowflake/03_late_refund.sql), then rebuild. Inspect `fct_orders` for order 101. | The business version advances to 3. `merge` updates the existing key rather than inserting a second order. |
| 24 | Run `+append_payment_deliveries` twice with lab vars, then compare with running `+fct_payment_events` twice. | The intentionally unsafe append grows on replay. `merge` maintains one row per payment or refund. |
| 25 | Follow the late refund from `loaded_at` to its earlier `sales_date`. Run `+payment_predicate_lab` twice; then try `dbt build --select +microbatch_payment_events --vars '{enable_microbatch_lab: true}' --event-time-start 2025-01-06 --event-time-end 2025-01-08`. | The seven-day **destination** predicate cannot match the historical rows on replay and creates duplicates. The main model does not use this predicate. Compare the daily microbatch output with the report, then explicitly rerun Tuesday's batch as a historical repair. |
| 26 | Read the two order versions and two refund deliveries in the late-refund fixture. Change input arrival order in a clone and build again. | Highest order version wins; newest delivery wins for a repeated payment event. Conflicting immutable payloads fail the source tests instead of silently publishing a different value. |
| 27 | Add a derived column to `fct_payment_events`. Run once with `on_schema_change: fail`, then retry with `append_new_columns` in the lab. | The first build reports schema drift; the second adds a column. Old rows outside the ingestion window need a backfill to populate the value. |
| 28 | In a clone run `dbt build --select fct_payment_events+ --vars '{backfill_start: "2025-01-06", backfill_end: "2025-01-13"}'`. Compare with a `--full-refresh` build in a second schema. Delete a raw payment event in the clone and rerun the incremental path. | The date window reprocesses source events with an exclusive end date; a source delete does not delete an existing merge row. Reconciliation catches the mismatch. A full rebuild in the clone restores agreement. |
| 29 | Point a fresh dev schema at `RETAIL_RAW_HISTORY`. Run both snapshots with `dbt build --select +customer_tier_history +customer_tier_check_lab --vars "$LAB_VARS"`. Run the update and delete sections of `labs.sql` separately, snapshotting between them. | Compare strategy boundaries and `dbt_is_deleted`. A timestamp snapshot needs a trustworthy `updated_at`; a check snapshot compares tier content. Customer deletion may fail the order relationship test; select just the snapshot paths for this drill. |

## 30–36 · Hooks, Jinja, and packages

| # | Exercise | Verify |
|---|---|---|
| 30 | Run `dbt seed` to set up the base schema, then `dbt build --select audit_probe --vars '{enable_labs: true, enable_audit: true}'`. Rerun after the deliberate failure. | `RETAIL_DBT_AUDIT` has one model-start row per invocation. Its merge key prevents duplicate audit records for the same event. |
| 31 | Inspect the pre/post hooks of [`audit_probe.sql`](../models/labs/audit_probe.sql) and the audit records. | The model was materialized although its data test failed. A model post-hook is not a publication gate. |
| 32 | Compare the same audit-enabled build with `dbt compile` and `dbt docs generate`. | Start/end hooks record run/build commands only; the macro guard stops audit writes during docs or compile. Audit records remain operational metadata, not proof of publication. |
| 33 | Set `DBT_LAB_LABEL=pr` and run `naming_probe` with `naming_lab_label: finance` in the vars. Repeat with another target. | The output exposes `env_var()`, `var()`, `target.name`, and `this.identifier` directly. |
| 34 | `dbt parse --vars "$LAB_VARS"`, then `dbt compile --select query_probe_model --vars "$LAB_VARS"` and `dbt run` for the same node. | `query_probe()` logs when `run_query()` reaches Snowflake. Parsing skips it, but compilation can execute it. |
| 35 | Trace `normalize_status` from model to macro. In the recovery lab invoke `restore_daily_sales` with `dbt run-operation` and an approved release ID. | Common SQL is reusable at compile time; recovery is an explicit warehouse operation, not a hook. |
| 36 | Run `dbt deps` and inspect `package-lock.yml`; compile `package_probe` and `status_sql`. In a working copy, change the project-owned `snowflake__normalize_status` macro and compare. | `dbt_utils.generate_surrogate_key` expands from the pinned package; dispatch chooses the Snowflake implementation without edits in `dbt_packages/`. |

## 37–44 · CLI, docs, artifacts, and CI

| # | Exercise | Verify |
|---|---|---|
| 37 | Run `dbt parse`, `dbt compile --select daily_net_sales`, then `dbt show --select daily_net_sales --limit 5`. | Separate graph/config errors, SQL generation errors, and Snowflake execution/results. |
| 38 | Run `dbt run --select audit_probe+`, `dbt test --select audit_probe`, and `dbt build --select audit_probe+`, all with lab vars. | `run` materializes without tests; `test` evaluates the existing relation; `build` skips affected downstream nodes on the failure. |
| 39 | Run `dbt docs generate` and `dbt docs serve`; open `finance_dashboard` in the graph. | `manifest.json` describes graph nodes and `catalog.json` holds warehouse metadata. The exposure traces back to raw payments. |
| 40 | Copy wanted artifacts out of `target`, then run `dbt clean` and `dbt deps`. | `target/` and `dbt_packages/` are removed and packages reinstalled. Snowflake tables are unaffected. |
| 41 | Run `dbt parse` twice, inspect `target/partial_parse.msgpack`, change a description, and compare with `dbt --no-partial-parse parse`. | Compare cache use and the new manifest. Bypassing the cache is a diagnostic, not a normal requirement for edits. |
| 42 | Save a build's `manifest.json` and `run_results.json`, docs' `catalog.json`, and freshness's `sources.json`. | Identify a model's upstream graph, execution status, warehouse column type, and last ingestion time from the matching files. |
| 43 | Save a production-like manifest outside `target/`. Change a model and run `dbt ls --select 'state:modified+' --state /path/to/baseline`. Run `bash scripts/ci.sh /path/to/baseline` with a unique CI schema, then try `dbt clone --target ci --state /path/to/baseline --select fct_orders` in another CI schema. | Deferral resolves unbuilt ancestors to baseline relations when appropriate; clone creates a lab relation, using Snowflake zero-copy cloning for eligible tables. The CI role needs read access to the baseline. |
| 44 | Configure your PR runner to call `bash DBT/scripts/ci.sh` with `DBT_CI_SCHEMA=RETAIL_PR_<number>_<attempt>`. Pre-provision the CI schemas or allow scoped provisioning via the runner. | Run one passing PR and one with a failing test. Inspect relations and prove the CI role cannot modify publication or production-candidate schemas. |

## 45–50 · Operate and recover

| # | Exercise | Verify |
|---|---|---|
| 45 | Make the loader a scheduler prerequisite for [`release.sh`](../scripts/release.sh). Publish one successful build, then point the job at the stale clone. | The release exits after freshness and the stable view still resolves to the prior checked table. |
| 46 | In dev, introduce an errored model or use the failing audit lab. Keep `target/run_results.json`, fix the failure, and run `dbt retry` before another command overwrites the artifacts. | Successfully built nodes can remain; retry reuses the previous invocation's results. For a failed release, run the complete release script after the fix so publication passes through every gate. |
| 47 | Hold the release lock with `flock -x artifacts/.release.lock ...` on one runner and start a second job. Repeat the scheduling test with your orchestrator's single-writer setting. | The competing local run exits. A local lock does not protect separate hosts; the scheduler must serialize writers. Replayed events leave totals unchanged. |
| 48 | Use the dedicated transformer and reporter roles in [`05_publication_and_roles.sql`](../snowflake/05_publication_and_roles.sql) and account-approved job authentication. | Transformer can read raw data and build candidates; reporter can query the stable view; a write attempt to raw as transformer is denied. Add a separate publisher role for stronger separation if you deploy this outside the lab. |
| 49 | Simulate a stale report. Compare the run artifacts, the exposure graph, the stable view definition from `GET_DDL`, and Snowflake Query History. | Explain which source or model failed, which release is currently served, and when a version was last published. Wire a scheduler notification to failed jobs. |
| 50 | In simulated prod, compare release IDs. Repoint to a known good release under the same single-writer lock: `dbt run-operation restore_daily_sales --target prod --args '{release_id: run_...}'`. Revert the change, determine affected dates, and rebuild/reconcile before republishing. | Rollback restores what readers see immediately; it does not repair candidate tables. The repaired release must pass the full gate. |

## 51–55 · Snowflake and hosted dbt

| # | Exercise | Verify |
|---|---|---|
| 51 | Create `RETAIL_RAW_SCALE` by cloning the baseline to preserve fixture customers. Run [`04_scale.sql`](../snowflake/04_scale.sql), use a fresh dev schema, and point `DBT_RAW_SCHEMA` at the scale clone. Compare tagged full and incremental runs in Query History. Set `settings_lab_warehouse` when running the settings model to try an override. | There are one million added rows in each large feed. Record bytes and partitions scanned, query duration, and warehouse facts before drawing a cost conclusion. A run immediately after initial ingestion can still scan the lookback window's entire batch; use controlled ingestion timings in the clone to check steady-state behavior. |
| 52 | Run `settings_secure_view+ settings_table` with lab vars (build the Finance mart first). Compare with the transient materialization probe; inspect `SHOW` output. Grant a lab role read access and rebuild. | Observe permanent vs. transient tables, secure view flags, clustering configuration, and grant preservation. |
| 53 | Run `dbt build --select daily_sales_dynamic --vars '{enable_dynamic_lab: true}'` after the mart exists. Compare refresh history with the scheduled `merge` job. If your account has an approved Iceberg catalog and external volume (or managed storage configuration), have the owner provision a disposable Iceberg table, ingest the same sample there, and declare it as a dbt source. | Snowflake controls dynamic table refresh; dbt jobs control incremental fact materialization. The dynamic table is downstream of the normal mart, so its freshness still depends on upstream builds. Iceberg storage/catalog and privileges are account-specific; compare querying it and warehouse-managed tables. |
| 54 | Inspect [`semantic.yml`](../models/marts/semantic.yml) and the graph/semantic artifact, build the daily spine, and compare the saved query `retail_daily_net_sales` with `DAILY_NET_SALES_V2`. Use a compatible MetricFlow runtime for querying or a configured hosted Semantic Layer for serving/exporting. | Gross minus refunds is defined once as the Finance measure; consumers agree on the values and UTC grain. Parsing validates metadata, not serving capability. |
| 55 | With hosted access, connect this repository using `DBT/` as its project directory. Set up a deployment job and PR CI, register a production environment, and publish the Finance v2 public model from this project. In a second project add `projects: [{name: retail_finance}]` to `dependencies.yml` and reference `{{ ref('retail_finance', 'daily_net_sales', version=2) }}`. | Compare hosted job/CI/Catalog behavior with local artifacts. Cross-project resolution requires a compatible hosted Mesh setup and a published upstream deployment. Without hosted access, use `finance_legacy_report`, groups, and the public versioned contract to practice the producer/consumer boundary. |
