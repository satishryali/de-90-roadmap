-- Three orders, two items on order 101, and one $100 payment.
use database DBT_LAB;

merge into RETAIL_RAW.CUSTOMERS_FEED as target
using (
    select column1 as customer_id, column2 as tier
    from values (1, 'Standard'), (2, 'Silver')
) as batch on target.customer_id = batch.customer_id
when not matched then insert (customer_id, tier) values (batch.customer_id, batch.tier);

merge into RETAIL_RAW.ORDERS_FEED as target
using (
    select column1 as ingestion_id, column2 as order_id, column3 as customer_id,
        column4::timestamp_ntz as order_at, column5 as status_code
    from values
        ('baseline-order-101', 101, 1, '2025-01-06 10:00:00', ' C '),
        ('baseline-order-102', 102, 2, '2025-01-06 11:00:00', 'P'),
        ('baseline-order-103', 103, 1, '2025-01-06 12:00:00', 'P')
) as batch on target.ingestion_id = batch.ingestion_id
when not matched then insert (ingestion_id, order_id, order_version, customer_id, order_at, status_code)
values (batch.ingestion_id, batch.order_id, 1, batch.customer_id, batch.order_at, batch.status_code);

merge into RETAIL_RAW.ORDER_ITEMS_FEED as target
using (
    select column1 as item_id, column2 as order_id, column3 as quantity, column4 as unit_price
    from values (1, 101, 1, 70.00), (2, 101, 1, 30.00), (3, 102, 1, 80.00), (4, 103, 1, 50.00)
) as batch on target.item_id = batch.item_id
when not matched then insert (item_id, order_id, quantity, unit_price)
values (batch.item_id, batch.order_id, batch.quantity, batch.unit_price);

merge into RETAIL_RAW.PAYMENT_EVENTS_FEED as target
using (select 'baseline-payment-101' as ingestion_id) as batch on target.ingestion_id = batch.ingestion_id
when not matched then insert (ingestion_id, payment_event_id, order_id, event_type, event_at, amount)
values (batch.ingestion_id, 'PAY-101', 101, 'payment', '2025-01-06 10:00:00'::timestamp_ntz, 100.00);
