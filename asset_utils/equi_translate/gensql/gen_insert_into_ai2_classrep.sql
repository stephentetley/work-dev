--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create or replace macro convert_string_proc(fieldname varchar, sqltype varchar) as (
case 
    when sqltype = 'datetime'     then format('        try(strptime("{}", ''%b %d %Y'')) as "{}"', fieldname, fieldname)
    else format('        cast("{}" as {}) as "{}"', fieldname, sqltype, fieldname)
end);


.mode list
.header off
.output ./generated/insert_into_ai2_classrep.sql

with cte1_all_attributes as (
    select
        lower(t.class_derivation || '_' || t.class_table_name) as table_name,
        t.attribute_name,
        t.class_description,
        t.ddl_data_type as sql_datatype,
    from asset_facts.ai2_classlists.equi_classlist t
), cte2_attribute_groups as (
    select
        t.table_name,
        t.class_description,
        list(t.attribute_name) as all_attributes,
        list(row(t.attribute_name, t.sql_datatype)) filter (where t.sql_datatype != 'varchar') as cast_attributes,
    from cte1_all_attributes t
    group by t.table_name, t.class_description,
), cte3_attribute_string_fragments as (
    select
        t.table_name,
        t.class_description,
        list_transform(t.all_attributes, lambda r: format('"{}"', r)).array_to_string( ', ') as attributes_list,
        list_transform(t.cast_attributes, lambda r: convert_string_proc(r[1], r[2])).array_to_string(E',\n') as attribute_casts, 
    from cte2_attribute_groups t
), cte3_dml as (
    select
        concat_ws(e'\n', 
            format('insert into ai2_classrep.{} by name', t.table_name), 
            'with cte1_pivoted as (',
            format('    pivot (select * from equi_translate.ai2_attributes_answers where equipment_type = ''{}'')', t.class_description),
            format('    on attribute_name in ({})', t.attributes_list),
            '    using first(attribute_value)',
            ')',
            'select *',
            '    exclude(equipment_type)',
            if(t.attribute_casts='', '', format(E'    replace(\n{}\n)', t.attribute_casts)),
            'from cte1_pivoted;'
            ) as sql_text
    from cte3_attribute_string_fragments t
    order by table_name
)
select sql_text from cte3_dml;


.output
.mode duckbox
.header on
