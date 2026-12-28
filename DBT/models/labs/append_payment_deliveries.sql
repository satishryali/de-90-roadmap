{{ config(enabled=var('enable_labs'), materialized='incremental', incremental_strategy='append') }}

-- Intentionally reads the entire feed to demonstrate that append does not deduplicate a replay.
select payment_event_id, event_at, amount
from {{ ref('stg_payment_events') }}
