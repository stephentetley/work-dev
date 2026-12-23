--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


create or replace macro not_applicable() as null;

-- source is a double not an enum, use format...
create or replace macro get_ip_rating(d double) as format('{:.0f}', floor(d));


-- freetext to enum...
create or replace macro get_diaphragm_material(s varchar) as (
with cte1_common as (
    select upper(s) as su
), cte2_worker as ( 
    select su as answer
    from cte1_common
    where su in (
        'COMPOSITE',
        'EPDM',
        'EPDM PTFE COATED',
        'FKM',
        'FPM',
        'NEOPRENE',
        'PLASTIC',
        'POLYPROPYLENE',
        'PTFE',
        'PTFE COATED REINFORCED EPDM',
        'PTFE FACED EPDM',
        'PVC',
        'PVDF',
        'REINFORCED EPDM',
        'SANTOPRENE',
        'STAINLESS STEEL',
        'TEXTILE-REINFORCED EPDM',
        'TFE',
        'TFE FACED',
        'UPVC',
        'VITON')
) 
select answer from cte2_worker);


-- enums


create or replace macro get_en3_voltage_ac_or_dc(s varchar) as (
case 
    when s = 'UNKNOWN'                  then null
    when s = 'ALTERNATING CURRENT'      then 'VAC'
    when s = 'DIRECT CURRENT'           then 'VDC'
    else null
end);


create or replace macro get_en12_tank_level(s varchar) as (
case
    when s = 'Above - fully exposed'    then 'ABOVE GROUND'
    when s = 'ABOVE GROUND'             then 'ABOVE GROUND'
    when s = 'Below - completely'       then 'BELOW GROUND'
    when s = 'BELOW GROUND'             then 'BELOW GROUND'
    when s = 'Partially buried - embanked' then null
    else null
end);

create or replace macro get_en83_insulation_class(s varchar) as (
case 
    when s = '105 (CLASS A)'       then '105 (CLASS A)'
    when s = '120 (CLASS E)'       then '120 (CLASS E)'
    when s = '130 (CLASS B)'       then '130 (CLASS B)'
    when s = '155 (CLASS F)'       then '155 (CLASS F)'
    when s = '180 (CLASS H)'       then '180 (CLASS H)'
    when s = '200 (CLASS K)'       then '200 (CLASS K)'
    when s = '90 (CLASS Y)'        then '90 (CLASS Y)'
    when s = 'UNKNOWN TEMP LIMIT'  then null
    else null
end);



create or replace macro get_en132_rangeunit(s varchar) as (
case 
    when s = '%'                    then 'PCT'
    when s = 'µS/cm'                then 'MS/CM'
    when s = 'Am3/h'                then null
    when s = 'Bar'                  then 'BAR'
    when s = 'cm/s'                 then 'CM/S'
    when s = 'Deg C'                then 'DEG C'
    when s = 'Deg F'                then 'DEG F'
    when s = 'Formazine Turbidity Unit' then 'FTU'
    when s = 'g/l'                  then 'G/L'
    when s = 'Hazen'                then 'HAZEN'
    when s = 'kg'                   then 'KG'
    when s = 'Kg/h'                 then 'KG/H'
    when s = 'kPa'                  then 'KPA'
    when s = 'l/h'                  then 'L/H'
    when s = 'l/s'                  then 'L/S'
    when s = 'm'                    then 'M'
    when s = 'm/s'                  then 'M/S'
    when s = 'm3/d'                 then 'M3/D'
    when s = 'm3/h'                 then 'M3/H'
    when s = 'mbar'                 then 'MBAR'
    when s = 'mg/l'                 then 'MG/L'
    when s = 'Ml/d'                 then 'ML/D'
    when s = 'mm'                   then 'MM'
    when s = 'mmH2o'                then 'MM H2O'
    when s = 'mV'                   then 'MV'
    when s = 'Nm3/h'                then null
    when s = 'Nmg/l'                then 'NMG/L'
    when s = 'NTU'                  then 'NTU'
    when s = 'pH'                   then 'PH'
    when s = 'pp/m'                 then 'PPM'
    when s = 'W/m2'                 then 'W/M2'
    else null
end);


create or replace macro get_en147_signalunit(s varchar) as (
case 
    when s = 'Digital'              then 'DIGITAL'
    when s = 'mA'                   then 'MA'
    when s = 'mV'                   then 'MV'
    else null
end);


