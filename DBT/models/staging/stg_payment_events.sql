select
    ingestion_id,
    payment_event_id,
    order_id,
    event_type,
    event_at,
    amount,
    loaded_at
from {{ source('raw', 'payment_events') }}
