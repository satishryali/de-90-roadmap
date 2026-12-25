# Production dbt checklist: 55 Snowflake scenarios

This checklist uses **dbt Core 1.12 + Snowflake**. For each exercise, predict what dbt will do, run it, and verify what actually changed in Snowflake. The final section separates Snowflake-specific and hosted features from the core workflow.

## 1–8 · Project setup, sources, and dependencies

| # | Feature | Production scenario to practice |
|---|---|---|
| 1 | Project setup, profiles, and targets | Use `dbt debug` to verify the account, role, warehouse, and target. Run the same project into two lab schemas. |
| 2 | `dbt_project.yml` and config inheritance | Default staging models to views and marts to tables. Override one model and inspect the resulting object. |
| 3 | Seeds and `dbt seed` | Load a small status mapping from CSV. Decide why it belongs in Git but a daily orders feed doesn’t. |
| 4 | Sources and `source()` | Declare an ingestion-owned `RAW.ORDERS` table. Change its physical name with `identifier` without changing the model’s `source()` call. |
| 5 | Source freshness | Simulate a missed load. Run `dbt source freshness` and decide whether to alert or stop the scheduled build. |
| 6 | Models, `ref()`, and the DAG | Trace `stg_orders → daily_revenue` from model code to compiled SQL and the build order. |
| **7** | **Dependency overrides: `-- depends_on:`** | Put a `ref()` behind an `{% if execute %}` branch so parsing can’t see it. Add `-- depends_on: {{ ref('stg_orders') }}` in a **SQL comment**, then confirm the edge appears in lineage. Ordinary `ref()` calls don’t need this override. [dbt reference](https://docs.getdbt.com/reference/dbt-jinja-functions/ref) |
| 8 | Node selection, tags, and `selectors.yml` | Preview with `dbt ls`. Compare selecting one model, its ancestors, its descendants, and a named group. |

## 9–15 · Modeling and materializations

| # | Feature | Production scenario to practice |
|---|---|---|
| 9 | Staging, intermediate, and mart models; grain | Join orders to order items, reproduce inflated revenue, then fix the grain and reconcile totals. |
| **10** | **Naming macros: `generate_schema_name`, `generate_alias_name`, `generate_database_name`** | Route a mart to `MARTS` in the simulated prod target and `DEV_SATISH_MARTS` in dev. Check that two developers don’t overwrite each other. Then customize the object name and database separately. [Custom schemas](https://docs.getdbt.com/docs/build/custom-schemas) |
| 11 | Views and tables | Build the same query both ways. Compare when logic runs, what gets stored, and when consumers see updates. |
| 12 | Ephemeral models and analysis files | Inspect an ephemeral model compiled into a downstream query. Keep a reconciliation query as an analysis without building a warehouse object. |
| 13 | Python models and Snowpark | Implement one transformation in Python and compare its runtime and supported materializations with the SQL version. |
| 14 | UDFs vs. macros | Put a normalization rule in a macro, then in a Snowflake UDF. Compare SQL generated at compile time with a function callable in the warehouse. |
| 15 | Custom materializations | Try a nonstandard build strategy in a disposable schema. Test what happens on the first run, a rerun, and a failed replacement. |

## 16–22 · Tests, contracts, and governance

| # | Feature | Production scenario to practice |
|---|---|---|
| 16 | Built-in generic data tests | Add duplicate IDs, null keys, unknown statuses, and missing customer records. Identify the appropriate test for each. |
| 17 | Custom generic and singular tests | Write a reusable nonnegative-amount test and a one-off test that returns days where source and mart revenue differ. |
| 18 | Unit tests, fixtures, and overrides | Feed a model mock paid, pending, and refunded orders. Verify the expected output without relying on live table contents. |
| 19 | Test severity, thresholds, and `store_failures` | Run the same bad data as a warning and then an error. Inspect stored failure rows and see when downstream builds are skipped. |
| 20 | Model contracts and constraints | Change a public model’s column type. See what the contract catches and what Snowflake actually enforces. |
| 21 | Model versions, groups, owners, and access | Publish a v2 while a dashboard still reads v1. Prevent another group from directly referencing a private model. |
| 22 | Grants vs. dbt model access | Give a reporting role `SELECT` on a mart. Compare Snowflake permissions with dbt’s rules for who can `ref()` a model. |

## 23–29 · Incremental processing, backfills, and history

| # | Feature | Production scenario to practice |
|---|---|---|
| 23 | `is_incremental()` and `unique_key` | Build an orders table, add a batch, then correct an existing order. Verify one row per order ID. |
| 24 | Incremental strategies and replay safety | Compare `append` with `merge`. Replay an identical batch and check whether IDs, counts, and totals stay unchanged. |
| 25 | Late data, incremental predicates, and microbatch | Load an order today for a previous day. Compare event time, ingestion time, and a lookback window before optimizing scans. |
| 26 | Duplicate records within a batch | Send two updates for one order. Deduplicate the incoming data deterministically before merging. |
| 27 | Schema evolution and `on_schema_change` | Add a column. Verify what changes in the target schema and whether old rows need an explicit backfill. |
| 28 | Backfills, full refresh, and deletes | Repair one historical week and compare with a full rebuild in a lab schema. Check what happens when the source removes an order. |
| 29 | Snapshots and history | Change a customer’s tier, then delete the customer from the source. Compare snapshot strategies and confirm how hard deletes are handled. |

## 30–36 · Hooks, Jinja, and packages

| # | Feature | Production scenario to practice |
|---|---|---|
| 30 | `pre-hook` | Write a model-start record to a lab audit table. Rerun after a failure and verify the hook can run safely again. |
| 31 | `post-hook` | Record that a model was materialized, then deliberately fail a test on that model. Confirm why **materialized** and **passed testing** are different statuses. |
| 32 | `on-run-start` and `on-run-end` | Record invocation start and summarize node results. Check which commands trigger the hooks and avoid unintended writes during a docs or compile run. |
| 33 | Jinja context and variables | Use `var()`, `env_var()`, `target`, and `this` to parameterize a lab model. Compare their values between targets. |
| 34 | Parsing vs. execution: `execute` and `run_query()` | Query Snowflake from a macro. Observe when it actually runs; `if execute` alone doesn’t limit it to a build. |
| 35 | Macros and `dbt run-operation` | Extract repeated logic into a macro, then write a maintenance operation you invoke explicitly instead of attaching it to every run. |
| 36 | Packages, locks, and `dispatch` | Install a pinned package with `dbt deps`, inspect its generated SQL, and try an adapter-specific override without editing package files. |

## 37–44 · CLI workflow, docs, local state, and CI

| # | Feature | Production scenario to practice |
|---|---|---|
| 37 | `parse`, `compile`, and `show` | Diagnose a model in stages: inspect project parsing, read the compiled SQL, and preview the result. |
| 38 | `run`, `test`, and `build` | Run the same broken project using each command. Identify which commands materialize models, which test them, and when failures block downstream work. |
| **39** | **`dbt docs generate` and `dbt docs serve`** | Add descriptions and a dashboard exposure. In Core v1, **generate** creates the docs and warehouse catalog metadata, including `catalog.json`; **serve** opens the generated site locally. Trace the dashboard back to its source. [Docs commands](https://docs.getdbt.com/reference/commands/cmd-docs) |
| **40** | **`dbt clean` and `clean-targets`** | Configure `target/` and `dbt_packages/` as clean targets, then compare before and after `dbt clean`. Reinstall packages with `dbt deps`. **Clean deletes configured local paths, not Snowflake tables**, and those two paths aren’t automatically included in every project. [Clean reference](https://docs.getdbt.com/reference/commands/clean) |
| **41** | **Partial parsing and `partial_parse.msgpack`** | Run two parses and compare cache reuse. Change a project input, then run `dbt --no-partial-parse parse` to compare with a fresh parse. dbt normally detects many changes; bypassing the cache is a **diagnostic**, not a step required after every macro or environment-variable edit. [Parsing reference](https://docs.getdbt.com/reference/parsing) |
| 42 | Artifacts and logs | Use `manifest.json` for graph metadata, `run_results.json` for outcomes, `catalog.json` for warehouse metadata, and `sources.json` for freshness results. Preserve the files you need before cleaning. |
| 43 | State selection, defer, and clone | Save a production-like manifest outside the active output directory. Test a change with `state:modified+`, then compare deferring to an upstream relation with cloning it. |
| 44 | Git, PR checks, and CI isolation | Build a PR in its own schema. Confirm a failed PR can’t overwrite production relations and a passing PR builds the intended changes. |

## 45–50 · Production operations and recovery

| # | Feature | Production scenario to practice |
|---|---|---|
| 45 | Orchestration and job dependencies | Schedule ingestion → freshness → dbt build → publish. Simulate a failed load and verify publication doesn’t happen. |
| 46 | Partial failure and `dbt retry` | Fail a model midway through a build. Inspect what succeeded and skipped, fix the problem, and retry using the previous run’s results. |
| 47 | Concurrent runs and reruns | Simulate a delayed run overlapping the next scheduled job. Prevent competing writes to the same target and verify safe replay. |
| 48 | Production authentication and least privilege | Run a job with a dedicated identity and an account-approved noninteractive login. Verify it can write only where intended. |
| 49 | Alerting and observability | Diagnose a stale dashboard using lineage, test results, run artifacts, and Snowflake Query History. Identify the failed node and the last successful refresh. |
| 50 | Rollback and recovery drill | Deploy wrong revenue logic in a lab schema, then revert it. Identify which tables or dates still need rebuilding and reconcile them before publishing. |

## 51–55 · Snowflake-specific and hosted feature families

| # | Feature | Production scenario to practice |
|---|---|---|
| 51 | Snowflake query tags, warehouse overrides, and cost | Tag a dbt run and compare full-build versus incremental queries in Query History before changing warehouse size. |
| 52 | Snowflake object settings | Compare transient and permanent tables, secure views, clustering, and grant preservation on rebuild. |
| 53 | Snowflake dynamic tables and Iceberg | Compare a Snowflake-managed refresh with a dbt-scheduled incremental build. Explore Iceberg separately if your account has the required storage and catalog setup. |
| 54 | Semantic Layer: semantic models, metrics, and saved queries | Define revenue once and check that different consumers get the same result. Verify which serving or export capabilities need a compatible runtime or hosted setup. |
| 55 | Hosted dbt and Mesh | Compare local Core with hosted jobs, CI, Catalog, and cross-project dependencies. Learn the underlying patterns locally before deciding which hosted features to try. |

## Where to start

Start with **#4, #6, and #7** in the [Snowflake lab](../../dbt_lab/README.md). Trace the existing model dependency first, then hide a reference from the parser and restore the edge explicitly. After that, do **#30–32** together and deliberately fail a test. These exercises show the difference between **what dbt knows before running**, **what it executes**, and **what it reports afterward**.
