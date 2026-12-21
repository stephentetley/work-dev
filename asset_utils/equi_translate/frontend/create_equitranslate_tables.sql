load excel;

create schema if not exists equitranslate;

create or replace table equitranslate.worklist (
    ai2_pli_number varchar not null,
    temp_id varchar,
    s4_equi_name varchar,
    category varchar,
    equi_class varchar,
    functional_location varchar,
    super_equi_id varchar,
    position varchar,
    tank_shape varchar,
    primary key (ai2_pli_number)
);

create or replace table equitranslate.ai2_masterdata (
    ai2_pli_number varchar not null,
    asset_name varchar,
    model_name varchar,
    manufacturer_name varchar,
    grid_ref varchar,
    installed_from_date timestamp,
    primary key (ai2_pli_number)
);


-- No primary key
create or replace table equitranslate.ai2_attributes (
    ai2_pli_number varchar not null,
    attribute_name varchar,
    attribute_value varchar,
    lookup_code_description varchar
);