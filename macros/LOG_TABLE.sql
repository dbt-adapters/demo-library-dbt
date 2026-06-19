{% macro LOG_TABLE() %}

        {%- set create_log_table -%}
            CREATE TABLE IF NOT EXISTS snk_admin.job_execution_log(
                error_message string,
                project string,
                app string,
                start_time timestamp,
                end_time timestamp,
                user_name string,
                invocation_id string,
                invocation_args string
            ) 
            PARTITIONED BY (project, day(start_time))
            LOCATION 's3://snk-admin-{{ target.name }}/'
            TBLPROPERTIES ( 'table_type' ='ICEBERG', 'format'='parquet' );
            ;
        {%- endset -%}
                  
        
  {% if execute %}    
      {% do return(create_log_table) %}
  {% endif %} 
{% endmacro %}