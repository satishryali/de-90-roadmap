with payloads as (
    select distinct payment_event_id, order_id, event_type, event_at, amount
    from {{ source('raw', 'payment_events') }}
)

select payment_event_id
from payloads
group by payment_event_id
having count(*) > 1
