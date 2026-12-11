-- macros/cents_to_dollars.sql
{% macro cents_to_dollars(column_name, decimal_places=2) %}
    ROUND(CAST({{ column_name }} AS NUMBER(12, 2)) / 100, {{ decimal_places }})
{% endmacro %}