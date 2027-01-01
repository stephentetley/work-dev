--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

-- Preliminary: 
-- A SimpleEqui masterdata table (e.g parquet file) is attached at `masterdata_worklist`
--

-- 'Equi Name too long'
insert into simple_repr.checker_results by name
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Equi Name too long' as check_name,
    format('Equi Name "{}" is too long at {} characters', t.equi_name, length(t.equi_name)) as message,
from simple_repr.equi_masterdata t
where length(t.equi_name) > 40;

-- 'Location on Site too long'
insert into simple_repr.checker_results by name
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Location on Site too long' as check_name,
    format('Location on Site "{}" is too long at {} characters', t.location_on_site, length(t.location_on_site)) as message,
from simple_repr.equi_masterdata t
where length(t.location_on_site) > 30;

-- 'Bad Manuf Model combination'
insert into simple_repr.checker_results by name
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Bad Manuf-Model Combination' as check_name,
    format('Invalid manfacturer "{}" model "{}" combination', t.manufacturer, t.model_number) as message,
from simple_repr.equi_masterdata t
anti join asset_facts.ztables.manuf_model_number t1 on (t1.manufacturer == t.manufacturer and t1.model == t.model_number);

-- 'Bad Objtype Manuf Combination'
insert into simple_repr.checker_results by name
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Bad Objtype-Manuf Combination' as check_name,
    format('No ztable rule for "{}" manufacturer "{}" combination', coalesce(t.equi_type, 'null'), coalesce(t.manufacturer, 'null')) as message,
from simple_repr.equi_masterdata t
anti join asset_facts.ztables.equi_object_type_manuf t1 on (t1.object_type == t.equi_type and t1.manufacturer == t.manufacturer);

-- 'Unrecognized Equi Type'
insert into simple_repr.checker_results by name
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Unrecognized Equi Type' as check_name,
    format('Unrecognized Equi type "{}"', t.equi_type) as message,
from simple_repr.equi_masterdata t
anti join asset_facts.ztables.equi_object_type_hierarchy t1 
    on (t1.object_type_1 == t.equi_type);

-- 'Super-Sub Equi Type Error'
-- Only checks when parent equi in the worklist!
insert into simple_repr.checker_results by name
with cte1_add_parent_type as (
    select 
        t.*,
        t1.equi_type as parent_type,
    from simple_repr.equi_masterdata t
    join simple_repr.equi_masterdata t1 on t1.temp_id = t.super_equi_id
)
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Super-Sub Equi Type Error' as check_name,
    format('Equi type "{}" cannot be a child of the super-equi type "{}"', t.equi_type, t.parent_type) as message,
from cte1_add_parent_type t
anti join asset_facts.ztables.equi_object_type_hierarchy t1 
    on (t1.object_type_1 == t.equi_type and t1.object_type == t.parent_type);

-- 'Missing Mandatory Data'
create or replace temporary macro equi_missing_mandatory(colname varchar, longname varchar) as table 
select 
    source_file,
    source_row, 
    temp_id,
    longname as missing1, 
from simple_repr.equi_masterdata
where columns(colname) is null;



-- 'Missing Mandatory Data'
insert into simple_repr.checker_results by name
with cte1_missing1 as (
    select * from equi_missing_mandatory('temp_id', 'Temp ID')
    union by name
    select * from equi_missing_mandatory('equi_name', 'Equi Name')
    union by name
    select * from equi_missing_mandatory('category', 'Category')
    union by name
    select * from equi_missing_mandatory('functional_location', 'Functional Location')
    union by name
    select * from equi_missing_mandatory('equi_type', 'Equi Type')
    union by name
    select * from equi_missing_mandatory('equi_class', 'Equi Class')
    union by name
    select * from equi_missing_mandatory('startup_date', 'Startup Date')
    union by name
    select * from equi_missing_mandatory('manufacturer', 'Manufacturer')
    union by name
    select * from equi_missing_mandatory('model_number', 'Model Number')
    union by name
    select * from equi_missing_mandatory('manuf_serial_number', 'Manuf Serial Number')
    union by name
    select * from equi_missing_mandatory('user_status', 'User Status')
), cte2_grouped as (
    select
        t.source_file,
        t.source_row, 
        t.temp_id,
        string_agg(t.missing1, ', ' order by t.missing1 desc) as missing,
    from cte1_missing1 t
    group by all
)
select 
    t.source_file,
    t.source_row,
    'equi'::checker_source as source_type, 
    'error'::checker_severity as severity, 
    t.temp_id as floc_or_temp_id,
    'Missing Mandatory Data' as check_name,
    format('Equi "{}" is missing the mandatory data {}', t.temp_id, t.missing) as message,
from cte2_grouped t;

