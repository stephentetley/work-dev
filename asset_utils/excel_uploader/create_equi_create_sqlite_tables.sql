--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


-- Preliminaries: 
-- Must have a SQLite write enabled database attached called `sqlite_db`
-- This script is run from DuckDB - i.e. it relies on the SQLite extension 
-- (which must be already loaded). There is no necessity for a 
-- standalone SQLite to be installed 


-- e.g. 
-- load sqlite;
-- > attach 'myfile1.sqlite' as sqlite_db (type sqlite);

.bail on

from base_macros.assert_databases_are_loaded(['base_macros', 'sqlite_db']);




-- Equi Create tables

create or replace table sqlite_db.equi_create_change_request_header (
    change_request varchar,
    change_request_description varchar,
    priority varchar,
    due_date varchar,
);

create or replace table sqlite_db.equi_create_change_request_notes (
    notes varchar,
);


create or replace table sqlite_db.equi_create_equipment_data (
    equipment varchar not null,
    equip_category varchar,
    description_medium varchar,
    valid_from varchar,
    inactive varchar,
    object_type varchar,
    authoriz_group varchar,
    gross_weight varchar,
    unit_of_weight varchar,
    inventory_no varchar,
    size_dimens varchar,
    start_up_date varchar,
    acquisition_value varchar,
    currency varchar,
    acquistion_date varchar,
    manufacturer varchar,
    model_number varchar,
    manuf_part_no varchar,
    manuf_serial_number varchar,
    manuf_country varchar,
    construct_year varchar,
    construct_mth varchar,
    maint_plant varchar,
    plant_section varchar,
    "location" varchar,
    room varchar,
    abc_indi varchar,
    work_center varchar,
    sort_field varchar,
    business_area varchar,
    asset varchar,
    sub_number varchar,
    cost_center varchar,
    wbs_element varchar,
    standg_order varchar,
    settlement_order varchar,
    planning_plant varchar,
    planner_group varchar,
    main_work_ctr varchar,
    plnt_work_center varchar,
    catalog_profile varchar,
    functional_loc varchar,
    superord_equip varchar,
    position varchar,
    tech_ident_no varchar,
    construction_type_ma varchar,
    material varchar,
    material_serial_numb varchar,
    config_material varchar,
    status_profile varchar,
    status_of_an_object varchar,
    status_without_stsno varchar,
    sales_org varchar,
    distr_channel varchar,
    division varchar,
    sales_office varchar,
    sales_group varchar,
    license_no varchar,
    begin_guarantee_c varchar,
    warranty_end_c varchar,
    master_warranty_c varchar,
    inherit_warranty_c varchar,
    pass_on_warranty_c varchar,
    begin_guarantee_v varchar,
    warranty_end_v varchar,
    master_warranty_v varchar,
    inherit_warranty_v varchar,
    pass_on_warranty_v varchar,
    vendor varchar,
    customer varchar,
    end_customer varchar,
    cur_customer varchar,
    operator varchar,
    delivery_date varchar,
);


create or replace table sqlite_db.equi_create_classification (
    equipment varchar,
    class varchar,
    characteristics varchar,
    char_value varchar
);

