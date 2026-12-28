{% macro retail_release_relation(release_id) %}
    {% if target.name != 'prod' %}
        {% do exceptions.raise_compiler_error('Publication is only allowed on the simulated prod target.') %}
    {% endif %}
    {% if not modules.re.fullmatch('[A-Za-z0-9_]{1,80}', release_id | string) %}
        {% do exceptions.raise_compiler_error('Use a release ID of 1–80 ASCII letters, digits, and underscores.') %}
    {% endif %}
    {{ return(api.Relation.create(
        database=target.database, schema='RETAIL_RELEASES', identifier='SALES_' ~ (release_id | upper)
    )) }}
{% endmacro %}

{% macro replace_finance_view(release) %}
    {% set published = api.Relation.create(
        database=target.database, schema='RETAIL_PUBLISHED', identifier='DAILY_NET_SALES'
    ) %}
    {% set publish_sql %}
        create or replace secure view {{ published }} copy grants as
        select sales_date, gross_payments, refunds, net_sales, event_count
        from {{ release }}
    {% endset %}
    {% do run_query(publish_sql) %}
    {% do log('Finance now reads ' ~ release, info=true) %}
{% endmacro %}

{% macro publish_daily_sales(release_id) %}
    {% set release = retail_release_relation(release_id) %}
    {% set candidate = ref('daily_net_sales', version=2) %}
    {% set freeze_sql %}
        create table {{ release }} as
        select sales_date, gross_payments, refunds, net_sales, event_count
        from {{ candidate }}
    {% endset %}
    {# Reusing a release ID fails rather than overwriting a previously published snapshot. #}
    {% do run_query(freeze_sql) %}
    {% do replace_finance_view(release) %}
{% endmacro %}

{% macro restore_daily_sales(release_id) %}
    {% set release = retail_release_relation(release_id) %}
    {% do replace_finance_view(release) %}
{% endmacro %}
