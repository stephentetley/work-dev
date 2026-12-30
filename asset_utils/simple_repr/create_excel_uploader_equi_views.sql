--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

create schema if not exists simple_repr;


create or replace view simple_repr.equi_create_masterdata as
select
    t.temp_id as "equipment",
    t.equi_category as "equip_category",
    t.equi_name as "description",
    null as "valid_from",
    null as "inactive",
    t.equi_type as "object_type",
    null as "authoriz_group", 
    t.weight_kg as "gross_weight",
    if(t.weight_kg is not null, 'KG', null) as "unit_of_weight",
    null as "inventory_no",
    null as "size_dimens",
    t.startup_date as "start_up_date",
    null as "acquistn_value",
    null as "currency",
    null as "acquistion_date",
    t.manufacturer as "manufacturer",
    t.model_number as "model_number",
    t.manuf_part_number as "manuf_part_no",
    t.manuf_serial_number as "manuf_serial_no",
    null as "manuf_country",
    date_part('year', t.startup_date) as "construct_year",
    date_part('month', t.startup_date) as "construct_mth",
    null as "maint_plant",
    null as "plant_section",
    null as "location",
    null as "room",
    null as "abc_indic",
    null as "work_center",
    null as "sort_field",
    null as "business_area",
    null as "asset",
    null as "sub_number",
    null as "cost_center",
    null as "wbs_element",
    null as "standg_order",
    null as "settlement_order",
    null as "planning_plant",
    null as "planner_group",
    null as "main_work_ctr",
    null as "plnt_work_center",
    t1.cat_prof as "catalog_profile",
    t.functional_location as "functional_loc",
    t.super_equi_id as "superord_equip",
    t.position as "position",
    t.tech_ident_number as "tech_ident_no",
    null as "construction_type_ma",
    null as "material",
    null as "material_serial_numb",
    null as "config_material",
    'ZEQUIPST' as "status_profile",
    t.user_status as "status_of_an_object",
    t.user_status as "status_without_stsno",
    null as "sales_org",
    null as "distr_channel",
    null as "division",
    null as "sales_office",
    null as "sales_group",
    null as "license_no",
    null as "begin_guarantee_c",
    null as "warranty_end_c",
    null as "master_warranty_c",
    null as "inherit_warranty_c",
    null as "pass_on_warrnty_c",
    null as "begin_guarantee_v",
    null as "warranty_end_v",
    null as "master_warranty_v",
    null as "inherit_warranty_v",
    null as "pass_on_warr_v",
    null as "vendor",
    null as "customer",
    null as "end_customer",
    null as "cur_customer",
    null as "operator",
    null as "delivery_date",
from simple_repr.equi_masterdata t
left join asset_facts.catalog_profile t1 on t1.cat_prof = t.equi_class
order by t.temp_id;

    
create or replace view simple_repr.floc_create_attributes as
with cte1_unions as (
    (
        -- SOLUTION_ID
        select
            t.temp_id as equipment,
            'SOLUTION_ID' as class,
            'SOLUTION_ID' as characteristics,
            t.solution_id as char_value,
        from simple_repr.equi_masterdata t
        where t.solution_id is not null
    )
    union 
    (
        -- LOCATION_ON_SITE
        select
            t.temp_id as equipment,
            t.equi_class as class,
            'LOCATION_ON_SITE' as characteristics,
            t.location_on_site as char_value,
        from simple_repr.equi_masterdata t
    )
    union 
    (
        -- EASTING
        select
            t.temp_id as equipment,
            'EAST_NORTH' as class,
            'EASTING' as characteristics,
            try_cast(coalesce(t.easting, base_macros.get_east_north(t.grid_ref).easting) as varchar) as char_value
        from simple_repr.equi_masterdata t
        where t.easting is not null or t.grid_ref is not null;
    )
    union 
    (
        -- NORTHING
        select
            t.temp_id as equipment,
            'EAST_NORTH' as class,
            'NORTHING' as characteristics,
            try_cast(coalesce(t.northing, base_macros.get_east_north(t.grid_ref).northing) as varchar) as char_value
        from simple_repr.equi_masterdata t
        where t.northing is not null or t.grid_ref is not null
    )
    union 
    (
        -- AI2_AIB_REFERENCE (pli)
        select
            t.temp_id as equipment,
            'AIB_REFERENCE' as class,
            'AI2_AIB_REFERENCE' as characteristics,
            t.ai2_pli_number as char_value,
        from simple_repr.equi_masterdata t
        where t.ai2_pli_number is not null
    )
    union 
    (
        -- AI2_AIB_REFERENCE (sai)
        select
            t.temp_id as equipment,
            'AIB_REFERENCE' as class,
            'AI2_AIB_REFERENCE' as characteristics,
            t.ai2_sai_number as char_value,
        from simple_repr.equi_masterdata t
        where t.ai2_sai_number is not null
    )
    union 
    (
        -- CONDITION_GRADE
        select
            t.temp_id as equipment,
            'ASSET_CONDITION' as class,
            'CONDITION_GRADE' as characteristics,
            t.condition_grade as char_value,
        from simple_repr.equi_masterdata t
        where t.condition_grade is not null
    )
    union 
    (
        -- CONDITION_GRADE_REASON
        select
            t.temp_id as equipment,
            'ASSET_CONDITION' as class,
            'CONDITION_GRADE_REASON' as characteristics,
            t.condition_grade_reason as char_value,
        from simple_repr.equi_masterdata t
        where t.condition_grade_reason is not null
    )
    union 
    (
        -- SURVEY_YEAR
        select
            t.temp_id as equipment,
            'ASSET_CONDITION' as class,
            'SURVEY_DATE' as characteristics,
            format('{:4d}', t.survey_year) as char_value,
        from simple_repr.equi_masterdata t
        where t.survey_year is not null
    )
    union 
    (
        -- SimpleRepr.EquiAttributes
        select
            t.temp_id as equipment,
            t.class_name as class,
            t.attribute_name as characteristics,
            t.attribute_value as char_value
        from simple_repr.equi_attributes t
        where t.attribute_value is not null
        order by t.temp_id, t.class_name, t.attribute_name
    )
)
select * from cte1_unions
order by class, functional_location, characteristics;

