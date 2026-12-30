--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create schema if not exists simple_repr;


create or replace view simple_repr.floc_create_masterdata as
select
    t.functional_location as "functional_location",
    t.floc_name as "description",
    try_cast(t.floc_category as varchar) as "funct_loc_cat",
    t.str_indicator as "str_indicator",
    null as "inactive",
    t.floc_type as "object_type",
    null as "authoriz_group",
    null as "gross_weight",
    null as "unit_of_weight",
    null as "inventory_no",
    null as "size_dimens",
    t.startup_date as "start_up_date",
    null as "acquisition_value",
    null as "currency",
    null as "acquistion_date",
    null as "manufacturer",
    null as "model_number",
    null as "manuf_part_no",
    null as "manuf_serial_no",
    null as "manuf_country",
    date_part('year', t.startup_date) as "construct_year",
    date_part('month', t.startup_date) as "construct_mth",
    try_cast(t.maint_plant as varchar) as "maint_plant",
    null as "location",
    null as "room",
    t.plant_section as "plant_section",
    null as "work_center",
    null as "abc_indic",
    null as "sort_field",
    null as "business_area",
    null as "asset",
    null as "sub_number",
    try_cast(t.cost_center as varchar) as "cost_center",
    null as "wbs_element",
    null as "standg_order",
    null as "settlement_order",
    null as "planning_plant",
    null as "planner_group",
    t.main_work_center as "main_work_ctr",
    null as "plnt_work_center",
    null as "catalog_profile",
    null as "sup_funct_loc",
    t.position as "position",
    null as "ref_location",
    t.installation_allowed as "installation_allowed",
    null as "single_inst",
    null as "construction_type",
    'ZFLOCST' as "status_profile",
    t.user_status as "user_status",
    t.user_status as "status_of_an_object",
    null as "status_without_stsno",
    null as "begin_guarantee_c",
    null as "warranty_end_c",
    null as "master_warranty_c",
    null as "inherit_warranty_c",
    null as "pass_on_warranty_c",
    null as "begin_guarantee_v",
    null as "warranty_end_v",
    null as "master_warranty_v",
    null as "inherit_warranty_v",
    null as "pass_on_warranty_v",
    null as "sales_org",
    null as "distr_channel",
    null as "division",
    null as "sales_office",
    null as "sales_group",
from simple_repr.floc_masterdata t
order by t.functional_location;

    
create or replace view simple_repr.floc_create_attributes as
with cte1_unions as (
    (
        -- SOLUTION_ID
        select
            t.functional_location as functional_location,
            'SOLUTION_ID' as class,
            'SOLUTION_ID' as characteristics,
            t.solution_id as char_value,
        from simple_repr.floc_masterdata t
        where t.solution_id is not null
    )
    union
    (
        -- EASTING
        select
            t.functional_location as functional_location,
            'EAST_NORTH' as class,
            'EASTING' as characteristics,
            try_cast(coalesce(t.easting, base_macros.get_east_north(t.grid_ref).easting) as varchar) as char_value
        from simple_repr.floc_masterdata t
        where t.easting is not null or t.grid_ref is not null
    )
    union
    (
        -- NORTHING
        select
            t.functional_location as functional_location,
            'EAST_NORTH' as class,
            'NORTHING' as characteristics,
            try_cast(coalesce(t.northing, base_macros.get_east_north(t.grid_ref).northing) as varchar) as char_value
        from simple_repr.floc_masterdata t
        where t.northing is not null or t.grid_ref is not null
    )
    union 
    (
        -- AI2_AIB_REFERENCE (sai)
        -- Generate a blank if null
        select
            t.functional_location as functional_location,
            'AIB_REFERENCE' as class,
            'AI2_AIB_REFERENCE' as characteristics,
            t.ai2_sai_number as char_value,
        from simple_repr.floc_masterdata t
    )
    union
    (
        -- SYSTEM_TYPE
        select
            t.functional_location as functional_location,
            t.level5_system_class as class,
            'SYSTEM_TYPE' as characteristics,
            t.level5_system_name as char_value,
        from simple_repr.floc_masterdata t
        where t.level5_system_class is not null
    )
)
select * from cte1_unions
order by class, functional_location, characteristics;