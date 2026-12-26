
create schema if not exists s4_repr;


create or replace table s4_repr.ih06_floc (
    source_file varchar,
    source_row bigint,
    functional_location varchar not null,
    floc_name varchar,
    floc_category integer,
    str_indicator varchar,
    floc_type varchar,
    startup_date date,
    position integer,
    maint_plant integer,
    cost_center integer,
    main_work_center varchar,
    plant_section varchar,
    installation_allowed boolean,
    user_status varchar,
    easting integer,
    northing integer,
    aib_numbers varchar[],
    primary key(functional_location)
);

