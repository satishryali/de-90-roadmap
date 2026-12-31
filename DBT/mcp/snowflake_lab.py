import os
import sys
from contextlib import contextmanager, redirect_stdout
from io import StringIO
from pathlib import Path
from threading import Lock

from mcp.server.fastmcp import FastMCP
from mcp.server.fastmcp.exceptions import ToolError
from mcp.types import ToolAnnotations
from snowflake import connector


SQL_DIR = Path(__file__).resolve().parents[1] / "snowflake"
WAREHOUSE = "DBT_LAB_WH"
SESSION_LOCK = Lock()

server = FastMCP(
    "Snowflake retail lab",
    instructions="Inspect the Snowflake session and run the retail dbt lab's fixed setup and fixture scripts.",
)


@contextmanager
def lab_connection():
    name = os.environ.get("RETAIL_SNOWFLAKE_CONNECTION") or "retail_lab"
    try:
        # Browser authentication may write a sign-in message to stdout, which is reserved for MCP.
        with SESSION_LOCK, redirect_stdout(sys.stderr):
            with connector.connect(
                connection_name=name,
                login_timeout=120,
                request_timeout=30,
                query_timeout=120,
                session_parameters={"QUERY_TAG": "retail_lab_mcp", "TIMEZONE": "UTC"},
            ) as connection:
                yield connection
    except connector.Error as error:
        message = (error.raw_msg or "").lower()
        if "connection" in message and ("not found" in message or "unknown" in message):
            hint = f"Add [{name}] to the local Snowflake connections.toml."
        elif "password" in message and ("empty" in message or "required" in message):
            hint = f"The [{name}] connection requires local Snowflake authentication."
        else:
            hint = "Check the lab connection's authentication and Snowflake grants."

        details = f"code {error.errno}, SQLSTATE {error.sqlstate or 'unavailable'}"
        if error.sfqid:
            details += f", query ID {error.sfqid}"
        raise ToolError(f"{hint} ({details})") from None


def run_script(connection, filename: str) -> dict:
    script_path = SQL_DIR / filename
    query_ids = []
    for cursor in connection.execute_stream(
        StringIO(script_path.read_text(encoding="utf-8")), remove_comments=True
    ):
        with cursor:
            query_ids.append(cursor.sfqid)
    return {"script": filename, "query_ids": query_ids}


@server.tool(annotations=ToolAnnotations(readOnlyHint=True))
def connection_info() -> dict:
    """Verify the signed-in Snowflake account, active role and warehouse without reading tables."""
    with lab_connection() as connection, connection.cursor(connector.DictCursor) as cursor:
        cursor.execute(
            """
            select current_organization_name() as organization,
                current_account_name() as account, current_role() as role,
                current_database() as database_name, current_warehouse() as warehouse
            """
        )
        return cursor.fetchone()


@server.tool(annotations=ToolAnnotations(destructiveHint=False, idempotentHint=True))
def bootstrap_lab(create_account_objects: bool = False) -> dict:
    """Create retail raw tables and load the small baseline. Optionally create DBT_LAB and DBT_LAB_WH if missing."""
    completed = []
    with lab_connection() as connection:
        if create_account_objects:
            completed.append(run_script(connection, "00_create_lab.sql"))

        with connection.cursor() as cursor:
            cursor.execute(f"use warehouse {WAREHOUSE}")

        completed.append(run_script(connection, "01_create_raw.sql"))
        completed.append(run_script(connection, "02_baseline.sql"))
    return {"completed": completed}


@server.tool(annotations=ToolAnnotations(destructiveHint=False, idempotentHint=True))
def load_late_refund() -> dict:
    """Load the fixed late-refund fixture into DBT_LAB.RETAIL_RAW after the baseline has been built."""
    with lab_connection() as connection:
        with connection.cursor() as cursor:
            cursor.execute(f"use warehouse {WAREHOUSE}")
        return run_script(connection, "03_late_refund.sql")


@server.tool(annotations=ToolAnnotations(readOnlyHint=True))
def raw_table_status() -> list[dict]:
    """List the four retail raw tables and their Snowflake metadata row counts."""
    with lab_connection() as connection, connection.cursor(connector.DictCursor) as cursor:
        cursor.execute(f"use warehouse {WAREHOUSE}")
        cursor.execute(
            """
            select table_name, row_count
            from DBT_LAB.INFORMATION_SCHEMA.TABLES
            where table_schema = 'RETAIL_RAW' and table_name in (
                'ORDERS_FEED', 'ORDER_ITEMS_FEED', 'PAYMENT_EVENTS_FEED', 'CUSTOMERS_FEED'
            )
            order by table_name
            """
        )
        return cursor.fetchall()


if __name__ == "__main__":
    server.run()
