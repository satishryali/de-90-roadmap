{% macro audit_enabled() %}
    {{ return(var('enable_audit') and execute and flags.WHICH in ['run', 'build']) }}
{% endmacro %}

{% macro audit_relation() %}
    {{ return(api.Relation.create(database=target.database, schema=target.schema, identifier='RETAIL_DBT_AUDIT')) }}
{% endmacro %}

{% macro audit_statement(stage, node, status) %}
    merge into {{ audit_relation() }} as audit
    using (
        select '{{ invocation_id }}' as invocation_id, '{{ stage }}' as stage,
            '{{ node }}' as node, '{{ status }}' as status
    ) as event
        on audit.invocation_id = event.invocation_id and audit.stage = event.stage and audit.node = event.node
    when not matched then insert (invocation_id, stage, node, status, logged_at)
    values (event.invocation_id, event.stage, event.node, event.status, sysdate())
{% endmacro %}

{% macro audit_model(stage) %}
    {% if audit_enabled() %}
        {{ audit_statement(stage, model.unique_id, 'recorded') }}
    {% endif %}
{% endmacro %}

{% macro audit_invocation_start() %}
    {% if audit_enabled() %}
        {# Seed once to create the base schema before enabling the audit. #}
        {% do run_query('create table if not exists ' ~ audit_relation() ~
            ' (invocation_id varchar, stage varchar, node varchar, status varchar, logged_at timestamp_ntz)') %}
        {{ audit_statement('invocation_start', 'job', 'started') }}
    {% endif %}
{% endmacro %}

{% macro audit_invocation_end(results) %}
    {% if audit_enabled() %}
        {% for result in results %}
            {% do run_query(audit_statement('node_result', result.node.unique_id, result.status | string)) %}
        {% endfor %}
        {{ audit_statement('invocation_end', 'job', 'recorded') }}
    {% endif %}
{% endmacro %}

{% macro query_probe() %}
    {% if execute %}
        {% set result = run_query('select current_warehouse()') %}
        {% do log('query_probe ran during ' ~ flags.WHICH ~ ': ' ~ result.rows[0][0], info=true) %}
    {% endif %}
{% endmacro %}
