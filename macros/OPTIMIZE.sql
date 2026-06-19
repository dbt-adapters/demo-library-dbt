{% macro OPTIMIZE(results) %}
  
  {% for res in results %}
    {# Make sure to get only iceberg tables which have added/modified records #}
    {% if res.status in ('pass', 'success') %}
        {% set run = False %}
        {% if 'rows_affected' in res.adapter_response and res.adapter_response.rows_affected < 1 %}
          {% set run = False %}
        {% elif res.node.unrendered_config.table_type == 'iceberg' %}
          {% set run = True %}
        {% endif %}
        {% set optimize_sql = 'OPTIMIZE ' ~ res.node.relation_name ~ ' REWRITE DATA USING BIN_PACK' %}
        {% if execute and run %}
          {{ log('Running optimize for: ' ~ res.node.relation_name, info=True) }}

           {% if adapter.run_operation_with_potential_multiple_runs %}
             {# 1.8.4 version and greater #}
             {% do adapter.run_operation_with_potential_multiple_runs(optimize_sql, "OPTIMIZE") %}
           {% else %}
             {# 1.8.3 version and lower #}
             {% do adapter.run_optimize_with_partition_limit_catching(optimize_sql) %}
           {% endif %}

        {% elif run %}
          {{ log('Dry run: ' ~ optimize_sql, info=True) }}
        {% endif %}
    {% endif %}
  {% endfor %}
{% endmacro %}
