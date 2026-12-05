{% macro to_int(column) -%}
    try_cast(try_cast({{ column }} as decimal(12, 2)) as int)
{%- endmacro %}
