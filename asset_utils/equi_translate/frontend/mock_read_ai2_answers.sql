--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


--
-- THIS IS A MOCK
-- Real answers will be returned by ODBC or a "service" sending JSON.
-- 

.bail on
load excel;

set variable inputs = ['answers_xlsx', 'masterdata_sheet', 'attributes_sheet'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros']);

insert into equi_translate.ai2_masterdata_answers by name
with cte1_raw as (
    select 
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $answers_xlsx, 
            sheet=$masterdata_sheet,
            all_varchar=true) as t
), cte2_cleaned as (
    select
        t."asset_ref" as ai2_pli_number,
        t."asset_name" as asset_type,
        t."manufacturer_name" as manufacturer_name,
        t."model_name" as model_name,
        t."grid_ref" as grid_ref,
        try_cast(excel_text(try_cast(t."installed_from_date" as decimal), 'yyyy-mm-dd') as date) as installed_from_date,
    from cte1_raw t
    where t."asset_ref" is not null
)
select * from cte2_cleaned;

insert into equi_translate.ai2_attributes_answers by name
with cte1_raw as (
    select 
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $answers_xlsx, 
            sheet=$attributes_sheet,
            all_varchar=true) as t
), cte2_workitems as (
    select
        t."asset_ref" as ai2_pli_number,
        t1.asset_type as equipment_type,
        t."attribute_name" as attribute_name,
        coalesce(t."lookup_code_description", t."attribute_value") as attribute_value,
    from cte1_raw t
    join equi_translate.ai2_masterdata_answers t1 on t1.ai2_pli_number = t."asset_ref"
    where t."asset_ref" is not null
)
select * from cte2_workitems;





