
create schema if not exists simple_repr;


create or replace table simple_repr.floc_masterdata (
    source_file varchar,
    source_row bigint,
    functional_location varchar not null,
    floc_name varchar,
    floc_category integer,
    str_indicator varchar,
    floc_type varchar,
    level5_system_class varchar,
    level5_system_name varchar,
    startup_date date,
    position integer,
    maint_plant integer,
    cost_center integer,
    main_work_center varchar,
    plant_section varchar,
    installation_allowed boolean,
    user_status varchar,
    ai2_sai_number varchar,
    grid_ref varchar,
    easting integer,
    northing integer,
    solution_id varchar,
    primary key (functional_location)
);

