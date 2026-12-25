# Set up dbt with Snowflake

**What we did:** We installed dbt and ran `dbt init` to generate a Jaffle Shop sample project and a local Snowflake profile. The first connection check failed because the profile used only the short account name. We then verified a successful connection using the full account identifier. `dbt init` created the project and profile; `dbt debug` checked the connection.

**Current state:** The generated sample projects and local profile were removed so you can start from scratch. The Snowflake lab resources and Python environment were left in place. Run `dbt init` once for your own project, then run `dbt debug` from inside it.

These commands are for **dbt 2.0.20**, installed in the repository’s Python virtual environment. No Docker container is needed: dbt runs locally and Snowflake executes the SQL.

## 1. Know your Snowflake settings

| Prompt | Value |
| --- | --- |
| Adapter | `snowflake` |
| Account | Full `organization-account` identifier, not just the account name or a URL |
| User | Your Snowflake login name |
| Database | `DBT_LAB` |
| Warehouse | `DBT_LAB_WH` |
| Schema | `DBT_DEV` |
| Role | `SYSADMIN` for this personal lab, or the lab role you chose |

If you need to look up the account identifier again, run this in Snowsight:

```sql
select current_organization_name() || '-' || current_account_name()
    as dbt_account;
```

## 2. Initialize one project

From the repository root in Bash:

```bash
source .venv/bin/activate
cd python/test/DBT
dbt --version

export DBT_PROFILES_DIR="$HOME/.config/dbt/snowflake-learning"
mkdir -p -m 700 "$DBT_PROFILES_DIR"
(umask 077; dbt init --project-name my_dbt_project)
```

Enter the Snowflake settings above and choose the authentication method your account supports. If your account requires MFA for client logins, choose a supported MFA method rather than assuming plain `Password` is enough. `DBT_PROFILES_DIR` keeps the profile outside the Git checkout; the initializer can write the password into that local file when password authentication is selected.

`--project-name` names the generated folder; it does **not** make the project empty. This CLI uses a sample template by default. Use it as a scaffold and replace the sample models with your own as you work through the [checklist](./DBT-Checklist.md).

## 3. Verify the connection from the project directory

In the same terminal:

```bash
cd my_dbt_project
dbt debug
```

Check that the connection test succeeds and that dbt reports the expected warehouse, database, schema, and role. If you open a new terminal, reactivate the virtual environment and set `DBT_PROFILES_DIR` again before running dbt.

- **`The current dir is not a dbt project dir`:** Go into the directory containing `dbt_project.yml`, not its parent.
- **HTTP 404 at `<account>.snowflakecomputing.com`:** Check that the profile uses the full account identifier before troubleshooting your password.
- **`dbt init` creates a project but connection validation fails:** Correct the profile and rerun `dbt debug` from the generated folder. Running `dbt init` again can create another sample copy.

A passing `dbt debug` confirms the connection. It does not build your models; `dbt build` is the next step after you write your first model.
