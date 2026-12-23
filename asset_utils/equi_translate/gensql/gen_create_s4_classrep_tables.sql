--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

.mode list
.header off
.output ./generated/create_s4_classrep_tables.sql

select 'create schema if not exists s4_classrep;' as sql_text;

with cte1_all_attributes as (
    select
        'equiclass_' || lower(t.class_name) as table_name,
        t.char_name as attribute_name,
        any_value(t.ddl_data_type) as sql_datatype,
    from asset_facts.s4_classlists.equi_classlist t
    group by all
    order by table_name
), cte2_attribute_decls as (
    select
        t.table_name,
        list(format('    "{}" {},', t.attribute_name, t.sql_datatype) order by t.attribute_name) as equi_characteristcs,
    from cte1_all_attributes t
    group by t.table_name
), cte3_ddl as (
    select
        concat_ws(e'\n', 

            format('create or replace table s4_classrep.{} (', t.table_name), 
            '    equipment_id varchar not null,',
            array_to_string(t.equi_characteristcs, e'\n'),
            '    primary key(equipment_id)',
            ');'
            ) as sql_text
    from cte2_attribute_decls t
    order by table_name
)
select sql_text from cte3_ddl;

.output
.mode duckbox
.header on


