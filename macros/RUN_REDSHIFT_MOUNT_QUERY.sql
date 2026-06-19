{% macro GET_REDSHIFT_MOUNT_QUERY(schema_name) -%}
    {%- set dev_account_id = var('dev_aws_account_id') -%}
    {%- set prod_account_id = var('prod_aws_account_id') -%}
    {%- set redshift_mount = var('redshift_mount', {}) -%}

    {%- set rs_role = redshift_mount.get('rs_iam_role', '') -%}
    {%- set spark_role = redshift_mount.get('snk_iam_role', '') -%}

    {%- set account_id = dev_account_id -%}
    {%- if target.name == 'prod' -%}
        {%- set account_id = prod_account_id -%}
    {%- endif -%}

    {%- set iam_roles = [
        "arn:aws:iam::" ~ account_id ~ ":role/" ~ rs_role,
        "arn:aws:iam::" ~ account_id ~ ":role/" ~ spark_role
    ] -%}

CREATE EXTERNAL SCHEMA IF NOT EXISTS  {{ schema_name }}
FROM DATA CATALOG DATABASE ''{{ schema_name }}''
IAM_ROLE ''{{ iam_roles | join(",") }}''
REGION ''us-east-1'';
{%- endmacro %}


{% macro GET_REDSHIFT_EXEC_QUERY(data_source_name, query) %}
  SELECT  *
  FROM    TABLE({{data_source_name}}.system.query('
                select ''success'' as status;
                {{query}}
          '))
{% endmacro %}

{% macro RUN_REDSHIFT_MOUNT_QUERY(schemas, data_source_name, usergroups) %}

  {%- set mount_query -%}
    {% for schema in schemas %}
          {{ GET_REDSHIFT_MOUNT_QUERY(schema) }}
          {% for usergroup in usergroups %}
              GRANT USAGE ON SCHEMA {{ schema }} TO {{ usergroup }};
          {% endfor %}
    {% endfor %}
  {%- endset -%}

  {%- set query -%}
    {{ GET_REDSHIFT_EXEC_QUERY(data_source_name, mount_query) }}
  {%- endset -%}

  {% if execute %}  
        {% do return(query) %}
  {% endif %} 

{% endmacro %}