create or replace macro get_en156_asset_status(s varchar) as (
case 
    when s = 'ABANDONED'           then 'ABND'
    when s = 'ADOPTABLE'           then null	
    when s = 'AWAITING DISPOSAL'   then 'ADIS'
    when s = 'CLOSED'              then null
    when s = 'DECOMMISSIONED'      then 'DCOM'
    when s = 'DEMOLISHED'          then 'DEMO'
    when s = 'DISPOSED OF'         then 'DISP'
    when s = 'NON OPERATIONAL'     then 'NOP'
    when s = 'OPERATIONAL'         then 'OPER'
    when s = 'PLANNED'             then null
    when s = 'SOLD'                then 'SOLD'
    when s = 'TO BE COMMISSIONED'  then 'TBCM'
    when s = 'TO BE CONSTRUCTED'   then null
    when s = 'TRANSFERRED'         then 'TRAN'
    when s = 'UNDER CONSTRUCTION'  then 'UCON'
    else null
end);

create or replace macro get_en164_tank_construction(s varchar) as (
case
    when s = 'BRICK' then 'BRICK'
    when s = 'BRICK & CONCRETE' then 'BRICK AND CONCRETE'
    when s = 'CLAY' then 'CLAY'
    when s = 'CONCRETE' then 'CONCRETE'
    when s = 'EARTH' then 'EARTH'
    when s = 'G.R.P.' then 'GLASS REINFORCED PLASTIC'
    when s = 'G.R.P. ENCASED IN CONCRETE' then 'GLASS REINFORCED PLASTIC'
    when s = 'IRON' then 'IRON'
    when s = 'LINED EARTH' then 'LINED EARTH'
    when s = 'PLASTIC' then 'PLASTIC'
    when s = 'STAINLESS STEEL' then 'STAINLESS STEEL'
    when s = 'STEEL' then 'STEEL'
    else null
end);


create or replace macro get_en183_yes_no(s varchar) as (
case 
    when s = 'NO'                       then 'NO'
    when s = 'UNKNOWN'                  then null
    when s = 'YES'                      then 'YES'
    else null
end);


create or replace macro get_en337_work_load_units(s varchar) as (
case
    when s = 'HUNDREDWEIGHT'            then 'CWT'
    when s = 'KILOGRAM'                 then 'KG'
    when s = 'KILOJOULE PER KILOGRAM'   then 'KJ/KG'
    when s = 'KILONEWTON'               then 'KN'
    when s = 'KILOWATT'                 then 'KW'
    when s = 'MAN'                      then 'MAN'
    when s = 'TON (UK)'                 then 'TON (UK)'
    when s = 'TONNE'                    then 'TON'
    when s = 'UAMPERE'                  then 'A'
    when s = 'UNKNOWN UNIT'             then null
    else null
end);

create or replace macro get_en388_lifting_type(s varchar) as (
case
    when s = 'BLUE ROPE'                then 'BLUE ROPE'
    when s = 'CHAIN'                    then 'CHAIN'
    when s = 'NONE'                     then null
    when s = 'UNKNOWN'                  then null
    else null
end);


create or replace macro get_en435_cat_flap_available(s varchar) as (
case 
    when s = 'CABLE'                    then 'YES'
    when s = 'CABLE AND HOSE'           then 'YES'
    when s = 'NONE'                     then 'NO'
    when s = 'UNKNOWN'                  then null
    else null
end);

create or replace macro get_en471_kiosk_material(s varchar) as (
case 
    when s = 'BRICK'                    then 'BRICK'
    when s = 'STEEL'                    then 'STEEL'
    when s = 'GRP'                      then 'GLASS REINFORCED PLASTIC'
    else null
end);

create or replace macro get_en483_integral_motor_type(s varchar) as (
        case 
            when s = 'IMMERSIBLE' then 'IMMERSIBLE'
            when s = 'NON-IMMERSIBLE' then 'NON-IMMERSIBLE'
            else null
        end);


create or replace macro get_en744_type_of_fan(s varchar) as (
        case 
            when s = 'EXTRACTOR FAN'   then 'EXTRACTOR'
            when s = 'FORCED AIR FAN'  then 'FORCED AIR'
            when s = 'CENTRIFUGAL'     then null
            when s = 'AXIAL'           then null
            else null
        end);




create or replace macro get_en757_bridge_average_vehicles_per_day(s varchar) as (
    case 
        when s = '0'      then null
        when s = '1-10'   then '1 - 10'
        when s = '11-50'  then '11 - 50'
        when s = '51-100' then '51 - 100'
        when s = '101+'   then '101 PLUS'
        else null
    end);


