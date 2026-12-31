def model(dbt,session):
    dbt.config(materialized = 'table')
    df = dbt.ref("stg_orders")
    filtered_df = df.filter(df["amount"]>300)
    return filtered_df