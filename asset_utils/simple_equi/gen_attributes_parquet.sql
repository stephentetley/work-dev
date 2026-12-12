--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

-- Preliminaries: 
-- The variables `source_se_attributes_xlsx` and `dest_se_attributes_parquet` are set in 
-- DuckDb (i.e. not env vars)
--

.bail on
load excel;

set variable inputs = ['source_se_attributes_xlsx', 'dest_se_attributes_parquet'];
from base_macros.assert_variables_are_set(getvariable('inputs'));
from base_macros.assert_variables_are_distinct(getvariable('inputs'));

from base_macros.assert_databases_are_loaded(['base_macros']);



create or replace temporary table table1 as
with cte1_raw as (
    select 
        getvariable('source_se_attributes_xlsx') as source_file,
        row_number() over () as source_row,
        base_macros.nulled(trim(columns(t.*))),
    from read_xlsx(
        getvariable('source_se_attributes_xlsx'),
        all_varchar=true, 
        sheet='Attributes'
    ) as t
)
select 
    t.source_file,
    t.source_row,
    t."Temp ID" as temp_id,
    t."Class" as class_name,
    t."Attribute Name" as attribute_name,
    t."Attribute Value" as attribute_value,
from cte1_raw t
where t."Temp ID" is not null and t."Class" is not null and t."Attribute Name" is not null;


-- Don't fix the output table name, user defined...
copy (
    select * from table1 order by source_file, temp_id, class_name, attribute_name
) to (getvariable('dest_se_attributes_parquet')) (format parquet, compression snappy);

select 'Wrote: ' || getvariable('dest_se_attributes_parquet') as result;

