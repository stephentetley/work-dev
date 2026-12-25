--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

-- Preliminaries: 
-- `base_macros_catalog` is attached as `base_macros` (read_only)
-- The variable `worklist_xlsx` is set in 
-- DuckDB (i.e. not env vars)
--

.bail on
load excel;

set variable inputs = ['worklist_xlsx'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros']);

insert into equi_translate.worklist by name
with cte1_raw as (
    select 
        $worklist_xlsx as source_file,
        row_number() over () as source_row,
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $worklist_xlsx, 
            sheet='Worklist',
            all_varchar=true) as t
), cte2_workitems as (
    select
        t.source_file,
        t.source_row,
        t."AI2 PLI Number" as ai2_pli_number,
        t."Temp ID" as temp_id,
        t."S4 Equi Name" as s4_equi_name,
        t."Category" as category,       -- TODO: deduce from class
        t."Equi Class" as equi_class,
        t."Functional Location" as functional_location,
        t."Super Equi ID" as super_equi_id,
        t."Position" as position,
        t."Solution ID" as solution_id,
        t."Tank Shape" as tank_shape,
    from cte1_raw t
    where t."Temp ID" is not null
)
select * from cte2_workitems;




