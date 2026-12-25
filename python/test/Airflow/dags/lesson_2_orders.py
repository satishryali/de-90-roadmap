from datetime import datetime, timezone
from airflow.sdk import dag, task

@dag(
    dag_id = "lesson_2_orders",
    schedule= "*/2 * * * *",
    start_date=datetime(2025,1,1,tzinfo=timezone.utc),
    catchup=False,
)
def lesson_2_orders():
    @task
    def get_orders():
        orders = ["ORD-101","ORD-102","ORD-103"]
        print(f"Found Orders: {orders}")
        return orders

    @task
    def count_orders(orders):
        print(f"order count: {len(orders)}")

    count_orders(get_orders())

orders_dag = lesson_2_orders()