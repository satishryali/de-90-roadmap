SELECT
    COUNT(*) AS refunded_orders,
    SUM(refund_total) AS total_refunded
FROM
    {{ ref('refund_report') }}
