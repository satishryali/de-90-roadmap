{{ config(
    alias = 'stg_order_items_demo'
) }}

SELECT
    item_id,
    order_id,
    product_id,
    quantity,
    unit_price
FROM
    {{ source(
        'retail',
        'order_items'
    ) }}
