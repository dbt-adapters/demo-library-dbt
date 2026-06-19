{% macro LOG_END() %}
        {%- set insert_query -%}
            INSERT INTO snk_admin.job_execution_log
            (
            domain_name,
            dag_name,
            start_time,
            end_time,  
            error_message,
            user_name,
            invocation_id,
            invocation_args    
            )        
            SELECT  
                project as domain_name,
                '{{ var("job_name", "missing_dag_name" ) }}',
                start_time,
                end_time,
                error_message,
                user_name,
                invocation_id,
                invocation_args
            FROM  job_execution_log_{{ invocation_id | replace("-", "") }}_{{ run_started_at.strftime("%Y%m%d%H%M%S") }}
        {%- endset -%}
  {% if execute and var("job_name", none) is not none %}
        {% do return(insert_query) %}
  {% endif %} 
{% endmacro %}