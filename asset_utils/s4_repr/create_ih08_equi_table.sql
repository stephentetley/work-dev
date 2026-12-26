
create schema if not exists s4_repr;


create or replace table s4_repr.ih08_equi (
    source_file varchar,
    source_row bigint,
    equi_id varchar not null,
    equi_name varchar,
    equi_category varchar,
    functional_location varchar,
    parent_equi varchar,
    equi_type varchar,
    standard_class varchar,
    gross_weight integer,
    unit_of_weight varchar,
    startup_date date,
    manufacturer varchar,
    model varchar,
    part_number varchar,
    serial_number varchar,
    position integer,
    tech_ident_num varchar,
    user_status varchar,
    maint_plant integer,
    cost_center integer,
    main_work_center,
    easting integer,
    northing integer,
    aib_numbers varchar[],
    primary key (equi_id)
);

