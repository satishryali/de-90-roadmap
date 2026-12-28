"""Serve the retail lab's read-only dashboard on localhost."""

import argparse
import json
import os
import re
from datetime import UTC, datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Lock
from urllib.parse import urlsplit

from snowflake import connector


ROOT = Path(__file__).resolve().parent
ASSETS = {
    "/": ("index.html", "text/html; charset=utf-8"),
    "/dashboard.css": ("dashboard.css", "text/css; charset=utf-8"),
    "/dashboard.js": ("dashboard.js", "text/javascript; charset=utf-8"),
    "/mark.svg": ("mark.svg", "image/svg+xml"),
}
REPORT_LOCK = Lock()


def read_report(schema):
    connection_name = os.environ.get("RETAIL_SNOWFLAKE_CONNECTION") or "retail_lab"
    with connector.connect(
        connection_name=connection_name,
        warehouse="DBT_LAB_WH",
        login_timeout=120,
        query_timeout=30,
        enable_server_session_keep_alive_auto_detection=True,
        session_parameters={"QUERY_TAG": "retail_lab_dashboard"},
    ) as connection, connection.cursor() as cursor:
        cursor.execute(
            f"""
            select sales_date, gross_payments, refunds, net_sales, event_count
            from DBT_LAB.{schema}.DAILY_NET_SALES_V2
            order by sales_date
            """
        )
        sales = [
            {
                "date": day.isoformat(),
                "gross": str(int(gross * 100)),
                "refunds": str(int(refunds * 100)),
                "net": str(int(net * 100)),
                "events": events,
            }
            for day, gross, refunds, net, events in cursor.fetchall()
        ]
        cursor.execute(
            f"""
            select order_date, status_label, order_count
            from DBT_LAB.{schema}.DAILY_ORDER_STATUS
            order by order_date, status_label
            """
        )
        orders = [
            {"date": day.isoformat(), "status": status, "count": count}
            for day, status, count in cursor.fetchall()
        ]
    return {
        "sales": sales,
        "orders": orders,
        "schema": f"DBT_LAB.{schema}",
        "refreshed_at": datetime.now(UTC).isoformat(),
    }


class DashboardServer(ThreadingHTTPServer):
    def __init__(self, port, schema):
        super().__init__(("127.0.0.1", port), DashboardHandler)
        self.schema = schema
        self.allowed_hosts = {f"127.0.0.1:{port}", f"localhost:{port}"}


class DashboardHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Host") not in self.server.allowed_hosts:
            self.send_error(403)
            return

        path = urlsplit(self.path).path
        if path == "/api/report":
            if self.headers.get("Sec-Fetch-Site") == "cross-site":
                self.send_error(403)
            else:
                self.send_report()
            return

        if path not in ASSETS:
            self.send_error(404)
            return

        filename, content_type = ASSETS[path]
        self.send_content(200, content_type, (ROOT / filename).read_bytes())

    def send_report(self):
        if not REPORT_LOCK.acquire(blocking=False):
            self.send_json(409, {"error": "Another refresh is in progress. Try again when it finishes."})
            return

        try:
            report = read_report(self.server.schema)
        except connector.Error as error:
            self.log_error("Snowflake error %s (SQLSTATE %s, query ID %s)", error.errno, error.sqlstate, error.sfqid)
            if "not found in config" in (error.raw_msg or "").lower():
                message = "The Snowflake connection is missing from connections.toml. Set up the retail_lab profile and retry."
            else:
                message = (f"Snowflake could not refresh the report (code {error.errno}). "
                           "Complete any sign-in prompt on this machine, check that your role can read the marts, and retry.")
            self.send_json(503, {"error": message})
        else:
            self.send_json(200, report)
        finally:
            REPORT_LOCK.release()

    def send_json(self, status, payload):
        self.send_content(status, "application/json; charset=utf-8", json.dumps(payload).encode())

    def send_content(self, status, content_type, content):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(content)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header(
            "Content-Security-Policy",
            "default-src 'self'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'",
        )
        self.end_headers()
        self.wfile.write(content)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8765)
    args = parser.parse_args()
    schema = os.environ.get("RETAIL_MART_SCHEMA", "DEV_SATISH_RETAIL_MARTS").upper()
    if not re.fullmatch(r"[A-Z_][A-Z0-9_]{0,254}", schema):
        parser.error("RETAIL_MART_SCHEMA must be an unquoted Snowflake schema name.")
    if not 1 <= args.port <= 65535:
        parser.error("--port must be between 1 and 65535.")

    with DashboardServer(args.port, schema) as server:
        print(f"Retail Finance Dashboard: http://127.0.0.1:{args.port}/", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
