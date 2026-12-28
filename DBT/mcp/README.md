# Snowflake MCP for the retail lab

The [project OpenCode config](../../opencode.jsonc) starts this local MCP server over stdio. It uses the official Snowflake Python connector and the same SQL files as the dbt walkthrough. Starting the server or listing its tools does not sign in to Snowflake or run SQL.

| Tool | What it does |
|---|---|
| `connection_info` | Show the active Snowflake account, role, and warehouse without reading tables. |
| `bootstrap_lab` | Create the four raw tables and load the baseline fixture. With `create_account_objects: true`, also create `DBT_LAB` and an X-Small `DBT_LAB_WH` if missing. |
| `raw_table_status` | Report raw table names and row counts from Snowflake metadata. |
| `load_late_refund` | Load the replayable late-refund fixture after the first dbt build. |

## Install and sign in

Run from the repository root:

```bash
python3.12 -m venv DBT/.venv
DBT/.venv/bin/python -m pip install -r DBT/requirements.txt -r DBT/mcp/requirements.txt
```

Create a `retail_lab` entry in the Snowflake connector's local [`connections.toml`](https://docs.snowflake.com/en/developer-guide/python-connector/python-connector-connect#using-the-connections-toml-file). It lives outside Git, normally at `~/.snowflake/connections.toml` or `~/.config/snowflake/connections.toml` on Linux. Reuse an existing named connection by setting `RETAIL_SNOWFLAKE_CONNECTION` in the OpenCode process environment.

Example for an account with [Snowflake OAuth for local applications](https://docs.snowflake.com/en/user-guide/oauth-local-applications):

```toml
[retail_lab]
account = "<organization>-<account>"
user = "<Snowflake login name>"
role = "<approved lab setup role>"
authenticator = "OAUTH_AUTHORIZATION_CODE"
oauth_scope = "refresh_token session:role:<approved lab setup role>"
```

Use the same role in `role` and `oauth_scope`. For browser SAML SSO, use `authenticator = "externalbrowser"` and omit `oauth_scope`. If neither OAuth nor SSO is available, configure the authentication method your account approves in your local connection. Put credentials only in the private local connection or its approved credential mechanism; the workspace config contains no secrets. Leave `database`, `schema`, and `warehouse` unset while creating objects that do not yet exist. Use the account identifier shown in Snowsight's connection details, not the `app.snowflake.com` page URL.

## Verify and provision

1. Open `/mcps` in OpenCode and look for `snowflake_lab`. Call `connection_info` and verify the account and role. If you use SSO, finish the browser sign-in on your machine.
2. Run `bootstrap_lab` using an approved role. For existing resources it needs warehouse usage, database usage, permission to create `RETAIL_RAW` and its tables, and permission to insert into them. Creating new account objects instead requires the applicable `CREATE DATABASE` and `CREATE WAREHOUSE` privileges. Existing roles, grants, and warehouse settings are left intact.
3. Call `raw_table_status`. For a new lab with the baseline loaded, expect **3 order deliveries, 4 items, 1 payment delivery, and 2 customers**. Continue with [the initial dbt build](../README.md#run-the-first-build), using a dbt role that reads raw data and writes only to its own model schemas.

The setup scripts are replayable. `bootstrap_lab` loads the baseline only; `load_late_refund` is separate so you can compare the first build and the incremental run. The SQL statements use the named lab namespace and do not accept caller-supplied SQL.
