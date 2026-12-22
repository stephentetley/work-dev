--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

-- Preliminaries: 
-- `base_macros_catalog` is attached as `base_macros` (read_only)
-- The variables `enums_source_xlsx` and `dest_dir` are set in 
-- DuckDb (i.e. not env vars)
--

.bail on
load excel;

set variable inputs = ['enums_source_xlsx', 'dest_dir'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros']);


with cte1_enums_raw as (
    select 
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
            $enums_source_xlsx, 
            sheet = 'Sheet1',
            all_varchar = true) as t
), cte2_enums_renamed as (
    select
        t."AttributeName" as enum_name,
        t."LookupTypeId" as lookup_type_id,
        t."LookupCodeId" as lookup_code_id,
        t."LookupCodeName" as lookup_code_name,
        t."LookupCodeDescription" as enum_value,
    from cte1_enums_raw t
), cte3_output as materialized (
    -- Write to `dest_dir`, file_name is fixed...
    copy (
        select * from cte2_enums_renamed
        order by enum_name, lookup_code_id
    ) to ($dest_dir || '/equi_enums.parquet') (format parquet, compression snappy)
)
select 'done' as ans;

select 'Wrote: ' || $dest_dir || '/equi_enums.parquet' as result;

