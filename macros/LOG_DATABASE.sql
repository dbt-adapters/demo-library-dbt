{% macro LOG_DATABASE() %}
        {%- set create_log_db -%}
            CREATE DATABASE IF NOT EXISTS snk_admin;
        {%- endset -%}                  
        
  {% if execute %}    
      {% do return(create_log_db) %}
  {% endif %} 
{% endmacro %}