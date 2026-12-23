--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


.mode list
.header off
.output ./generated/delete_from_s4_classrep.sql


with cte1_all_tables as (
    select
        'equiclass_' || lower(t.class_name) as table_name,
    from asset_facts.s4_classlists.equi_classlist t
    group by all
    order by table_name
), cte2_dml as (
    select
        format('delete from s4_classrep.{};', t.table_name) as sql_text
    from cte1_all_tables t
)
select sql_text from cte2_dml;

.output
.mode duckbox
.header on


