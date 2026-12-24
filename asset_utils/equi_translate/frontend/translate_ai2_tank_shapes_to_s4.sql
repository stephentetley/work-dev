--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


insert into equi_translate.shape_dimensions_table by name
with cte1_pivoted as (
    pivot (select * from equi_translate.ai2_attributes_answers)
    on attribute_name in (
        "CapacitynominalTCM",       -- comp
        "CapacityusableTCM",        -- comp
        "Depthnominal(m)",          -- comp 
        "Depthusable(m)",           -- comp
        "CompLengthorDia(m)",       -- comp
        "CompSurfaceArea(m2)",      -- comp
        "CompWidth(m)",             -- comp
        "UnitCapacitycum",          -- tank
        "UnitCentreDepthm",         -- tank
        "UnitDiameterm",            -- tank
        "UnitLengthm",              -- tank
        "UnitSideDepthm",           -- tank
        "UnitSideDepthMaxm",        -- tank
        "UnitSideDepthMinm",        -- tank
        "UnitSurfaceAream2",        -- tank
        "UnitWidthm"                -- tank
    )
    using first(attribute_value)
)
select 
    t.ai2_pli_number,
    try_cast(t."CapacitynominalTCM" as decimal) as comp_capacity_nominal_m3, 
    try_cast(t."CapacityusableTCM" as decimal) as  comp_capacity_usable_m3,
    try_cast(t."Depthnominal(m)" as decimal) as comp_depth_nominal_m,
    try_cast(t."Depthusable(m)" as decimal) as comp_depth_usable_m,
    try_cast(t."CompLengthorDia(m)" as decimal) as comp_length_or_dia_m,
    try_cast(t."CompSurfaceArea(m2)" as decimal) as comp_surface_area_m2,
    try_cast(t."CompWidth(m)" as decimal) as comp_width_m,
    try_cast(t."UnitCapacitycum" as decimal) as unit_capacity_m3, 
    try_cast(t."UnitCentreDepthm" as decimal) as unit_center_depth_m,
    try_cast(t."UnitDiameterm" as decimal) as unit_diameter_m,
    try_cast(t."UnitLengthm" as decimal) as unit_length_m,
    try_cast(t."UnitSideDepthm" as decimal) as unit_side_depth_m,
    try_cast(t."UnitSideDepthMaxm" as decimal) as unit_side_depth_max_m,
    try_cast(t."UnitSideDepthMinm" as decimal) as unit_side_depth_min_m,
    try_cast(t."UnitSurfaceAream2" as decimal) as unit_surface_area_m2,
    try_cast(t."UnitWidthm" as decimal) as unit_width_m,
from cte1_pivoted t;


-- There are currently 9 shape classes (Dec 26)
	

.print 'SHAPE=SHCFBM'
-- SHAPE=SHCFBM # Shape Circular Flat Bottom
-- s4_classrep.equiclass_shcfbm <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shcfbm by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    DIAMETER_MM:                        t1.diameter_mm,
    SIDE_DEPTH_MM:                      t1.depth_mm,
    TOP_SURFACE_AREA_M2:                t1.surface_area_m2,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHCFBM';


.print 'SHAPE=SHCOBM'
-- SHAPE=SHCOBM # Shape Circular Conical Bottom
-- s4_classrep.equiclass_shcobm <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shcobm by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    CENTRE_DEPTH_MM:                    t1.center_depth_mm,
    DIAMETER_MM:                        t1.diameter_mm,
    SIDE_DEPTH_MM:                      t1.side_depth_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHCOBM';


.print 'SHAPE=SHECYL'
-- SHAPE=SHECYL # Shape Elliptical Cyl (Horiz)
-- s4_classrep.equiclass_shecyl <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shecyl by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    LENGTH_MM:                          t1.length_mm,
    MAJOR_AXIS:                         null,
    MINOR_AXIS:                         null,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHECYL';


.print 'SHAPE=SHHCYL'
-- SHAPE=SHHCYL # Shape Horizontal Cylinder
-- s4_classrep.equiclass_shhcyl <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shhcyl by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    DIAMETER_MM:                        t1.diameter_mm,
    LENGTH_MM:                          t1.length_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHHCYL';


.print 'SHAPE=SHMIIR'
-- SHAPE=SHMIIR # Shape Miscellaneous Irregular
-- s4_classrep.equiclass_shmiir <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shmiir by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    CENTRE_DEPTH_MM:                    t1.center_depth_mm,
    DIAMETER_MM:                        t1.diameter_mm,
    LENGTH_MM:                          t1.length_mm,
    SIDE_DEPTH_MAX_MM:                  t1.side_depth_max_mm,
    SIDE_DEPTH_MIN_MM:                  t1.side_depth_min_mm,
    SIDE_DEPTH_MM:                      t1.side_depth_mm,
    TOP_SURFACE_AREA_M2:                t1.surface_area_m2,
    WIDTH_MM:                           t1.width_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHMIIR';


.print 'SHAPE=SHRFBM'
-- SHAPE=SHRFBM # Shape Rectangular Flat Bottom
-- s4_classrep.equiclass_shrfbm <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shrfbm by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    LENGTH_MM:                          t1.length_mm,
    SIDE_DEPTH_MM:                      t1.side_depth_mm,
    TOP_SURFACE_AREA_M2:                t1.surface_area_m2,
    WIDTH_MM:                           t1.width_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHRFBM';


.print 'SHAPE=SHRPBM'
-- SHAPE=SHRPBM # Shape Rect Pyramid Bottom
-- s4_classrep.equiclass_shrpbm <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shrpbm by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    CENTRE_DEPTH_MM:                    t1.center_depth_mm,
    LENGTH_MM:                          t1.length_mm,
    SIDE_DEPTH_MM:                      t1.side_depth_mm,
    TOP_SURFACE_AREA_M2:                t1.surface_area_m2,
    WIDTH_MM:                           t1.width_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHRPBM';


.print 'SHAPE=SHRSBM'
-- SHAPE=SHRSBM # Shape Rect Sloping Bottom
-- s4_classrep.equiclass_shrsbm <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shrsbm by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    LENGTH_MM:                          t1.length_mm,
    SIDE_DEPTH_MAX_MM:                  t1.side_depth_max_mm,
    SIDE_DEPTH_MIN_MM:                  t1.side_depth_min_mm,
    TOP_SURFACE_AREA_M2:                t1.surface_area_m2,
    WIDTH_MM:                           t1.width_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHRSBM';


.print 'SHAPE=SHSCYL'
-- SHAPE=SHSCYL # Shape Semi-cylinder
-- s4_classrep.equiclass_shscyl <== vw_shape_refined_dimensions
insert or replace into s4_classrep.equiclass_shscyl by name
select
    equipment_id:                       t.temp_id,
    CAPACITY_M3:                        t1.capacity_m3,
    DIAMETER_MM:                        t1.diameter_mm,
    SIDE_DEPTH_MM:                      t1.side_depth_mm,
    WORKING_VOLUME_M3:                  not_applicable(),
from equi_translate.worklist t
left join equi_translate.vw_shape_refined_dimensions t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.tank_shape = 'SHSCYL';




