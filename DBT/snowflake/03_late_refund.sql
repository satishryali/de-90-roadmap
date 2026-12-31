-- Two deliveries of the same refund. Replay this file to confirm ingestion is idempotent.
use database DBT_LAB;

merge into RETAIL_RAW.PAYMENT_EVENTS_FEED as target
using (
    select column1 as ingestion_id
    from values ('late-refund-101-delivery-1'), ('late-refund-101-delivery-2')
) as batch on target.ingestion_id = batch.ingestion_id
when not matched then insert (ingestion_id, payment_event_id, order_id, event_type, event_at, amount)
values (batch.ingestion_id, 'REF-101', 101, 'refund', '2025-01-07 14:00:00'::timestamp_ntz, 30.00);

-- The highest business version wins, regardless of the ordering of deliveries.
merge into RETAIL_RAW.ORDERS_FEED as target
using (
    select column1 as ingestion_id, column2 as order_version, column3 as status_code
    from values ('version-3-order-101', 3, 'R'), ('version-2-order-101', 2, 'C')
) as batch on target.ingestion_id = batch.ingestion_id
when not matched then insert (ingestion_id, order_id, order_version, customer_id, order_at, status_code)
values (batch.ingestion_id, 101, batch.order_version, 1, '2025-01-06 10:00:00'::timestamp_ntz, batch.status_code);
