--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create schema if not exists equi_translate;



create or replace table equi_translate.worklist (
    source_file varchar,
    source_row bigint,
    ai2_pli_number varchar not null,
    temp_id varchar,
    s4_equi_name varchar,
    category varchar,
    equi_class varchar,
    functional_location varchar,
    super_equi_id varchar,
    position varchar,
    solution_id varchar,
    tank_shape varchar,
    primary key (ai2_pli_number)
);

create or replace table equi_translate.ai2_masterdata_answers (
    ai2_pli_number varchar not null,
    asset_status varchar,
    asset_type varchar,
    manufacturer_name varchar,
    model_name varchar,
    grid_ref varchar,
    installed_from_date date,
    primary key (ai2_pli_number)
);


-- No primary key
create or replace table equi_translate.ai2_attributes_answers (
    ai2_pli_number varchar not null,
    equipment_type varchar, 
    attribute_name varchar,
    attribute_value varchar,
);

create or replace table equi_translate.shape_dimensions_table (
    ai2_pli_number varchar not null,
    comp_capacity_nominal_m3 decimal(18, 3), 
    comp_capacity_usable_m3 decimal(18, 3),
    comp_depth_nominal_m decimal(18, 3),
    comp_depth_usable_m decimal(18, 3),
    comp_length_or_dia_m decimal(18, 3),
    comp_surface_area_m2 decimal(18, 3),
    comp_width_m decimal(18, 3),
    unit_capacity_m3 decimal(18, 3), 
    unit_center_depth_m decimal(18, 3),
    unit_diameter_m decimal(18, 3),
    unit_length_m decimal(18, 3),
    unit_side_depth_m decimal(18, 3),
    unit_side_depth_max_m decimal(18, 3),
    unit_side_depth_min_m decimal(18, 3),
    unit_surface_area_m2 decimal(18, 3),
    unit_width_m decimal(18, 3),
    primary key(ai2_pli_number)
);


create or replace view equi_translate.vw_shape_refined_dimensions as
select 
    ai2_pli_number,
    coalesce(unit_capacity_m3, comp_capacity_usable_m3, comp_capacity_nominal_m3) as capacity_m3, 
    base_macros.convert_to_millimetres('M', coalesce(unit_diameter_m, comp_length_or_dia_m)) as diameter_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_length_m, comp_length_or_dia_m)) as length_mm,
    coalesce(unit_surface_area_m2, comp_surface_area_m2) as surface_area_m2,
    base_macros.convert_to_millimetres('M', coalesce(unit_width_m, comp_width_m)) as width_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_center_depth_m, unit_side_depth_m, unit_side_depth_max_m, unit_side_depth_min_m, comp_depth_usable_m, comp_depth_nominal_m)) as depth_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_center_depth_m, comp_depth_usable_m, comp_depth_nominal_m)) as center_depth_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_side_depth_m, unit_side_depth_max_m, unit_side_depth_min_m, comp_depth_usable_m, comp_depth_nominal_m)) as side_depth_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_side_depth_max_m, comp_depth_nominal_m)) as side_depth_max_mm,
    base_macros.convert_to_millimetres('M', coalesce(unit_side_depth_min_m, comp_depth_usable_m)) as side_depth_min_mm,
from equi_translate.shape_dimensions_table;

