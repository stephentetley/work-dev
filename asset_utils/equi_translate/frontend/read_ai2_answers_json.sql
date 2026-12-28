--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


--
-- Reads JSON answers returned by an ODBC "service".
-- 

.bail on


set variable inputs = ['masterdata_answers_json', 'attributes_answers_json'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros']);

insert into equi_translate.ai2_masterdata_answers by name
with cte1_raw as (
    select 
        t.*,
    from read_json($masterdata_answers_json) as t
), cte2_cleaned as (
    select
        t."pli_number" as ai2_pli_number,
        t."asset_status" as asset_status,
        t."asset_name" as asset_type,
        t."manufacturer" as manufacturer_name,
        t."model" as model_name,
        t."grid_ref" as grid_ref,
        try_cast(t."installed_from_date" as date) as installed_from_date,
    from cte1_raw t
    where t."pli_number" is not null
)
select * from cte2_cleaned;

insert into equi_translate.ai2_attributes_answers by name
with cte1_raw as (
    select 
        t.*,
    from read_json($attributes_answers_json) as t
), cte2_workitems as (
    select
        t."pli_number" as ai2_pli_number,
        t1.asset_type as equipment_type,
        t."attribute_name" as attribute_name,
        coalesce(t."lookup_code_description", t."attribute_value") as attribute_value,
    from cte1_raw t
    join equi_translate.ai2_masterdata_answers t1 on t1.ai2_pli_number = t."pli_number"
    where t."pli_number" is not null
)
select * from cte2_workitems;





