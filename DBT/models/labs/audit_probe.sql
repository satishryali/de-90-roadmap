{{ config(
    enabled=var('enable_labs'),
    materialized='table',
    pre_hook="{{ audit_model('model_start') }}",
    post_hook="{{ audit_model('model_materialized') }}"
) }}

select -1 as deliberately_bad_amount
