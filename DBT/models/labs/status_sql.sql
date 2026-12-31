{{ config(enabled=var('enable_labs'), materialized=var('status_sql_materialization', 'view')) }}

select ingestion_id, {{ normalize_status('status_code') }} as status_code
from {{ source('raw', 'orders') }}
