{% materialization lab_transient_refresh, adapter='snowflake' %}
    {% set relation = this.incorporate(type='table') %}
    {# This lab strategy owns only a disposable table. Restore a previous version separately. #}
    {% call statement('main') %}
        create or replace transient table {{ relation }} copy grants as
        {{ sql }}
    {% endcall %}
    {{ return({'relations': [relation]}) }}
{% endmaterialization %}
