WITH sample_order AS (
    SELECT
        2599 AS gross_cents,
        500 AS refund_cents
)
SELECT
    {{ cents_to_dollars('gross_cents') }} AS gross_dollars,
    {{ cents_to_dollars('refund_cents') }} AS refund_dollars
FROM
    sample_order
