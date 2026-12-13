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



-- Equi Change tables

create or replace table sqlite_db.equi_change_change_request_header (
    change_request varchar,
    change_request_description varchar,
    priority varchar,
    due_date varchar,
);

create or replace table sqlite_db.equi_change_change_request_notes (
    notes varchar,
);


create or replace table sqlite_db.equi_change_equipment_data (
    equipment varchar not null,     -- A
    description_medium varchar,     -- B
    inactive varchar,               -- C
    object_type varchar,            -- D
    authoriz_group varchar,         -- E
    gross_weight varchar,           -- F
    unit_of_weight varchar,         -- G
    inventory_no varchar,           -- H
    size_dimens varchar,            -- I
    start_up_date varchar,          -- J
    acquisition_Value varchar,      -- K
    currency varchar,               -- L
    acquistion_date varchar,        -- M
    manufacturer varchar,           -- N
    model_number varchar,           -- O
    manuf_part_no varchar,          -- P
    manuf_serial_number varchar,    -- Q
    manuf_country varchar,          -- R
    construct_year varchar,         -- S
    construct_mth varchar,          -- T
    maint_plant varchar,            -- U
    plant_section varchar,          -- V
    "location" varchar,             -- W
    room varchar,                   -- X
    abc_indi varchar,               -- Y
    work_center varchar,            -- Z
    sort_field varchar,             -- AA
    business_area varchar,          -- AB
    asset varchar,                  -- AC
    sub_number varchar,             -- AD
    cost_center varchar,            -- AE
    wbs_element varchar,            -- AF
    standg_order varchar,           -- AG
    settlement_order varchar,       -- AH
    planning_plant varchar,         -- AI
    planner_group varchar,          -- AJ
    main_work_ctr varchar,          -- AK
    plnt_work_center varchar,       -- AL
    catalog_profile varchar,        -- AM
    functional_loc varchar,         -- AN
    superord_equip varchar,         -- AO
    position varchar,               -- AP
    tech_ident_no varchar,          -- AQ
    construction_type_ma varchar,   -- AR
    material varchar,               -- AS
    material_serial_numb varchar,   -- AT
    config_material varchar,        -- AU
    status_profile varchar,         -- AV
    status_of_an_object varchar,    -- AW
    status_without_stsno varchar,   -- AX
    sales_org varchar,              -- AY
    distr_channel varchar,          -- AZ
    division varchar,               -- BA
    sales_office varchar,           -- BB
    sales_group varchar,            -- BC
    license_no varchar,             -- BD
    begin_guarantee_c varchar,      -- BE
    warranty_end_c varchar,         -- BF
    master_warranty_c varchar,      -- BG
    inherit_warranty_c varchar,     -- BH
    pass_on_warranty_c varchar,     -- BI
    begin_guarantee_v varchar,      -- BJ
    warranty_end_v varchar,         -- BK
    master_warranty_v varchar,      -- BL
    inherit_warranty_v varchar,     -- BM
    pass_on_warr_v varchar,         -- BN
    vendor varchar,                 -- BO
    customer varchar,               -- BP
    end_customer varchar,           -- BQ
    cur_customer varchar,           -- BR
    operator varchar,               -- BS
    delivery_date varchar           -- BT
);


create or replace table sqlite_db.equi_change_classification (
    equipment varchar,
    class varchar,
    characteristics varchar,
    char_value varchar,
    class_delete_ind varchar
);

