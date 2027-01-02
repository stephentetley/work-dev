--
-- Copyright 2027 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


.bail on
load excel;

create or replace temporary macro is_varchar_field(colname varchar) as (
colname in (
    'equi_category', 
    'manufacturer',
    'model_number', 
    'manuf_part_number',
    'manuf_serial_number',
    'tech_ident_number',
    'user_status',
    'ai2_pli_number',
    'ai2_sai_number',
    'location_on_site',
    'grid_ref', 
    'solution_id',  
    'condition_grade',
    'condition_grade_reason'
));

create or replace temporary macro is_numeric_field(colname varchar) as (
colname in (
    'weight_kg',
    'position', 
    'easting',
    'northing'
));


create or replace temporary macro is_date_field(colname varchar) as (
colname in (
    'startup_date'
));


create or replace temporary macro set_subclause(colname varchar, newvalue varchar) as (
with cte1_common as (
    select base_macros.kebab_case(colname) as normed_colname,
), cte2_worker as (
    select
        case 
            when is_varchar_field(normed_colname) then format('{} = ''{}''', normed_colname, newvalue)
            when is_numeric_field(normed_colname) then format('{} = {}', normed_colname, newvalue)
            else null
        end as update1
    from cte1_common
)
select update1 from cte2_worker);


create or replace temporary table patch_masterdata_source as 
with cte1_raw as (
    select 
        $patch_xlsx as source_file,
        row_number() over () as source_row,
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $patch_xlsx, 
            sheet='Masterdata',
            all_varchar=true) as t
), cte2_workitems as (
    select
        t.source_file,
        t.source_row,
        t."Item" as item,
        t."Field" as masterdata_field,
        t."Value" as char_value,
    from cte1_raw t
    where t."Item" is not null
)
select * from cte2_workitems;

create or replace temporary table patch_attributes_source as 
with cte1_raw as (
    select 
        $patch_xlsx as source_file,
        row_number() over () as source_row,
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $patch_xlsx, 
            sheet='Attributes',
            all_varchar=true) as t
), cte2_workitems as (
    select
        t.source_file,
        t.source_row,
        t."Item" as item,
        t."Class Name" as class_name,
        t."Char Name" as char_name,
        t."Value" as char_value,
    from cte1_raw t
    where t."Item" is not null
)
select * from cte2_workitems;

.mode list
.header off
.output .asset_data/simple_repr_patch_equi_dml.sql

with cte1_listupdates as (
    select 
        t.item as temp_id,
        list(set_subclause(t.masterdata_field, t.char_value)) as updates,
    from patch_masterdata_source t
    where masterdata_field is not null
    group by temp_id
), cte2_dml as (
    select
        concat_ws(e'\n', 
            'update simple_repr.equi_masterdata', 
            format('set {}', array_to_string(t.updates, ', ')),
            format('where temp_id = ''{}'';', t.temp_id), 
            ''
            ) as sql_text
    from cte1_listupdates t
    order by t.temp_id
)
select sql_text from cte2_dml;

with cte1_dml as (
    select
        concat_ws(e'\n', 
            'update simple_repr.equi_attributes', 
            format('set attribute_value = ''{}''', t.char_value),
            format('where temp_id = ''{}''', t.item), 
            format('and class_name = ''{}''', t.class_name), 
            format('and attribute_name = ''{}''', t.char_name), 
            ''
            ) as sql_text
    from patch_attributes_source t
    where class_name is not null and char_name is not null
    order by t.item
)
select sql_text from cte1_dml;

.output
.mode duckbox
.header on

.print "Wrote .asset_data/simple_repr_patch_equi_dml.sql"


