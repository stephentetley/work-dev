--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

insert into simple_repr.equi_masterdata by name
with cte1_pivoted as (
    pivot (select * from equi_translate.ai2_attributes_answers)
    on attribute_name in (
        "AGASPConditionGrade", 
        "AGASPConditionGradeReason",
        "AGASPSurveyYear",
        "LocationOnSite", 
        "PANDITagNo",
        "SerialNo",
        "SpecificModel/Frame",
        "Weightkg"
    )
    using first(attribute_value)
), cte2_pivoted_typed as (
    select 
         *
         exclude(equipment_type)
    replace(
        cast("AGASPSurveyYear" as integer) as "AGASPSurveyYear",
        cast("Weightkg" as integer) as "Weightkg",
    )
    from cte1_pivoted
)
select 
    t.source_file,
    t.source_row,
    t.temp_id as temp_id,
    t.s4_equi_name as equi_name,
    null as equi_category,                              -- TODO: can be deduced
    t.functional_location as functional_location,
    t.super_equi_id as super_equi_id,
    left(t.equi_class, 4) as equi_type,
    t.equi_class as equi_class,
    t2."Weightkg" as weight_kg,
    t1.installed_from_date as startup_date,
    t1.manufacturer_name as manufacturer,
    t1.model_name as model_number,
    t2."SpecificModel/Frame" as manuf_part_number,
    t2."SerialNo" as manuf_serial_number,
    t.position as position,
    t2."PANDITagNo" as tech_ident_number,
    get_en156_asset_status(t1.asset_status) as user_status,
    t.ai2_pli_number as ai2_pli_number,
    null as ai2_sai_number,               -- TODO: can be deduced
    t2."LocationOnSite" as location_on_site,
    t1.grid_ref as grid_ref,
    null as easting,
    null as northing,
    t.solution_id as solution_id,
    t2."AGASPConditionGrade" as condition_grade,
    t2."AGASPConditionGradeReason" as condition_grade_reason,
    t2."AGASPSurveyYear" as survey_year,
from equi_translate.worklist t
left join equi_translate.ai2_masterdata_answers t1 on t1.ai2_pli_number = t.ai2_pli_number
left join cte2_pivoted_typed t2 on t2.ai2_pli_number = t.ai2_pli_number,
