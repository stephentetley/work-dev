
.mode list
.header off
.output create_ai2_classrep_tables.sql

select 'create schema if not exists ai2_classrep;' as sql_text;


with cte1_all_attributes as (
    select
        lower(t.class_derivation || '_' || t.class_table_name) as table_name,
        t.attribute_name,
        any_value(t.ddl_data_type) as sql_datatype,
    from asset_facts.ai2_equi_classlist t
    group by all
), cte2_attribute_decls as (
    select
        t.table_name,
        list(format('    "{}" {},', t.attribute_name, t.sql_datatype) order by t.attribute_name) as equi_characteristcs,
    from cte1_all_attributes t
    group by t.table_name
), cte3_ddl as (
    select
        concat_ws(e'\n', 

            format('create or replace table ai2_classrep.{} (', t.table_name), 
            '    ai2_reference varchar not null,',
            array_to_string(t.equi_characteristcs, e'\n'),
            '    primary key(ai2_reference)',
            ');'
            ) as sql_text
    from cte2_attribute_decls t
    order by table_name
)
select sql_text from cte3_ddl;

.output
.mode duckbox
.header on

