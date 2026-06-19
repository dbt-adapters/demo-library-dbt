{% macro LOG_UPDATE(results) %}
        {% set errors = {} %}
        {% for res in results -%}
          {% if res.status not in ("pass","success") %}     
            {% set errorLine -%}
                {{ res.status }}: {{ res.message }}
            {%- endset %}
            {% do errors.update({res.node.unique_id:errorLine}) %}
          {% endif %}
        {% endfor %}

        {% if errors|length > 0 %}
          {% set runtime_details = tojson(errors) %}
        {% endif %}

        {%- set load_execution_log -%}
            update  job_execution_log_{{ invocation_id | replace("-", "") }}_{{ run_started_at.strftime("%Y%m%d%H%M%S") }}
            set     error_message = nullif('{{ runtime_details | as_text | replace("'", "''") }}','')
                    , end_time =  localtimestamp
            where   project = '{{ project_name }}'
            and     invocation_id = '{{ invocation_id }}'
        {%- endset -%}
  {% if execute %}  
        {% do return(load_execution_log) %}
  {% endif %} 
{% endmacro %}