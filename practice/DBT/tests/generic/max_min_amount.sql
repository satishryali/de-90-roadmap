{# dbt-formatter-ignore #}
{% test min_max_amount(model, min_amount, max_amount,column_name) %}

    select * from {{ model }} where 
    {{ column_name }} < {{ min_amount }}
     or {{ column_name }} > {{ max_amount }}
    
{% endtest %}