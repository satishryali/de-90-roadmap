{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='payment_event_id',
    on_schema_change='fail'
) }}

{% set backfill_start = var('backfill_start', none) %}
{% set backfill_end = var('backfill_end', none) %}
{% if (backfill_start is none) != (backfill_end is none) %}
    {% do exceptions.raise_compiler_error('Set both backfill_start and backfill_end.') %}
{% endif %}

select
    payment_event_id,
    order_id,
    event_type,
    event_at,
    event_at::date as sales_date,
    iff(event_type = 'payment', amount, 0)::number(18, 2) as gross_payment,
    iff(event_type = 'refund', amount, 0)::number(18, 2) as refund_amount,
    (gross_payment - refund_amount)::number(18, 2) as net_sales,
    loaded_at
from {{ ref('stg_payment_events') }}
{% if is_incremental() %}
where loaded_at >= {{ ingestion_watermark(this) }}
    {% if backfill_start is not none %}
    or (
        event_at::date >= to_date('{{ backfill_start | string | replace("'", "''") }}')
        and event_at::date < to_date('{{ backfill_end | string | replace("'", "''") }}')
    )
    {% endif %}
{% endif %}
qualify row_number() over (
    partition by payment_event_id
    order by loaded_at desc, ingestion_id desc
) = 1
