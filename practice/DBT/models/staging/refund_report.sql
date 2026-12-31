{{ config(
    materialized = 'table'
) }}

SELECT
    order_id,
    refund_total
FROM
    {{ ref('refund_totals') }}
