{{ config(
    enabled=var('enable_labs'),
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='payment_event_id',
    incremental_predicates=["DBT_INTERNAL_DEST.event_at >= dateadd(day, -7, current_date())"]
) }}

-- Deliberately unsafe: the merge cannot match a replay against an older target row.
select payment_event_id, event_at, amount, loaded_at
from {{ ref('stg_payment_events') }}
{% if is_incremental() %}
where loaded_at >= {{ ingestion_watermark(this) }}
{% endif %}
qualify row_number() over (
    partition by payment_event_id
    order by loaded_at desc, ingestion_id desc
) = 1
