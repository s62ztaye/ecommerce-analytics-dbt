{# Convert integer cents to euros, rounded to 2 decimals. #}
{% macro cents_to_euros(column) %}
    round({{ column }} / 100.0, 2)
{% endmacro %}

{# Division that returns NULL instead of erroring on a zero denominator. #}
{% macro safe_divide(numerator, denominator) %}
    case when {{ denominator }} = 0 then null
         else {{ numerator }} * 1.0 / {{ denominator }} end
{% endmacro %}

{# Deterministic surrogate key from one or more columns. #}
{% macro surrogate_key(columns) %}
    md5(concat_ws('-', {% for c in columns %}cast({{ c }} as varchar){% if not loop.last %}, {% endif %}{% endfor %}))
{% endmacro %}
