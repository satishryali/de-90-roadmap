SELECT
    order_id,
    amount,
    total_item_amount
FROM
    {{ ref('fct_orders') }}
WHERE
    amount <> total_item_amount
