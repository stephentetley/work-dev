--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create schema if not exists equi_translate;

create or replace table equi_translate.worklist (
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