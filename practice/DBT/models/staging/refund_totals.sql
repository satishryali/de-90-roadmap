{{ config(
    materialized = 'ephemeral'
) }}

SELECT
    column1 AS order_id,
    SUM(column2) AS refund_total
FROM
VALUES
    (
        201,
        8
    ),
    (
        201,
        12
    ),
    (
        202,
        5
    )
GROUP BY
    column1
