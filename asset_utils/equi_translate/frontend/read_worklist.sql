    --
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


-- Preliminaries: 
-- `base_macros_catalog` is attached as `base_macros` (read_only)
-- `asset_facts_catalog` is attached as `asset_facts` (read_only)
-- `asset_lib_catalog` is attached as `asset_lib` (read_only)
-- The variable `floc_delta_worklist_xlsx` is set in DuckDb (i.e. not an env var)
-- The variable `existing_flocs_parquet` is set in DuckDb (i.e. not an env var)
-- The variable `dest_simple_floc_xlsx` is set in DuckDb (i.e. not an env var)

.bail on
load excel;

set variable inputs = ['equi_translate_worklist_xlsx', 'equi_list_json'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros', 'asset_facts', 'asset_lib']);

create or replace table equitranslate_worklist (
    temp_id varchar not null,
    ai2_pli_number varchar not null,
    s4_equi_name varchar,
    category varchar,
    equi_class varchar  ,
    functional_location varchar,
    super_equi_id varchar,
    position integer,
    tank_shape varchar,
    primary key (temp_id)
);



with cte1_raw as (
    select 
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
        $equi_translate_worklist_xlsx,
        all_varchar = true, 
        sheet = 'Equipment'
    ) as t
), cte2_tidied as ( 
    select 
        t."Temp ID" as temp_id,
        t."AI2 PLI Number" as ai2_pli_number,
        t."S4 Equi Name" as s4_equi_name,
        t."Category" as category,
        t."Equi Class" as equi_class,
        t."Functional Location" as functional_location,
        t."Super Equi ID" as super_equi_id,
        try_cast(t."Position" as integer) as position,
        t."Tank Shape" as tank_shape,
    from cte1_raw t
), cte3_updated as (
    insert into equitranslate_worklist by name
    select * from cte2_tidied
    returning *
)
select temp_id, s4_equi_name from cte3_updated;

COPY (select ai2_pli_number from equitranslate_worklist) TO $equi_list_json (format json, array true);
