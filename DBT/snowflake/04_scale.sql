-- Use a separate schema copied from an empty fixture schema for cost experiments.
-- The sample space is isolated by the scale-* IDs and order/item IDs starting at 1,000,001.
use database DBT_LAB;
use schema RETAIL_RAW_SCALE;

merge into ORDERS_FEED as target
using (
    select 'scale-order-' || order_id as ingestion_id, order_id,
        dateadd(minute, -mod(order_id, 43200), sysdate()) as order_at
    from (
        select row_number() over (order by seq4()) + 1000000 as order_id
        from table(generator(rowcount => 1000000))
    )
) as batch on target.ingestion_id = batch.ingestion_id
when not matched then insert (ingestion_id, order_id, order_version, customer_id, order_at, status_code)
values (batch.ingestion_id, batch.order_id, 1, 1, batch.order_at, 'C');

merge into ORDER_ITEMS_FEED as target
using (
    select order_id as item_id, order_id
    from ORDERS_FEED
    where ingestion_id like 'scale-order-%'
) as batch on target.item_id = batch.item_id
when not matched then insert (item_id, order_id, quantity, unit_price)
values (batch.item_id, batch.order_id, 1, 20.00);

merge into PAYMENT_EVENTS_FEED as target
using (
    select 'scale-payment-' || order_id as event_id, order_id, order_at
    from ORDERS_FEED
    where ingestion_id like 'scale-order-%'
) as batch on target.ingestion_id = batch.event_id
when not matched then insert (ingestion_id, payment_event_id, order_id, event_type, event_at, amount, loaded_at)
values (batch.event_id, batch.event_id, batch.order_id, 'payment', batch.order_at, 20.00, sysdate());
