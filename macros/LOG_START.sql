{% macro LOG_START() %}

        {%- set create_table -%}          
            CREATE TABLE job_execution_log_{{ invocation_id | replace("-", "") }}_{{ run_started_at.strftime("%Y%m%d%H%M%S") }}
            WITH (
                    table_type = 'ICEBERG',
                    is_external = False,                     
                    location = '{{ target.s3_data_dir }}athena-query-results/tables/job_execution_log/{{ invocation_id | replace("-", "") }}_{{ run_started_at.strftime("%Y%m%d%H%M%S") }}/'
            )
            AS 
            SELECT  CAST(NULL AS varchar) AS error_message
                    , '{{ project_name }}' AS project
                    , 'dbt-core' AS app
                    , CAST('{{ run_started_at.astimezone(modules.pytz.timezone("America/New_York")) }}' AS timestamp(6)) AS start_time
                    , CAST(NULL AS timestamp(6)) AS end_time
                    , current_user AS user_name
                    , '{{ invocation_id }}' AS invocation_id
                    , '{{ GET_RUN_ARGS() | as_text | replace("'", "''") }}' AS invocation_args
        {%- endset -%}
                  
  {% if execute %}    
      {% do return(create_table) %}
  {% endif %} 
{% endmacro %}