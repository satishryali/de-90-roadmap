{{ config(
    materialized = 'ephemeral'
) }}

WITH sample_order AS (

    SELECT
        101 AS order_id
)
SELECT
    order_id
FROM
    sample_order
