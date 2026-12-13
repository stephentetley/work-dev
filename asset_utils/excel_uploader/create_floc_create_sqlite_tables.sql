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




-- Floc Create tables


create or replace table sqlite_db.floc_create_change_request_header (
    change_request varchar,
    change_request_description varchar,
    "priority" varchar,
    due_date varchar,
);

create or replace table sqlite_db.floc_create_change_request_notes (
    notes varchar,
);


create or replace table sqlite_db.floc_create_functional_location (
    functional_location varchar not null,
    floc_description varchar,
    category varchar,
    str_indicator varchar,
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
    manuf_serial_no varchar,
    manuf_country varchar,
    construct_year varchar,
    construct_mth varchar,
    maint_plant varchar,
    "location" varchar, 
    room varchar,
    plant_section varchar,
    work_center varchar,
    abc_indic varchar,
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
    sup_funct_loc varchar,
    position varchar,
    ref_location varchar,
    installation_allowed varchar,
    single_inst varchar,
    construction_type varchar,
    status_profile varchar,
    user_status varchar,
    status_of_an_object varchar,
    status_without_stsno varchar,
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
    sales_org varchar,
    distr_channel varchar,
    division varchar,
    sales_office varchar,
    sales_group varchar
);

create or replace table sqlite_db.floc_create_address_maintenance (
    functional_location varchar not null,
    title varchar,
    name1 varchar,
    name2 varchar,
    name3 varchar,
    name4 varchar,
    search_term1 varchar,
    search_term2 varchar,
    c_o_name varchar,
    building varchar,
    floor varchar,
    room varchar,
    house_no varchar,
    street varchar,
    supplement varchar,
    street2 varchar,
    street3 varchar,
    street4 varchar,
    street5 varchar,
    district varchar,
    postal_code varchar,
    city varchar,
    other_city varchar,
    country varchar,
    region varchar,
    time_zone varchar,
    tax_jurisdiction varchar,
    transportation_zone varchar,
    stradr_undeliverable varchar,
    structure_group varchar,
    po_box varchar,
    po_box_w_o_no varchar,
    dlvry_serv_dlvry_no varchar,
    number_of_delivery_service varchar,
    pb_box_postal_code varchar,
    po_box_other_city varchar,
    po_box_lobby varchar,
    po_box_other_country varchar,
    po_box_undeliverable varchar,
    po_box_other_region varchar,
    company_postal_code varchar,
    comments varchar
);

create or replace table sqlite_db.floc_create_classification (
    functional_location varchar,
    class varchar,
    characteristics varchar,
    char_value varchar
);