create or replace macro get_en815_s_w_procedure_loc(s varchar) as (
case
    when s = 'BESPOKE - IMS'            then 'IMS'
    when s = 'GENERIC - SAFEGUARD'      then 'SAFEGUARD'
    else null
end);

create or replace macro get_en815_s_w_procedure_type(s varchar) as (
case
    when s = 'GENERIC - SAFEGUARD'      then 'GENERIC'
    when s = 'BESPOKE - IMS'            then 'BESPOKE'
    else null
end);




create or replace macro signal_from_mmu
    (smin integer, smax integer, units varchar) as format('{} - {} {}', smin, smax, upper(units)),
    (smin decimal, smax decimal, units varchar) as format('{:.0f} - {:.0f} {}', smin, smax, upper(units));


create or replace macro _signal_from_im_im_u(smin integer, smax integer, units varchar) as (
with cte1_common as (
    select get_en147_signalunit(units) as units_normed
), cte2_worker as ( 
    select format('{} - {} {}', smin, smax, units_normed) as answer
    from cte1_common
    where units_normed in ('DIGITAL', 'MA', 'MV')
) 
select answer from cte2_worker);


-- old...


create or replace macro get_weight_limit_tonnes(value) as 
    try_cast(regexp_extract(value :: varchar, '([0-9]+\.[0-9]+|[0-9]+)[tT]', 1) as decimal);



create or replace macro convert_to_kva(units varchar, val decimal) as (
    null
);

create or replace macro convert_to_millimetres(units varchar, val decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'mm' or unitsu = 'millimetres' then val
        when unitsu = 'cm' or unitsu = 'centimetres'  then val * 10.0
        when unitsu = 'm'  or unitsu = 'metres' then val * 1000.0
        when unitsu = 'in' or unitsu = 'inch' or unitsu = 'inches' then val * 25.4
        when unitsu = 'feet' then val * 304.8
        else null
    end as answer
    from cte1_common
) 
select round(answer, 0) from cte2_worker
);

create or replace macro convert_to_metres(units varchar, sz decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'mm' or unitsu = 'millimetres' then sz * 1000.0
        when unitsu = 'cm' or unitsu = 'centimetres'  then sz * 100.0
        when unitsu = 'm'  or unitsu = 'metres' then sz
        when unitsu = 'in' or unitsu = 'inch' or unitsu = 'inches' then sz / 39.37
        when unitsu = 'feet' then sz / 3.281
        else null
    end as answer
    from cte1_common
) select try_cast(round(answer, 0) as integer) from cte2_worker
);


create or replace macro convert_to_litres_per_second(units varchar, fl decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'l/s' or unitsu = 'litres per second' then fl
        when unitsu = 'l/min' or unitsu = 'litre per minute' then fl / 60.0
        when unitsu = 'l/hr'  or unitsu = 'litre per hour' then fl / 3600.0
        when unitsu = 'm³/s' or unitsu = 'cubic metre per second' then fl * 1000
        when unitsu = 'm³/h' or unitsu = 'cubic metre per hour' then fl * 3.6
        else null
    end as answer
    from cte1_common
) 
select round(answer, 3) from cte2_worker
);


create or replace macro convert_to_cubic_metres_per_hour(units varchar, fl decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'l/s' or unitsu = 'litres per second' then fl * 3.6
        when unitsu = 'l/min' or unitsu = 'litre per minute' then fl / 16.667
        when unitsu = 'l/hr'  or unitsu = 'litre per hour' then fl / 1000.0
        when unitsu = 'm³/s' or unitsu = 'cubic metre per second' then fl * 3600.0
        when unitsu = 'm³/h' or unitsu = 'cubic metre per hour' then fl
        else null
    end as answer
    from cte1_common
) 
select round(answer, 3) from cte2_worker
);

create or replace macro convert_to_kilowatts(units varchar, pw decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'kw' or unitsu = 'kilowatts' then pw
        when unitsu = 'w' or unitsu = 'watts' then pw / 1000.0
        else null
    end as answer
    from cte1_common
) 
select round(answer, 3) from cte2_worker
);




create or replace macro convert_to_bars(units varchar, val decimal) as (
with cte1_common as (
    select lower(units) as unitsu
), cte2_worker as ( 
    select 
    case 
        when unitsu = 'bars' or unitsu = 'bar' then val
        when unitsu = 'mbars' or unitsu = 'millibar' then val / 1000.0
        else null
    end as answer
    from cte1_common
) 
select round(answer, 0) from cte2_worker
);

