{%- macro GET_RUN_ARGS() -%} 
    {%- set pull_list = ['which','select','exclude','defer','vars'] -%}
    {%- set run_args = {} -%}
      {%- for k,v in invocation_args_dict.items() -%}
        {%- if k in pull_list -%}     
          {%- do run_args.update({k:v}) -%}
        {%- endif -%}
      {%- endfor -%}
    {{ run_args }}
{%- endmacro -%}
