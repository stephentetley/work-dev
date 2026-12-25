--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create or replace macro column_expression(sqltype varchar, columnname varchar) as (
case 
    when sqltype = 'varchar' then format('"{}"', columnname)
    when sqltype = 'integer' then format('"{}"::varchar as "{}"', columnname, columnname)
    when sqltype like 'decimal%' then format('"{}"::varchar as "{}"', columnname, columnname)
    when sqltype = 'date' then format('strftime("{}", ''%d.%m.%Y'') as "{}"', columnname, columnname)
end);

.mode list
.header off
.output ./generated/translate_s4_to_simple_attribs.sql


with cte1_all_attributes as (
    select
        t.class_name,
        'equiclass_' || lower(t.class_name) as table_name,
        t.char_name as attribute_name,
        t.ddl_data_type as sql_datatype,
    from asset_facts.s4_classlists.equi_classlist t
    order by table_name
), cte2_attribute_columns as (
    select
        t.class_name,
        t.table_name,
        list('        ' || column_expression(t.sql_datatype, t.attribute_name) order by t.attribute_name) as on_list
    from cte1_all_attributes t
    group by all
), cte3_ddl as (
    select
        concat_ws(e'\n', 
            format('-- {}', upper(t.class_name)),
            'insert into simple_equi.attribute_values by name',
            'with cte1_unpivot as (',
            format('    unpivot s4_classrep.{}', t.table_name), 
            '    on', 
            array_to_string(t.on_list, e',\n'),
            '    into',
            '        name attribute_name',
            '        value attribute_value',
            '), cte2_add_class as (',
            '    select',
            '        t1.source_file,',
            '        t1.source_row,',
            '        t.equipment_id as temp_id,',
            format('        ''{}'' as class_name,', t.class_name),
            '        t.attribute_name,',
            '        t.attribute_value,',
            '    from cte1_unpivot t',
            '    join equi_translate.worklist t1 on t1.temp_id = t.equipment_id'
            ')',
            'select * from cte2_add_class;',
            e'\n'
        ) as sql_text
    from cte2_attribute_columns t
    order by table_name
)
select sql_text from cte3_ddl;

.output
.mode duckbox
.header on

