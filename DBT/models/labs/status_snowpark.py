from snowflake.snowpark.functions import col, regexp_replace, upper


def model(dbt, session):
    dbt.config(materialized="table", packages=["snowflake-snowpark-python"])
    orders = dbt.source("raw", "orders")
    return orders.select(
        col("INGESTION_ID"),
        upper(regexp_replace(col("STATUS_CODE"), r"^\s+|\s+$", "")).alias("STATUS_CODE"),
    )
