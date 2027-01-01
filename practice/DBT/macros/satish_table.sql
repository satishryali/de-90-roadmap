{# dbt-formatter-ignore #}
{% materialization satish_table,adapter = 'snowflake' %}

    {% set target_relation = this.incorporate(type='table') %}
    
    {% call statement('main') %}

        create or replace table {{ target_relation }} as 
        {{ sql }}

    {% endcall %}

    {{ return({'relations': [target_relation]}) }}
    
{% endmaterialization %}
Okay 