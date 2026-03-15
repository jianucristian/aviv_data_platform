-- Custom schema macro: output models directly to the configured schema name
-- without the default dbt prefix (e.g. "stage" instead of "dbt_stage").

{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
