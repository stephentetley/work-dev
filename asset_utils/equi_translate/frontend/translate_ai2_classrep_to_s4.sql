--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--

-- We need to use a worklist that specifies the destination type.
-- Destination type is the user's choice and is not known statically.

-- It is significantly easier to translate between typed equiclasses 
-- than eav representations

-- Change to use prefix aliases so we can order columns to match their definition.
-- Drop LOCATION_ON_SITE, MANUFACTURERS_ASSET_LIFE_YR, MEMO_LINE along with 
-- UNICLASS_CODE and UNICLASS_DESC.

-- Grep for these two to inidicate the completeness of the ruleset:
-- `ai2_classrep.equiclass_source_unknown` = No example translations (no work required)
-- `ai2_classrep.equiclass_todo` = translation rule not written (work required)

--  [new class?] gets `ai2_classrep.equiclass_source_unknown`

.bail on

.print 'ACSTBO'
-- ACSTBO # Boardwalk Access Structure
-- EQUIPMENT: BOARDWALK
-- s4_classrep.equiclass_acstbo <== ai2_classrep.equiclass_boardwalk
insert or replace into s4_classrep.equiclass_acstbo by name
select
    equipment_id:                       t.temp_id, 
    -- NO ATTRIBS
from equi_translate.worklist t
left join ai2_classrep.equiclass_boardwalk t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACSTBO';

.print 'ACSTBR'
-- ACSTBR # Bridge
-- EQUIPMENT: BRIDGE
-- s4_classrep.equiclass_acstbr <== ai2_classrep.equiclass_bridge
insert or replace into s4_classrep.equiclass_acstbr by name
select
    equipment_id:                       t.temp_id, 
    ACST_BRIDGE_CONST_MATERIAL:         t1."BridgeConMatl",
    ACST_BRIDGE_USE:                    t1."BridgeUse",
    ACST_CROSSING_USE:                  t1."Bridge Crossing Use",
    ACST_DECK_SURFACE_MATERIAL:         t1."Bridge Deck Surface Material",
    ACST_EDGE_PROTECTION:               not_applicable(),
    ACST_LENGTH_MM:                     convert_to_millimetres('M', t1."Length (m)"),
    ACST_PARAPET:                       t1."Bridge Parapet",
    ACST_PRIMARY_ACCESS:                t1."Bridge Primary Access",
    ACST_PUBLIC_ACCESS:                 t1."PublicAccess",
    ACST_PUBLIC_HIGHWAY:                t1."Public Highway",
    ACST_SECONDARY_ACCESS:              t1."Bridge Secondary Access",
    ACST_WEIGHT_LIMIT:                  get_weight_limit_tonnes(t1."WeightLimit"),
    ACST_WIDTH_MM:                      convert_to_millimetres('M', t1."Width (m)"),
    ALTERNATIVE_CROSSING:               t1."Bridge Alternative Crossing",
    AVERAGE_PEDESTRIAN_PER_DAY:         t1."Bridge Average Pedestrian Per Day",
    AVERAGE_VEHICLES_PER_DAY:           get_en757_bridge_average_vehicles_per_day(t1."Bridge Average Vehicles Per Day"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_bridge t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACSTBR';

.print 'ACSTLA'
-- ACSTLA # Ladders
-- EQUIPMENT: LADDERS
-- s4_classrep.equiclass_acstla <== ai2_classrep.equiclass_ladders
insert into s4_classrep.equiclass_acstla by name
select
    equipment_id:                       t.temp_id,
    ACST_MATERIAL:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ladders t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACSTLA';


.print 'ACSTRM'
-- ACSTRM # Ramp
-- EQUIPMENT: RAMP
-- s4_classrep.equiclass_acstrm <== ai2_classrep.equiclass_ramp
insert into s4_classrep.equiclass_acstrm by name
select
    equipment_id:                       t.temp_id,
    ACST_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ramp t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACSTRM';


.print 'ACSTST'
-- ACSTST # Stairs
-- EQUIPMENT: STEPS OR STAIRS OR STAIR CASE
-- s4_classrep.equiclass_acstst <== ai2_classrep.equiclass_steps_or_stairs_or_stair_case
insert into s4_classrep.equiclass_acstst by name
select
    equipment_id:                       t.temp_id,
    ACST_CONSTRUCTION_MATERIAL:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_steps_or_stairs_or_stair_case t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACSTST';
-- s4_classrep.equiclass_acstst <== ai2_classrep.equiclass_steps_or_stairs_or_stair_case



.print 'ACTUEH'
-- ACTUEH # Hydraulic Actuator
-- EQUIPMENT: HYDRAULIC ACTUATOR
-- s4_classrep.equiclass_actueh <== ai2_classrep.equiclass_hydraulic_actuator
insert into s4_classrep.equiclass_actueh by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_hydraulic_actuator t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACTUEH';



.print 'ACTUEM'
-- ACTUEM # Electric Motor Actuator
-- EQUIPMENT: ACTUATOR
-- s4_classrep.equiclass_actuem <== ai2_classrep.equiclass_actuator
insert or replace into s4_classrep.equiclass_actuem by name
select
    equipment_id:                       t.temp_id, 
    ACTU_ATEX_CODE:                     not_applicable(),
    ACTU_NUMBER_OF_PHASE:               not_applicable(),
    ACTU_RATED_CURRENT_A:               t1."CurrentIn",
    ACTU_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    ACTU_RATED_VOLTAGE:                 t1."VoltageIn",
    ACTU_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    ACTU_SPEED_RPM:                     t1."Speed(RPM)",
    ACTU_VALVE_TORQUE_NM:               t1."ValveTorque",
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_actuator t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACTUEM';


.print 'ACTUEP'
-- ACTUEP # Pneumatic Actuator
-- EQUIPMENT: PNEUMATIC ACTUATOR
-- s4_classrep.equiclass_actuep <== ai2_classrep.equiclass_pneumatic_actuator
insert or replace into s4_classrep.equiclass_actuep by name
select
    equipment_id:                       t.temp_id, 
    -- NO ATTRIBS
from equi_translate.worklist t
left join ai2_classrep.equiclass_pneumatic_actuator t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ACTUEP';

.print 'AERAHA'
-- AERAHA # Horizontal Aeration Unit
-- EQUIPMENT: AERATION PLANT
-- s4_classrep.equiclass_aeraha <== ai2_classrep.equiclass_aeration_plant
insert into s4_classrep.equiclass_aeraha by name
select
    equipment_id:                       t.temp_id,
    AERA_DIAMETER_MM:                   null,
    AERA_RATED_POWER_KW:                null,
    AERA_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_aeration_plant t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AERAHA';

.print 'AERASD'
-- AERASD # Submerged Aeration Diffuser
-- EQUIPMENT: DIFFUSERS
-- s4_classrep.equiclass_aerasd <== ai2_classrep.equiclass_diffusers
insert into s4_classrep.equiclass_aerasd by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_diffusers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AERASD';


.print 'AERAVA'
-- AERAVA # Vertical Aeration Unit
-- EQUIPMENT: AERATION PLANT
-- s4_classrep.equiclass_aerava <== ai2_classrep.equiclass_aeration_plant
insert into s4_classrep.equiclass_aerava by name
select
    equipment_id:                       t.temp_id,
    AERA_DIAMETER_MM:                   null,
    AERA_RATED_POWER_KW:                null,
    AERA_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_aeration_plant t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AERAVA';


.print 'AGITAG'
-- AGITAG # Agitation or Vibration Device
-- EQUIPMENT: VIBRATORS
-- s4_classrep.equiclass_agitag <== ai2_classrep.equiclass_vibrators
insert into s4_classrep.equiclass_agitag by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_vibrators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AGITAG';


.print 'AIRCON'
-- AIRCON # Air Conditioning Unit
-- EQUIPMENT: AIR CONDITIONING SYSTEM
-- s4_classrep.equiclass_aircon <== ai2_classrep.equiclass_air_conditioning_system
insert into s4_classrep.equiclass_aircon by name
select
    equipment_id:                       t.temp_id,
    AIRC_RATED_CURRENT_A:               null,
    AIRC_RATED_POWER_KW:                null,
    AIRC_RATED_VOLTAGE:                 null,
    AIRC_RATED_VOLTAGE_UNITS:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_air_conditioning_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AIRCON';


.print 'AIRDDU'
-- AIRDDU # Dessicant Air Drying Unit
-- EQUIPMENT: COMPRESSED AIR DRIER
-- s4_classrep.equiclass_airddu <== ai2_classrep.equiclass_compressed_air_drier 
insert into s4_classrep.equiclass_airddu by name
select
    equipment_id:                       t.temp_id,
    AIRD_DISCHARGE_SIZE_MM:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_drier  t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AIRDDU';

.print 'AIRDME'
-- AIRDME # Membrane Air Drying Unit
-- EQUIPMENT: COMPRESSED AIR DRIER / No examples exist
-- s4_classrep.equiclass_airdme <== ai2_classrep.equiclass_compressed_air_drier 
insert into s4_classrep.equiclass_airdme by name
select
    equipment_id:                       t.temp_id,
    AIRD_DISCHARGE_SIZE_MM:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_drier  t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AIRDME';

.print 'AIRDRU'
-- AIRDRU # Refrigerant Air Drying Unit
-- EQUIPMENT: COMPRESSED AIR DRIER
-- s4_classrep.equiclass_airdru <== ai2_classrep.equiclass_compressed_air_drier
insert into s4_classrep.equiclass_airdru by name
select
    equipment_id:                       t.temp_id,
    AIRD_DISCHARGE_SIZE_MM:             null,
    SPECIFIC_MODEL:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_drier t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'AIRDRU';


.print 'ALAMCC'
-- ALAMCC # CCTV Camera
-- EQUIPMENT: CCTV EQUIPMENT
-- s4_classrep.equiclass_alamcc <== ai2_classrep.equiclass_cctv_equipment
insert into s4_classrep.equiclass_alamcc by name
select
    equipment_id:                       t.temp_id,
    ALAM_RATED_VOLTAGE:                 null,
    ALAM_RATED_VOLTAGE_UNITS:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_cctv_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ALAMCC';




.print 'ALAMFS'
-- ALAMFS # Fire Alarm System
-- EQUIPMENT: FIRE ALARM
-- s4_classrep.equiclass_alamfs <== ai2_classrep.equiclass_fire_alarm
insert or replace into s4_classrep.equiclass_alamfs by name
select
    equipment_id:                       t.temp_id,
    ALAM_BATTERY_CAPACITY_AH:           not_applicable(),
    ALAM_INPUT_VOLTAGE:                 not_applicable(),
    ALAM_INPUT_VOLTAGE_UNITS:           not_applicable(),
    ALAM_NUMBER_OF_HEAT_SENSORS:        t1."No of Heat Sensors",
    ALAM_NUMBER_OF_ION_SENSORS:         t1."No of ion sensors",
    ALAM_NUMBER_OF_MCP_UNITS:           t1."No of MCP Units",
    ALAM_NUMBER_OF_OPTICAL_SENSORS:     t1."No of Ottical Sensors",
    ALAM_NUMBER_OF_ZONES:               t1."No of Zones",
    ALAM_RATED_CURRENT_A:               not_applicable(),
    ALAM_TELEMETERED:                   not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_fire_alarm t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ALAMFS';


.print 'ALAMIA'
-- ALAMIA # Intruder Alarm
-- EQUIPMENT: BURGLAR ALARM
-- s4_classrep.equiclass_alamia <== ai2_classrep.equiclass_burglar_alarm
insert or replace into s4_classrep.equiclass_alamia by name
select
    equipment_id:                       t.temp_id, 
    ALAM_INPUT_VOLTAGE:                 t1."VoltageIn",
    ALAM_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_burglar_alarm t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ALAMIA';


.print 'ANALAL'
-- ANALAL # Aluminium (Ion) Analyser
-- EQUIPMENT: ALUMINIUM INSTRUMENT
-- s4_classrep.equiclass_analal <== ai2_classrep.equiclass_aluminium_instrument
insert into s4_classrep.equiclass_analal by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_aluminium_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALAL';


-- s4_classrep.equiclass_analal <== ai2_classrep.

.print 'ANALAM'
-- ANALAM # Ammonia (Ion) Analyser
-- EQUIPMENT: AMMONIA INSTRUMENT
-- s4_classrep.equiclass_analam <== ai2_classrep.equiclass_ammonia_instrument
insert or replace into s4_classrep.equiclass_analam by name
select
    equipment_id:                       t.temp_id, 
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     t1."Rangemax",
    ANAL_RANGE_MIN:                     t1."Rangemin",
    ANAL_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ammonia_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALAM';


.print 'ANALCD'
-- ANALCD # Chemical Oxygen Demand Analyser
-- EQUIPMENT: DISSOLVED OXYGEN INSTRUMENT
-- s4_classrep.equiclass_analcd <== ai2_classrep.equiclass_dissolved_oxygen_instrument
insert into s4_classrep.equiclass_analcd by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_dissolved_oxygen_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALCD';

.print 'ANALCL'
-- ANALCL # Chlorine (Ion) Analyser
-- EQUIPMENT: CHLORINE INSTRUMENT
-- s4_classrep.equiclass_analcl <== ai2_classrep.equiclass_chlorine_instrument
insert into s4_classrep.equiclass_analcl by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_chlorine_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALCL';



.print 'ANALCO'
-- ANALCO # Conductivity (in fluid) Analyser
-- EQUIPMENT: CONDUCTIVITY INSTRUMENT
-- s4_classrep.equiclass_analco <== ai2_classrep.equiclass_conductivity_instrument
insert into s4_classrep.equiclass_analco by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_conductivity_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALCO';


.print 'ANALDE'
-- ANALDE # Density Analyser
-- EQUIPMENT: DENSITY INSTRUMENT
-- s4_classrep.equiclass_analde <== ai2_classrep.equiclass_density_instrument
insert into s4_classrep.equiclass_analde by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_density_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALDE';


.print 'ANALDO'
-- ANALDO # Dissolved Oxygen Analyser
-- EQUIPMENT: DISSOLVED OXYGEN INSTRUMENT
-- s4_classrep.equiclass_analdo <== ai2_classrep.equiclass_dissolved_oxygen_instrument
insert into s4_classrep.equiclass_analdo by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_dissolved_oxygen_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALDO';

.print 'ANALFE'
-- ANALFE # Iron (Ion) Analyser
-- EQUIPMENT: IRON INSTRUMENTS
-- s4_classrep.equiclass_analfe <== ai2_classrep.equiclass_iron_instruments
insert into s4_classrep.equiclass_analfe by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_iron_instruments t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALFE';

.print 'ANALFG'
-- ANALFG # Flue Gas Emissions Analyser
-- EQUIPMENT: FIXED GAS DETECTORS/MONITORS
-- s4_classrep.equiclass_analfg <== ai2_classrep.equiclass_fixed_gas_detectors_monitors
insert into s4_classrep.equiclass_analfg by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fixed_gas_detectors_monitors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALFG';

.print 'ANALFS'
-- ANALFS # Analyser Flow Cell
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_analfs <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_analfs by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALFS';

.print 'ANALGA'
-- ANALGA # Gas Composition Analyser
-- EQUIPMENT: FIXED GAS DETECTORS/MONITORS
-- s4_classrep.equiclass_analga <== ai2_classrep.equiclass_fixed_gas_detectors_monitors
insert into s4_classrep.equiclass_analga by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fixed_gas_detectors_monitors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGA';


.print 'ANALGC'
-- ANALGC # CO Gas Analyser Module
-- EQUIPMENT: CARBON MONOXIDE GAS INSTRUMENT
-- s4_classrep.equiclass_analgc <== ai2_classrep.equiclass_carbon_monoxide_gas_instrument
insert into s4_classrep.equiclass_analgc by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_carbon_monoxide_gas_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGC';


.print 'ANALGE'
-- ANALGE # H2S Gas Analyser Module
-- EQUIPMENT: HYDROGEN SULPHIDE INSTRUMENT
-- s4_classrep.equiclass_analge <== ai2_classrep.equiclass_hydrogen_sulphide_instrument
insert into s4_classrep.equiclass_analge by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_hydrogen_sulphide_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGE';

.print 'ANALGH'
-- ANALGH # H2 Gas Analyser Module
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_analgh <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_analgh by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     not_applicable(),
    ANAL_RANGE_MIN:                     not_applicable(),
    ANAL_RANGE_UNITS:                   not_applicable(),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGH';

.print 'ANALGM'
-- ANALGM # CH4 Gas Analyser Module
-- EQUIPMENT: METHANE GAS INSTRUMENT
-- s4_classrep.equiclass_analgm <== ai2_classrep.equiclass_methane_gas_instrument
insert into s4_classrep.equiclass_analgm by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_methane_gas_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGM';

.print 'ANALGS'
-- ANALGS # SO2 Gas Analyser Module
-- EQUIPMENT: SULPHUR DIOXIDE GAS INSTRUMENT
-- s4_classrep.equiclass_analgs <== ai2_classrep.equiclass_sulphur_dioxide_gas_instrument
insert into s4_classrep.equiclass_analgs by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_sulphur_dioxide_gas_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALGS';

.print 'ANALHA'
-- ANALHA # Water Hardness Analyser
-- EQUIPMENT: WATER HARDNESS INSTRUMENT
-- s4_classrep.equiclass_analha <== ai2_classrep.equiclass_water_hardness_instrument
insert into s4_classrep.equiclass_analha by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_water_hardness_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALHA';

.print 'ANALMN'
-- ANALMN # Manganese (Ion) Analyser
-- EQUIPMENT: MANGANESE ANALYSER
-- s4_classrep.equiclass_analmn <== ai2_classrep.equiclass_manganese_analyser
insert into s4_classrep.equiclass_analmn by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_manganese_analyser t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALMN';


.print 'ANALNI'
-- ANALNI # Nitrous Oxide Analyser
-- EQUIPMENT: NITROUS OXIDE GAS INSTRUMENT [new class?]
-- s4_classrep.equiclass_analni <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_analni by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     not_applicable(),
    ANAL_RANGE_MIN:                     not_applicable(),
    ANAL_RANGE_UNITS:                   not_applicable(),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   not_applicable(),
    ANAL_TRANSDUCER_MODEL:              not_applicable(),
    ANAL_TRANSDUCER_SERIAL_NO:          not_applicable(),
    ANAL_TRANSMITTER_MODEL:             not_applicable(),
    ANAL_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALNI';


.print 'ANALNO'
-- ANALNO # Nitrate (Ion) Analyser
-- EQUIPMENT: NITRATE INSTRUMENT
-- s4_classrep.equiclass_analno <== ai2_classrep.equiclass_nitrate_instrument
insert or replace into s4_classrep.equiclass_analno by name
select
    equipment_id:                       t.temp_id, 
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     t1."Rangemax",
    ANAL_RANGE_MIN:                     t1."Rangemin",
    ANAL_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_nitrate_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALNO';

.print 'ANALO2'
-- ANALO2 # Oxygen Gas Analyser
-- EQUIPMENT: OXYGEN INSTRUMENT
-- s4_classrep.equiclass_analo2 <== ai2_classrep.equiclass_oxygen_instrument
insert into s4_classrep.equiclass_analo2 by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_oxygen_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALO2';

.print 'ANALO3'
-- ANALO3 # Ozone Gas Analyser
-- EQUIPMENT: OZONE INSTRUMENT
-- s4_classrep.equiclass_analo3 <== ai2_classrep.equiclass_ozone_instrument
insert into s4_classrep.equiclass_analo3 by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_SPECIFIC_ORDER_CODE:           null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ozone_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALO3';

.print 'ANALOZ'
-- ANALOZ # Dissolved Ozone in Water Analyser
-- EQUIPMENT: OZONE INSTRUMENT
-- s4_classrep.equiclass_analoz <== ai2_classrep.equiclass_ozone_instrument
insert into s4_classrep.equiclass_analoz by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ozone_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALOZ';


.print 'ANALPA'
-- ANALPA # Particle Count Analyser
-- EQUIPMENT: LASER PARTICLE DETECTOR
-- s4_classrep.equiclass_analpa <== ai2_classrep.equiclass_laser_particle_detector
insert into s4_classrep.equiclass_analpa by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_PARTICLE_SIZE_FILTER_UM:       null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_laser_particle_detector t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALPA';



.print 'ANALPB'
-- ANALPB # Lead (Ion) Analyser
-- EQUIPMENT: PH INSTRUMENT
-- s4_classrep.equiclass_analpb <== ai2_classrep.equiclass_ph_instrument
insert into s4_classrep.equiclass_analpb by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ph_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALPB';

.print 'ANALPH'
-- ANALPH # pH (Proportion Hydrogen) Analyser
-- EQUIPMENT: PH INSTRUMENT
-- s4_classrep.equiclass_analph <== ai2_classrep.equiclass_ph_instrument
insert or replace into s4_classrep.equiclass_analph by name
select
    equipment_id:                       t.temp_id, 
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     t1."Rangemax",
    ANAL_RANGE_MIN:                     t1."Rangemin",
    ANAL_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    ANAL_TRANSDUCER_MODEL:              not_applicable(),
    ANAL_TRANSDUCER_SERIAL_NO:          not_applicable(),
    ANAL_TRANSMITTER_MODEL:             not_applicable(),
    ANAL_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ph_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALPH';


.print 'ANALPO'
-- ANALPO # Water Pollution Analyser
-- EQUIPMENT: POLLUTION INSTRUMENT
-- s4_classrep.equiclass_analpo <== ai2_classrep.equiclass_pollution_instrument
insert into s4_classrep.equiclass_analpo by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_pollution_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALPO';


.print 'ANALPP'
-- ANALPP # Phosphate (Ion) Analyser
-- EQUIPMENT: PHOSPHATE INSTRUMENT
-- s4_classrep.equiclass_analpp <== ai2_classrep.equiclass_phosphate_instrument
insert into s4_classrep.equiclass_analpp by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_phosphate_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALPP';

.print 'ANALRO'
-- ANALRO # Reduction - Oxidation (REDOX) Analyser
-- EQUIPMENT: REDOX INSTRUMENT
-- s4_classrep.equiclass_analro <== ai2_classrep.equiclass_redox_instrument
insert into s4_classrep.equiclass_analro by name
select
    equipment_id:                       t.temp_id,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_SIGNAL_TYPE:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_redox_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALRO';

.print 'ANALSI'
-- ANALSI # Siloxane in Gas Analyser
-- EQUIPMENT: SILOXANE IN GAS INSTRUMENT
-- s4_classrep.equiclass_analsi <== ai2_classrep.equiclass_siloxane_in_gas_instrument
insert into s4_classrep.equiclass_analsi by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_siloxane_in_gas_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALSI';

.print 'ANALSS'
-- ANALSS # Suspended and Dry Solids Analyser
-- EQUIPMENT: SUSPENDED SOLID INSTRUMENT
-- s4_classrep.equiclass_analss <== ai2_classrep.equiclass_suspended_solid_instrument
insert into s4_classrep.equiclass_analss by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_suspended_solid_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALSS';


.print 'ANALTB'
-- ANALTB # Turbidity in Fluid Analyser
-- EQUIPMENT: TURBIDITY INSTRUMENT
-- s4_classrep.equiclass_analtb <== ai2_classrep.equiclass_turbidity_instrument
insert or replace into s4_classrep.equiclass_analtb by name
select
    equipment_id:                       t.temp_id, 
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     t1."Rangemax",
    ANAL_RANGE_MIN:                     t1."Rangemin",
    ANAL_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    ANAL_TRANSDUCER_MODEL:              not_applicable(),
    ANAL_TRANSDUCER_SERIAL_NO:          not_applicable(),
    ANAL_TRANSMITTER_MODEL:             not_applicable(),
    ANAL_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_turbidity_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALTB';


.print 'ANALUT'
-- ANALUT # UV Transmittance Analyser
-- EQUIPMENT: UV TRANSMITTANCE INSTRUMENT
-- s4_classrep.equiclass_analut <== ai2_classrep.equiclass_uv_transmittance_instrument
insert or replace into s4_classrep.equiclass_analut by name
select
    equipment_id:                       t.temp_id, 
    ANAL_INSTRUMENT_POWER_W:            not_applicable(),
    ANAL_RANGE_MAX:                     t1."Rangemax",
    ANAL_RANGE_MIN:                     t1."Rangemin",
    ANAL_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    ANAL_RATED_VOLTAGE:                 not_applicable(),
    ANAL_RATED_VOLTAGE_UNITS:           not_applicable(),
    ANAL_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    ANAL_TRANSDUCER_MODEL:              not_applicable(),
    ANAL_TRANSDUCER_SERIAL_NO:          not_applicable(),
    ANAL_TRANSMITTER_MODEL:             not_applicable(),
    ANAL_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_uv_transmittance_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALUT';


.print 'ANALUV'
-- ANALUV # UV Absorbtion (254) Analyser
-- EQUIPMENT: UV EQUIPMENT
-- s4_classrep.equiclass_analuv <== ai2_classrep.equiclass_uv_equipment
insert into s4_classrep.equiclass_analuv by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    ANAL_TRANSDUCER_MODEL:              null,
    ANAL_TRANSDUCER_SERIAL_NO:          null,
    ANAL_TRANSMITTER_MODEL:             null,
    ANAL_TRANSMITTER_SERIAL_NO:         null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_uv_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALUV';


.print 'ANALWC'
-- ANALWC # Water Colour Analyser
-- EQUIPMENT: COLOUR INSTRUMENT
-- s4_classrep.equiclass_analwc <== ai2_classrep.equiclass_colour_instrument
insert into s4_classrep.equiclass_analwc by name
select
    equipment_id:                       t.temp_id,
    ANAL_INSTRUMENT_POWER_W:            null,
    ANAL_RANGE_MAX:                     null,
    ANAL_RANGE_MIN:                     null,
    ANAL_RANGE_UNITS:                   null,
    ANAL_RATED_VOLTAGE:                 null,
    ANAL_RATED_VOLTAGE_UNITS:           null,
    ANAL_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_colour_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ANALWC';

.print 'BARREP'
-- BARREP # Edge Protection
-- EQUIPMENT: EDGE PROTECTION
-- s4_classrep.equiclass_barrep <== ai2_classrep.equiclass_edge_protection
insert into s4_classrep.equiclass_barrep by name
select
    equipment_id:                       t.temp_id,
    BARR_HANDRAILS:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_edge_protection t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BARREP';


.print 'BARRFN'
-- BARRFN # Fence
-- EQUIPMENT: FENCE
-- s4_classrep.equiclass_barrfn <== ai2_classrep.equiclass_fence
insert into s4_classrep.equiclass_barrfn by name
select
    equipment_id:                       t.temp_id,
    BARR_FENCE_MATERIAL:                null,
    BARR_FENCE_TYPE:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fence t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BARRFN';



.print 'BARRWA'
-- BARRWA # Wall
-- EQUIPMENT: HEADWALL
-- s4_classrep.equiclass_barrwa <== ai2_classrep.equiclass_headwall
insert into s4_classrep.equiclass_barrwa by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_headwall t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BARRWA';


.print 'BHLEWL'
-- BHLEWL # Borehole Well
-- EQUIPMENT: BOREHOLE
-- s4_classrep.equiclass_bhlewl <== ai2_classrep.equiclass_borehole
insert into s4_classrep.equiclass_bhlewl by name
select
    equipment_id:                       t.temp_id,
    BHLE_BH_DIAMETER_M:                 null,
    BHLE_DRILLED_BH_DEPTH_M:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_borehole t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BHLEWL';

.print 'BIOFLD'
-- BIOFLD # Linear Distributor
-- EQUIPMENT: DISTRIBUTORS
-- s4_classrep.equiclass_biofld <== ai2_classrep.equiclass_distributors
insert into s4_classrep.equiclass_biofld by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_distributors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BIOFLD';



.print 'BIOFRD'
-- BIOFRD # Rotary Distributor
-- EQUIPMENT: DISTRIBUTORS
-- s4_classrep.equiclass_biofrd <== ai2_classrep.equiclass_distributors
insert or replace into s4_classrep.equiclass_biofrd by name
select
    equipment_id:                       t.temp_id, 
    -- NO ATTRIBS
from equi_translate.worklist t
left join ai2_classrep.equiclass_distributors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BIOFRD';


.print 'BIOFTD'
-- BIOFTD # Tipper Distributor
-- EQUIPMENT: DISTRIBUTORS
-- s4_classrep.equiclass_bioftd <== ai2_classrep.equiclass_distributors
insert into s4_classrep.equiclass_bioftd by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_distributors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BIOFTD';


.print 'BLDGBU'
-- BLDGBU # Building
-- EQUIPMENT: CONTROL BUILDING
-- s4_classrep.equiclass_bldgbu <== ai2_classrep.equiclass_control_building
insert into s4_classrep.equiclass_bldgbu by name
select
    equipment_id:                       t.temp_id,
    BLDG_AREA_M2:                       null,
    BLDG_CAT_FLAP_AVAILABLE:            null,
    BLDG_CONSTRUCTION_MATERIAL:         null,
    BLDG_HEIGHT_M:                      null,
    BLDG_NUMBER_OF_FLOORS:              null,
    BLDG_ROOF_MATERIAL:                 null,
    BLDG_WALL_MATERIAL:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_control_building t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLDGBU';


.print 'BLOWAB'
-- BLOWAB # Air Blast Cleaning System
-- EQUIPMENT: AIR AUTO CLEANER
-- s4_classrep.equiclass_blowab <== ai2_classrep.equiclass_air_auto_cleaner
insert or replace into s4_classrep.equiclass_blowab by name
select
    equipment_id:                      t.temp_id, 
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:    not_applicable(),
    BLOW_RATED_POWER_KW:               convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    BLOW_RATED_SPEED_RPM:              not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_air_auto_cleaner t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWAB';


.print 'BLOWCB'
-- BLOWCB # Centrifugal Blower
-- EQUIPMENT: BLOWERS
-- s4_classrep.equiclass_blowcb <== ai2_classrep.equiclass_blowers
insert or replace into s4_classrep.equiclass_blowcb by name
select
    equipment_id:                      t.temp_id, 
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:    convert_to_cubic_metres_per_hour(t1."FlowUnits", t1."Flow"),
    BLOW_RATED_POWER_KW:               convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    BLOW_RATED_SPEED_RPM:              t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWCB';

.print 'BLOWDI'
-- BLOWDI # Diaphragm Blower
-- EQUIPMENT: BLOWERS
-- s4_classrep.equiclass_blowdi <== ai2_classrep.equiclass_blowers
insert into s4_classrep.equiclass_blowdi by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     null,
    BLOW_RATED_POWER_KW:                null,
    BLOW_RATED_VOLTAGE:                 null,
    BLOW_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWDI';



.print 'BLOWHB'
-- BLOWHB # Hybrid Blower
-- EQUIPMENT: BLOWERS
-- s4_classrep.equiclass_blowhb <== ai2_classrep.equiclass_blowers
insert into s4_classrep.equiclass_blowhb by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     null,
    BLOW_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWHB';

.print 'BLOWRC'
-- BLOWRC # Rotary Claw Blower
-- BLOWHB # Hybrid Blower
-- s4_classrep.equiclass_blowrc <== ai2_classrep.equiclass_blowers
insert into s4_classrep.equiclass_blowrc by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     null,
    BLOW_RATED_POWER_KW:                null,
    BLOW_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWRC';


.print 'BLOWRL'
-- BLOWRL # Rotary Lobe Blower
-- BLOWHB # Hybrid Blower
-- s4_classrep.equiclass_blowrl <== ai2_classrep.equiclass_blowers
insert into s4_classrep.equiclass_blowrl by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     null,
    BLOW_RATED_POWER_KW:                null,
    BLOW_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWRL';


.print 'BLOWRV'
-- BLOWRV # Rotary Vane Blower
-- BLOWHB # Hybrid Blower
-- s4_classrep.equiclass_blowrv <== ai2_classrep.equiclass_blowers
insert into s4_classrep.equiclass_blowrv by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     null,
    BLOW_RATED_POWER_KW:                null,
    BLOW_RATED_SPEED_RPM:               null,
    SPECIFIC_MODEL:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWRV';


.print 'BLOWSC'
-- BLOWSC # Side Channel Blower
-- EQUIPMENT: BLOWERS
-- s4_classrep.equiclass_blowsc <== ai2_classrep.equiclass_blowers
insert or replace into s4_classrep.equiclass_blowsc by name
select
    equipment_id:                       t.temp_id,
    BLOW_FLOW_CUBIC_METRE_PER_HOUR:     convert_to_cubic_metres_per_hour(t1."FlowUnits", t1."Flow"),
    BLOW_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    BLOW_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_blowers t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BLOWSC';

.print 'BRKEDR'
-- BRKEDR # Drum Brake
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_brkedr <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_brkedr by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BRKEDR';


.print 'BSINDB'
-- BSINDB # Detention Basin
-- EQUIPMENT: DETENTION BASIN (DRY POND)
-- s4_classrep.equiclass_bsindb <== ai2_classrep.equiclass_detention_basin_dry_pond
insert into s4_classrep.equiclass_bsindb by name
select
    equipment_id:                       t.temp_id,
    BSIN_DESIGN_VOLUME_M3:              null,
    BSIN_MAX_VOLUME_M3:                 null,
    REG_UNDER_RES_ACT_1975:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_detention_basin_dry_pond t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BSINDB';


.print 'BSINRB'
-- BSINRB # Retention Basin
-- EQUIPMENT: RETENTION BASIN (WET POND)
-- s4_classrep.equiclass_bsinrb <== ai2_classrep.equiclass_retention_basin_wet_pond
insert into s4_classrep.equiclass_bsinrb by name
select
    equipment_id:                       t.temp_id,
    AUTO_EMPTY:                         null,
    BSIN_CAPACITY_M3:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_retention_basin_wet_pond t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BSINRB';


.print 'BURNGA'
-- BURNGA # Gas Burner
-- EQUIPMENT: BURNER
-- s4_classrep.equiclass_burnga <== ai2_classrep.equiclass_burner
insert into s4_classrep.equiclass_burnga by name
select
    equipment_id:                       t.temp_id,
    BURN_RATED_TEMPERATURE_DEG_C:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_burner t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BURNGA';


.print 'BURNOI'
-- BURNOI # Oil Burner
-- EQUIPMENT: BURNER
-- s4_classrep.equiclass_burnoi <== ai2_classrep.equiclass_burner
insert into s4_classrep.equiclass_burnoi by name
select
    equipment_id:                       t.temp_id,
    BURN_RATED_TEMPERATURE_DEG_C:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_burner t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BURNOI';


.print 'BUSBUN'
-- BUSBUN # Busbar Unit
-- EQUIPMENT: BUS BAR UNIT
-- s4_classrep.equiclass_busbun <== ai2_classrep.equiclass_bus_bar_unit
insert into s4_classrep.equiclass_busbun by name
select
    equipment_id:                       t.temp_id,
    BUSB_FAULT_RATING_KA:               null,
    BUSB_NUMBER_OF_PHASE:               null,
    BUSB_RATED_CURRENT_A:               null,
    BUSB_RATED_VOLTAGE:                 null,
    BUSB_RATED_VOLTAGE_UNITS:           null,
    BUSB_SLD_REF_NO:                    null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_bus_bar_unit t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'BUSBUN';



.print 'CARPRK'
-- CARPRK # Car Park
-- EQUIPMENT: CAR PARK
-- s4_classrep.equiclass_carprk <== ai2_classrep.equiclass_car_park
insert into s4_classrep.equiclass_carprk by name
select
    equipment_id:                       t.temp_id,
    CARP_AREA_M2:                       null,
    CARP_GATE_PRESENT:                  null,
    CARP_HEIGHT_BARRIER_PRESENT:        null,
    CARP_NO_OF_EQUESTRIAN_SPACES:       null,
    CARP_NUMBER_OF_COACH_SPACES:        null,
    CARP_NUMBER_OF_DISABLED_SPACES:     null,
    CARP_NUMBER_OF_SPACES:              null,
    CARP_SURFACE_TYPE:                  null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_car_park t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CARPRK';


.print 'CASEBH'
-- CASEBH # Borehole Lining
-- EQUIPMENT: BOREHOLE LINING
-- s4_classrep.equiclass_casebh <== ai2_classrep.equiclass_borehole_lining
insert into s4_classrep.equiclass_casebh by name
select
    equipment_id:                       t.temp_id,
    CASE_DEPTH_M:                       null,
    CASE_INTERNAL_DIAMETER_M:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_borehole_lining t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CASEBH';


.print 'CATHPR'
-- CATHPR # Cathodic Protection
-- EQUIPMENT: CATHODIC PROTECTION
-- s4_classrep.equiclass_cathpr <== ai2_classrep.equiclass_cathodic_protection
insert into s4_classrep.equiclass_cathpr by name
select
    equipment_id:                       t.temp_id,
    CATH_RATED_CURRENT_A:               null,
    CATH_RATED_VOLTAGE:                 null,
    CATH_RATED_VOLTAGE_UNITS:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_cathodic_protection t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CATHPR';



.print 'CCBKAC'
-- CCBKAC # Air Circuit Breaker
-- EQUIPMENT: AIR CIRCUIT BREAKER
-- s4_classrep.equiclass_ccbkac <== ai2_classrep.equiclass_air_circuit_breaker
insert into s4_classrep.equiclass_ccbkac by name
select
    equipment_id:                       t.temp_id,
    CCBK_FAULT_RATING_KA:               null,
    CCBK_MOVEABLE_SERIAL_NO:            null,
    CCBK_NUMBER_OF_PHASE:               null,
    CCBK_NUMBER_OF_POLES:               null,
    CCBK_RATED_CURRENT_A:               null,
    CCBK_RATED_VOLTAGE:                 null,
    CCBK_RATED_VOLTAGE_UNITS:           null,
    CCBK_SLD_REF_NO:                    null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_air_circuit_breaker t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKAC';


.print 'CCBKMC'
-- CCBKMC # Moulded Case Circuit Breaker
-- EQUIPMENT: MOULDED CASE CIRCUIT BREAKER (MCCB)
-- s4_classrep.equiclass_ccbkmc <== ai2_classrep.equiclass_moulded_case_circuit_breaker_mccb
insert into s4_classrep.equiclass_ccbkmc by name
select
    equipment_id:                       t.temp_id,
    CCBK_FAULT_RATING_KA:               null,
    CCBK_NUMBER_OF_PHASE:               null,
    CCBK_NUMBER_OF_POLES:               null,
    CCBK_RATED_CURRENT_A:               null,
    CCBK_RATED_VOLTAGE:                 null,
    CCBK_RATED_VOLTAGE_UNITS:           null,
    CCBK_SLD_REF_NO:                    null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_moulded_case_circuit_breaker_mccb t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKMC';


.print 'CCBKMI'
-- CCBKMI # Miniature Circuit Breaker
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_ccbkmi <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_ccbkmi by name
select
    equipment_id:                       t.temp_id,
    CCBK_FUSE_RATING_A:                 not_applicable(),
    CCBK_NUMBER_OF_PHASE:               not_applicable(),
    CCBK_RATED_CURRENT_A:               not_applicable(),
    CCBK_RATED_VOLTAGE:                 not_applicable(),
    CCBK_RATED_VOLTAGE_UNITS:           not_applicable(),
    CCBK_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKMI';


.print 'CCBKOC'
-- CCBKOC # Oil Circuit Breaker
-- EQUIPMENT: OIL CIRCUIT BREAKER
-- s4_classrep.equiclass_ccbkoc <== ai2_classrep.equiclass_oil_circuit_breaker
insert into s4_classrep.equiclass_ccbkoc by name
select
    equipment_id:                       t.temp_id,
    CCBK_FAULT_RATING_KA:               null,
    CCBK_MOVEABLE_SERIAL_NO:            null,
    CCBK_NUMBER_OF_POLES:               null,
    CCBK_RATED_CURRENT_A:               null,
    CCBK_RATED_VOLTAGE:                 null,
    CCBK_RATED_VOLTAGE_UNITS:           null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_oil_circuit_breaker t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKOC';


.print 'CCBKRC'
-- CCBKRC # Residual Current Circuit Breaker
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_ccbkrc <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_ccbkrc by name
select
    equipment_id:                       t.temp_id,
    CCBK_NUMBER_OF_PHASE:               not_applicable(),
    CCBK_RATED_CURRENT_A:               not_applicable(),
    CCBK_RATED_CURRENT_MA:              not_applicable(),
    CCBK_RATED_VOLTAGE:                 not_applicable(),
    CCBK_RATED_VOLTAGE_UNITS:           not_applicable(),
    CCBK_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKRC';


.print 'CCBKSF'
-- CCBKSF # SF6 Circuit Breaker
-- EQUIPMENT: HV SF6 CIRCUIT BREAKER
-- s4_classrep.equiclass_ccbksf <== ai2_classrep.equiclass_hv_sf6_circuit_breaker
insert into s4_classrep.equiclass_ccbksf by name
select
    equipment_id:                       t.temp_id,
    CCBK_FAULT_RATING_KA:               null,
    CCBK_NUMBER_OF_POLES:               null,
    CCBK_RATED_CURRENT_A:               null,
    CCBK_RATED_VOLTAGE:                 null,
    CCBK_RATED_VOLTAGE_UNITS:           null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_hv_sf6_circuit_breaker t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKSF';


.print 'CCBKVC'
-- CCBKVC # Vacuum Circuit Breaker
-- EQUIPMENT: VACUUM CIRCUIT BREAKER
-- s4_classrep.equiclass_ccbkvc <== ai2_classrep.equiclass_vacuum_circuit_breaker
insert into s4_classrep.equiclass_ccbkvc by name
select
    equipment_id:                       t.temp_id,
    CCBK_FAULT_RATING_KA:               null,
    CCBK_MOUNTING_TYPE:                 null,
    CCBK_NUMBER_OF_POLES:               null,
    CCBK_RATED_CURRENT_A:               null,
    CCBK_RATED_VOLTAGE:                 null,
    CCBK_RATED_VOLTAGE_UNITS:           null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_vacuum_circuit_breaker t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CCBKVC';


.print 'CENGDE'
-- CENGDE # Diesel Engine
-- EQUIPMENT: ENGINES
-- s4_classrep.equiclass_cengde <== ai2_classrep.equiclass_engines
insert into s4_classrep.equiclass_cengde by name
select
    equipment_id:                       t.temp_id,
    CENG_RATED_POWER_KVA:               null,
    CENG_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_engines t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CENGDE';



.print 'CENGGE'
-- CENGGE # Gas Engine
-- EQUIPMENT: ENGINES
-- s4_classrep.equiclass_cengge <== ai2_classrep.equiclass_engines
insert into s4_classrep.equiclass_cengge by name
select
    equipment_id:                       t.temp_id,
    CENG_RATED_POWER_KVA:               null,
    CENG_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_engines t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CENGGE';



.print 'CENGPE'
-- CENGPE # Petrol Engine
-- EQUIPMENT: ENGINES
-- s4_classrep.equiclass_cengpe <== ai2_classrep.equiclass_engines
insert into s4_classrep.equiclass_cengpe by name
select
    equipment_id:                       t.temp_id,
    CENG_RATED_POWER_KVA:               null,
    CENG_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_engines t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CENGPE';


.print 'CFUGCE'
-- CFUGCE # Centrifuge
-- EQUIPMENT: CENTRIFUGE
-- s4_classrep.equiclass_cfugce <== ai2_classrep.equiclass_centrifuge
insert into s4_classrep.equiclass_cfugce by name
select
    equipment_id:                       t.temp_id,
    CFUG_RATED_SPEED_RPM:               null,
    CFUG_THROUGHPUT_METRE_PER_HOUR:     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_centrifuge t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CFUGCE';


.print 'CHAMBR'
-- CHAMBR # Chamber
-- EQUIPMENT: CHAMBER
-- s4_classrep.equiclass_chambr <== ai2_classrep.equiclass_chamber
insert into s4_classrep.equiclass_chambr by name
select
    equipment_id:                       t.temp_id,
    CHAM_CONSTRUCTION_MATERIAL:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_chamber t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CHAMBR';


.print 'CHILWA'
-- CHILWA # Water Chiller
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_chilwa <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_chilwa by name
select
    equipment_id:                       t.temp_id,
    CHIL_RATED_POWER_KW:                not_applicable(),
    CHIL_RATED_VOLTAGE:                 not_applicable(),
    CHIL_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CHILWA';


.print 'COMPCO'
-- COMPCO # Centrifugal Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_compco <== ai2_classrep.equiclass_compressed_air_equipment
insert into s4_classrep.equiclass_compco by name
select
    equipment_id:                       t.temp_id,
    COMP_DISCHARGE_SIZE_MM:             null,
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     null,
    COMP_RATED_POWER_KW:                null,
    COMP_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPCO';


.print 'COMPRC'
-- COMPRC # Rotary Claw Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_comprc <== ai2_classrep.equiclass_compressed_air_equipment
insert into s4_classrep.equiclass_comprc by name
select
    equipment_id:                       t.temp_id,
    COMP_DISCHARGE_SIZE_MM:             null,
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     null,
    COMP_RATED_POWER_KW:                null,
    COMP_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPRC';

.print 'COMPRE'
-- COMPRE # Reciprocating Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_compre <== ai2_classrep.equiclass_compressed_air_equipment
insert or replace into s4_classrep.equiclass_compre by name
select
    equipment_id:                       t.temp_id, 
    COMP_DISCHARGE_SIZE_MM:             convert_to_millimetres(t1."SizeUnits", t1."Size"),
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     convert_to_cubic_metres_per_hour(t1."FlowUnits", t1."Flow"),
    COMP_RATED_POWER_KW:                not_applicable(),
    COMP_RATED_PRESSURE_BAR:            convert_to_bars(t1."PressureUnits", t1."Pressure"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPRE';

.print 'COMPRV'
-- COMPRV # Rotary Vane Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_comprv <== ai2_classrep.equiclass_compressed_air_equipment
insert into s4_classrep.equiclass_comprv by name
select
    equipment_id:                       t.temp_id,
    COMP_DISCHARGE_SIZE_MM:             null,
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     null,
    COMP_RATED_POWER_KW:                null,
    COMP_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPRV';

.print 'COMPSC'
-- COMPSC # Screw Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_compsc <== ai2_classrep.equiclass_compressed_air_equipment
insert or replace into s4_classrep.equiclass_compsc by name
select
    equipment_id:                       t.temp_id, 
    COMP_DISCHARGE_SIZE_MM:             convert_to_millimetres(t1."SizeUnits", t1."Size"),
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     convert_to_cubic_metres_per_hour(t1."FlowUnits", t1."Flow"),
    COMP_RATED_POWER_KW:                not_applicable(),
    COMP_RATED_PRESSURE_BAR:            convert_to_bars(t1."PressureUnits", t1."Pressure"),
    COMP_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPSC';

.print 'COMPSL'
-- COMPSL # Scroll Compressor
-- EQUIPMENT: COMPRESSED AIR EQUIPMENT
-- s4_classrep.equiclass_compsl <== ai2_classrep.equiclass_compressed_air_equipment
insert into s4_classrep.equiclass_compsl by name
select
    equipment_id:                       t.temp_id,
    COMP_DISCHARGE_SIZE_MM:             null,
    COMP_FLOW_CUBIC_METRE_PER_HOUR:     null,
    COMP_RATED_POWER_KW:                null,
    COMP_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compressed_air_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COMPSL';


.print 'CONPNL'
-- CONPNL # Control Panel
-- EQUIPMENT: CONTROL PANEL
-- s4_classrep.equiclass_conpnl <== ai2_classrep.equiclass_control_panel
insert or replace into s4_classrep.equiclass_conpnl by name
select
    equipment_id:                       t.temp_id, 
    CONP_NUMBER_OF_PHASE:               not_applicable(),
    CONP_NUMBER_OF_WAYS:                not_applicable(),
    CONP_RATED_CURRENT_A:               t1."CurrentIn",
    CONP_RATED_VOLTAGE:                 t1."VoltageIn",
    CONP_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    CONP_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_control_panel t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONPNL';

.print 'CONPPN'
-- CONPPN # Pneumatic Control Panel
-- EQUIPMENT: PNEUMATIC CONTROL EQUIPMENT
-- s4_classrep.equiclass_conppn <== ai2_classrep.equiclass_pneumatic_control_equipment
insert into s4_classrep.equiclass_conppn by name
select
    equipment_id:                       t.temp_id,
    CONP_RATED_CURRENT_A:               null,
    CONP_RATED_VOLTAGE:                 null,
    CONP_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_pneumatic_control_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONPPN';

.print 'CONTBA'
-- CONTBA # PLC Base Unit
-- EQUIPMENT: PLC
-- s4_classrep.equiclass_contba <== ai2_classrep.equiclass_plc
insert into s4_classrep.equiclass_contba by name
select
    equipment_id:                       t.temp_id,
    CONT_NUMBER_SLOTS:                  null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_plc t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTBA';


.print 'CONTBU'
-- CONTBU # Burner Controller
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_contbu <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_contbu by name
select
    equipment_id:                       t.temp_id,
    CONT_INSTRUMENT_POWER_W:            not_applicable(),
    CONT_PLC_REMOTE_INTERVENTION:       not_applicable(),
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTBU';

.print 'CONTEN'
-- CONTEN # CHP Engine Controller
-- EQUIPMENT: PLC
-- s4_classrep.equiclass_conten <== ai2_classrep.equiclass_plc
insert into s4_classrep.equiclass_conten by name
select
    equipment_id:                       t.temp_id,
    CONT_INSTRUMENT_POWER_W:            null,
    CONT_PLC_REMOTE_INTERVENTION:       null,
    CONT_RATED_VOLTAGE:                 null,
    CONT_RATED_VOLTAGE_UNITS:           null,
    CONT_SPECIFIC_ORDER_CODE:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_plc t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTEN';

.print 'CONTFL'
-- CONTFL # Dedicated Flow Controller
-- EQUIPMENT: CONTROLLER
-- s4_classrep.equiclass_contfl <== ai2_classrep.equiclass_controller
insert or replace into s4_classrep.equiclass_contfl by name
select
    equipment_id:                       t.temp_id,
    CONT_INSTRUMENT_POWER_W:            not_applicable(),
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
    CONT_SPECIFIC_ORDER_CODE:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_controller t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTFL';

.print 'CONTIP'
-- CONTIP # Industrial PC Controller
-- EQUIPMENT: MAIN PROCESSOR
-- s4_classrep.equiclass_contip <== ai2_classrep.equiclass_main_processor
insert into s4_classrep.equiclass_contip by name
select
    equipment_id:                       t.temp_id,
    CONT_INSTRUMENT_POWER_W:            null,
    CONT_RATED_VOLTAGE:                 null,
    CONT_RATED_VOLTAGE_UNITS:           null,
    CONT_SPECIFIC_ORDER_CODE:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_main_processor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTIP';

.print 'CONTPI'
-- CONTPI # PID Controller
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_contpi <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_contpi by name
select
    equipment_id:                       t.temp_id,
    CONT_INSTRUMENT_POWER_W:            not_applicable(),
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTPI';

.print 'CONTPL'
-- CONTPL # Programmable Logic Controller
-- EQUIPMENT: PLC
-- s4_classrep.equiclass_contpl <== ai2_classrep.equiclass_plc
insert or replace into s4_classrep.equiclass_contpl by name
select
    equipment_id:                       t.temp_id, 
    CONT_INSTRUMENT_POWER_W:            not_applicable(),
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_plc t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTPL';

.print 'CONTPO'
-- CONTPO # Valve Position Controller
-- EQUIPMENT: VALVE POSITIONER
-- s4_classrep.equiclass_contpo <== ai2_classrep.equiclass_valve_positioner
insert into s4_classrep.equiclass_contpo by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_valve_positioner t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTPO';

.print 'CONTPR'
-- CONTPR # PSU Redundancy Controller
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_contpr <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_contpr by name
select
    equipment_id:                       t.temp_id,
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
    CONT_SIL_RATING:                    not_applicable(),
    IP_RATING:                          not_applicable(),
    SPECIFIC_MODEL:                     not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTPR';

.print 'CONTRE'
-- CONTRE # Automatic Supply Restoration
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_contre <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_contre by name
select
    equipment_id:                       t.temp_id,
    CONT_RATED_VOLTAGE:                 not_applicable(),
    CONT_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTRE';

.print 'CONTRL'
-- CONTRL # Relay Logic Controller
-- EQUIPMENT: RELAY
-- s4_classrep.equiclass_contrl <== ai2_classrep.equiclass_relay
insert into s4_classrep.equiclass_contrl by name
select
    equipment_id:                       t.temp_id,
    CONT_RATED_VOLTAGE:                 null,
    CONT_RATED_VOLTAGE_UNITS:           null,
    CONT_SIL_RATING:                    null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_relay t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTRL';

.print 'CONTTM'
-- CONTTM # Dedicated Temperature Controller
-- EQUIPMENT: TEMPERATURE INSTRUMENT
-- s4_classrep.equiclass_conttm <== ai2_classrep.equiclass_temperature_instrument
insert into s4_classrep.equiclass_conttm by name
select
    equipment_id:                       t.temp_id,
    CONT_RANGE_MAX:                     null,
    CONT_RANGE_MIN:                     null,
    CONT_RANGE_UNITS:                   null,
    CONT_SIGNAL_TYPE:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_temperature_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTTM';

.print 'CONTTR'
-- CONTTR # Transmitter
-- EQUIPMENT: TRANSMITTER
-- s4_classrep.equiclass_conttr <== table ai2_classrep.equiclass_transmitter
insert or replace into s4_classrep.equiclass_conttr by name
select
    equipment_id:                       t.temp_id, 
    CONT_NUMBER_SLOTS:                  not_applicable(),
    CONT_RANGE_MAX:                     t1."Rangemax",
    CONT_RANGE_MIN:                     t1."Rangemin",
    CONT_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    CONT_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_transmitter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CONTTR';

.print 'COOLRA'
-- COOLRA # Radiator
-- EQUIPMENT: RADIATOR [new class?] 
-- s4_classrep.equiclass_coolra <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_coolra by name
select
    equipment_id:                       t.temp_id,
    COOL_HEAT_RATING_KW:                not_applicable(),
    COOL_MOUNTING_TYPE:                 not_applicable(),
    COOL_RATED_TEMPERATURE_DEG_C:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COOLRA';

.print 'COSPCS'
-- COSPCS # Cyclone Separator
-- EQUIPMENT: SEPARATORS
-- s4_classrep.equiclass_cospcs <== ai2_classrep.equiclass_separators
insert into s4_classrep.equiclass_cospcs by name
select
    equipment_id:                       t.temp_id,
    COSP_FLOW_CUBIC_METRE_PER_HOUR:     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_separators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COSPCS';

.print 'COSPOS'
-- COSPOS # Oil Separator
-- EQUIPMENT: SEPARATORS
-- s4_classrep.equiclass_cospos <== ai2_classrep.equiclass_separators
insert into s4_classrep.equiclass_cospos by name
select
    equipment_id:                       t.temp_id,
    COSP_INLET_SIZE_MM:                 null,
    COSP_OUTLET_SIZE_MM:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_separators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COSPOS';

.print 'COTRCT'
-- COTRCT # Condensate Trap
-- EQUIPMENT: CONDENSATE TRAP
-- s4_classrep.equiclass_cotrct <== ai2_classrep.equiclass_condensate_trap
insert into s4_classrep.equiclass_cotrct by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_condensate_trap t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COTRCT';

.print 'COUNCP'
-- COUNCP # Compactor
-- EQUIPMENT: COMPACTOR
-- s4_classrep.equiclass_councp <== ai2_classrep.equiclass_compactor
insert into s4_classrep.equiclass_councp by name
select
    equipment_id:                       t.temp_id,
    COUN_DIAMETER_MM:                   null,
    COUN_FLOW_LITRES_PER_SEC:           null,
    COUN_LENGTH_MM:                     null,
    COUN_RATED_POWER_KW:                null,
    COUN_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compactor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COUNCP';

.print 'COUNWP'
-- COUNWP # Washpactor
-- EQUIPMENT: COMPACTOR
-- s4_classrep.equiclass_counwp <== ai2_classrep.equiclass_compactor
insert into s4_classrep.equiclass_counwp by name
select
    equipment_id:                       t.temp_id,
    COUN_FLOW_LITRES_PER_SEC:           null,
    COUN_RATED_POWER_KW:                null,
    COUN_RATED_SPEED_RPM:               null,
    COUN_WASHPACTOR_DIAMETER_MM:        null,
    COUN_WASHPACTOR_LENGTH_MM:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_compactor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'COUNWP';

.print 'CPOTCA'
-- CPOTCA # Catchpot
-- EQUIPMENT: CW PREPARATION/MIXING TANK
-- s4_classrep.equiclass_cpotca <== ai2_classrep.equiclass_cw_preparation_mixing_tank
insert into s4_classrep.equiclass_cpotca by name
select
    equipment_id:                       t.temp_id,
    CPOT_MATERIAL:                      null,
    CPOT_MEDIA:                         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_cw_preparation_mixing_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CPOTCA';

.print 'CTORCO'
-- CTORCO # Comminutor
-- EQUIPMENT: MUTRATORS AND COMMINUTORS
-- s4_classrep.equiclass_ctorco <== ai2_classrep.equiclass_mutrators_and_comminutors
insert into s4_classrep.equiclass_ctorco by name
select
    equipment_id:                       t.temp_id,
    CTOR_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_mutrators_and_comminutors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CTORCO';

.print 'CVYRBC'
-- CVYRBC # Belt Conveyor
-- EQUIPMENT: CONVEYORS
-- s4_classrep.equiclass_cvyrbc <== ai2_classrep.equiclass_conveyors
insert or replace into s4_classrep.equiclass_cvyrbc by name
select
    equipment_id:                       t.temp_id, 
    CVYR_BELT_WIDTH_MM:                 convert_to_millimetres('M', t1."Conveyorbeltwid"),
    CVYR_LENGTH_MM:                     convert_to_millimetres('M', t1."Conveyorlenghm"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_conveyors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CVYRBC';

.print 'CVYRCC'
-- CVYRCC # Chain Conveyor
-- EQUIPMENT: CONVEYORS
-- s4_classrep.equiclass_cvyrcc <== ai2_classrep.equiclass_conveyors
insert into s4_classrep.equiclass_cvyrcc by name
select
    equipment_id:                       t.temp_id,
    CVYR_LENGTH_MM:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_conveyors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CVYRCC';

.print 'CVYRMF'
-- CVYRMF # Moving Floor Conveyor
-- EQUIPMENT: CONVEYORS
-- s4_classrep.equiclass_cvyrmf <== ai2_classrep.equiclass_conveyors
insert into s4_classrep.equiclass_cvyrmf by name
select
    equipment_id:                       t.temp_id,
    CVYR_LENGTH_MM:                     null,
    CVYR_MATERIAL:                      null,
    CVYR_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_conveyors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CVYRMF';

.print 'CVYRSC'
-- CVYRSC # Screw Conveyor
-- EQUIPMENT: CONVEYORS
-- s4_classrep.equiclass_cvyrsc <== ai2_classrep.equiclass_conveyors
insert into s4_classrep.equiclass_cvyrsc by name
select
    equipment_id:                       t.temp_id,
    CVYR_DIAMETER_MM:                   null,
    CVYR_LENGTH_MM:                     null,
    CVYR_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_conveyors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'CVYRSC';

.print 'DAMSCO'
-- DAMSCO # Dam Core
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_damsco <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_damsco by name
select
    equipment_id:                       t.temp_id,
    DAMS_CONSTRUCTION_MATERIAL:         not_applicable(),
    DAMS_TOP_OD_LEVEL_M:                not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSCO';

.print 'DAMSCR'
-- DAMSCR # Dam Crest
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_damscr <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_damscr by name
select
    equipment_id:                       t.temp_id,
    DAMS_LENGTH_M:                      not_applicable(),
    DAMS_OD_LEVEL_M:                    not_applicable(),
    DAMS_PROTECTIVE_MATERIAL:           not_applicable(),
    DAMS_PUBLIC_HIGHWAY:                not_applicable(),
    DAMS_WIDTH_OF_PROT_MATERIAL_M:      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSCR';

.print 'DAMSCT'
-- DAMSCT # Cut off Trench
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_damsct <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_damsct by name
select
    equipment_id:                       t.temp_id,
    DAMS_DEPTH_M:                       not_applicable(),
    DAMS_FILL_MATERIAL:                 not_applicable(),
    DAMS_LENGTH_M:                      not_applicable(),
    DAMS_THICKNESS_M:                   not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSCT';

.print 'DAMSDM'
-- DAMSDM # Dam
-- EQUIPMENT: DAM
-- s4_classrep.equiclass_damsdm <== ai2_classrep.equiclass_dam
insert into s4_classrep.equiclass_damsdm by name
select
    equipment_id:                       t.temp_id,
    DAMS_BASE_WIDTH_M:                  null,
    DAMS_CONSTRUCTION_MATERIAL:         null,
    DAMS_CREST_LENGTH_M:                null,
    DAMS_CREST_OD_LEVEL_M:              null,
    DAMS_CREST_WIDTH_M:                 null,
    DAMS_HEIGHT_M:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_dam t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSDM';



.print 'DAMSFD'
-- DAMSFD # Dam Face Downstream
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_damsfd <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_damsfd by name
select
    equipment_id:                       t.temp_id,
    DAMS_PROTECTIVE_MATERIAL:           not_applicable(),
    DAMS_SLOPE_1_VERT_TO_HORIZ:         not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSFD';

.print 'DAMSFP'
-- DAMSFP # Dam Face Upstream
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_damsfp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_damsfp by name
select
    equipment_id:                       t.temp_id,
    DAMS_SLOPE_1_VERT_TO_HORIZ:         not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSFP';

.print 'DAMSSB'
-- DAMSSB # Stilling Basin
-- EQUIPMENT: STILLING BASIN
-- s4_classrep.equiclass_damssb <== ai2_classrep.equiclass_stilling_basin
insert into s4_classrep.equiclass_damssb by name
select
    equipment_id:                       t.temp_id,
    DAMS_BASE_MATERIAL:                 null,
    DAMS_LENGTH_M:                      null,
    DAMS_WALL_HEIGHT_M:                 null,
    DAMS_WALL_MATERIAL:                 null,
    DAMS_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_stilling_basin t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSSB';

.print 'DAMSTB'
-- DAMSTB # Tumble Bay
-- EQUIPMENT: TUMBLE BAY
-- s4_classrep.equiclass_damstb <== ai2_classrep.equiclass_tumble_bay
insert into s4_classrep.equiclass_damstb by name
select
    equipment_id:                       t.temp_id,
    DAMS_BASE_MATERIAL:                 null,
    DAMS_LENGTH_M:                      null,
    DAMS_WALL_HEIGHT_M:                 null,
    DAMS_WALL_MATERIAL:                 null,
    DAMS_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_tumble_bay t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSTB';

.print 'DAMSTU'
-- DAMSTU # Tunnel
-- EQUIPMENT: TUNNEL
-- s4_classrep.equiclass_damstu <== ai2_classrep.equiclass_tunnel
insert into s4_classrep.equiclass_damstu by name
select
    equipment_id:                       t.temp_id,
    DAMS_CONSTRUCTION_MATERIAL:         null,
    DAMS_HEIGHT_M:                      null,
    DAMS_INTERNAL_DIAMETER_M:           null,
    DAMS_LENGTH_M:                      null,
    DAMS_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_tunnel t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSTU';
	

.print 'DAMSWW'
-- DAMSWW # Wave Wall
-- EQUIPMENT: WAVE WALL
-- s4_classrep.equiclass_damsww <== ai2_classrep.equiclass_wave_wall
insert into s4_classrep.equiclass_damsww by name
select
    equipment_id:                       t.temp_id,
    DAMS_CONSTRUCTION_MATERIAL:         null,
    DAMS_HEIGHT_M:                      null,
    DAMS_LENGTH_M:                      null,
    DAMS_THICKNESS_M:                   null,
    DAMS_WAVE_WALL_OD_LEVEL_M:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_wave_wall t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DAMSWW';


.print 'DECOEB'
-- DECOEB # Emergency Eye Wash Station
-- EQUIPMENT: EMERGENCY EYE BATH
-- s4_classrep.equiclass_decoeb <== ai2_classrep.equiclass_emergency_eye_bath
insert or replace into s4_classrep.equiclass_decoeb by name
select
    equipment_id:                       t.temp_id, 
    -- NO ATTRIBS
from equi_translate.worklist t
left join ai2_classrep.equiclass_emergency_eye_bath t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECOEB';


.print 'DECOES'
-- DECOES # Emergency Eye Wash and Shower
-- EQUIPMENT: EMERGENCY SHOWER + EYE BATH
-- s4_classrep.equiclass_decoes <== ai2_classrep.equiclass_emergency_shower_eye_bath
insert or replace into s4_classrep.equiclass_decoes by name
select
    equipment_id:                       t.temp_id, 
    -- NO ATTRIBS
from equi_translate.worklist t
left join ai2_classrep.equiclass_emergency_shower_eye_bath t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECOES';

.print 'DECOSH'
-- DECOSH # Emergency Shower
-- EQUIPMENT: EMERGENCY SHOWER
-- s4_classrep.equiclass_decosh <== ai2_classrep.equiclass_emergency_shower
insert into s4_classrep.equiclass_decosh by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_emergency_shower t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECOSH';


.print 'DECTEX'
-- DECTEX # Gas Detector for Explosive Atmospheres
-- EQUIPMENT: FIXED GAS DETECTION SYSTEM
-- s4_classrep.equiclass_dectex <== ai2_classrep.equiclass_fixed_gas_detection_system
insert into s4_classrep.equiclass_dectex by name
select
    equipment_id:                       t.temp_id,
    DECT_KEY_PROCESS_INSTRUMENT:        null,
    DECT_TEST_DATE:                     null,
    NUMBER_OF_GAS_SENSOR_1:             null,
    NUMBER_OF_GAS_SENSOR_2:             null,
    NUMBER_OF_GAS_SENSOR_3:             null,
    NUMBER_OF_GAS_SENSOR_4:             null,
    TYPE_OF_GAS_SENSOR_1:               null,
    TYPE_OF_GAS_SENSOR_2:               null,
    TYPE_OF_GAS_SENSOR_3:               null,
    TYPE_OF_GAS_SENSOR_4:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fixed_gas_detection_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECTEX';

.print 'DECTFM'
-- DECTFM # Detector for boiler flame sources
-- EQUIPMENT: INFRA RED FLAME DETECTOR
-- s4_classrep.equiclass_dectfm <== ai2_classrep.equiclass_infra_red_flame_detector
insert into s4_classrep.equiclass_dectfm by name
select
    equipment_id:                       t.temp_id,
    DECT_RANGE_MAX:                     null,
    DECT_RANGE_MIN:                     null,
    DECT_RANGE_UNITS:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_infra_red_flame_detector t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECTFM';

.print 'DECTPA'
-- DECTPA # Monitor Panel for Gas Detectors
-- EQUIPMENT: FIXED GAS DETECTORS/MONITORS
-- s4_classrep.equiclass_dectpa <== ai2_classrep.equiclass_fixed_gas_detectors_monitors
insert into s4_classrep.equiclass_dectpa by name
select
    equipment_id:                       t.temp_id,
    DECT_TEST_DATE:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fixed_gas_detectors_monitors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECTPA';

.print 'DECTTX'
-- DECTTX # Gas Detector for Toxic Atmospheres
-- EQUIPMENT: FIXED GAS DETECTION SYSTEM
-- s4_classrep.equiclass_decttx <== ai2_classrep.equiclass_fixed_gas_detection_system
insert into s4_classrep.equiclass_decttx by name
select
    equipment_id:                       t.temp_id,
    DECT_KEY_PROCESS_INSTRUMENT:        null,
    DECT_TEST_DATE:                     null,
    NUMBER_OF_GAS_SENSOR_1:             null,
    NUMBER_OF_GAS_SENSOR_2:             null,
    NUMBER_OF_GAS_SENSOR_3:             null,
    NUMBER_OF_GAS_SENSOR_4:             null,
    TYPE_OF_GAS_SENSOR_1:               null,
    TYPE_OF_GAS_SENSOR_2:               null,
    TYPE_OF_GAS_SENSOR_3:               null,
    TYPE_OF_GAS_SENSOR_4:               null,
    TYPE_OF_GAS_SENSOR_5:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fixed_gas_detection_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DECTTX';

.print 'DESTOZ'
-- DESTOZ # Ozone Destructor
-- EQUIPMENT: DESTRUCTOR
-- s4_classrep.equiclass_destoz <== ai2_classrep.equiclass_destructor
insert into s4_classrep.equiclass_destoz by name
select
    equipment_id:                       t.temp_id,
    DEST_FLOW_CUBIC_METRE_PER_HOUR:     null,
    DEST_RATED_CURRENT_A:               null,
    DEST_RATED_POWER_KW:                null,
    DEST_RATED_VOLTAGE:                 null,
    DEST_RATED_VOLTAGE_UNITS:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_destructor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DESTOZ';

.print 'DHUMAC'
-- DHUMAC # Air Conditioning Dehumidifier
-- EQUIPMENT: DEHUMIDIFIER
-- s4_classrep.equiclass_dhumac <== ai2_classrep.equiclass_dehumidifier
insert into s4_classrep.equiclass_dhumac by name
select
    equipment_id:                       t.temp_id,
    DHUM_RATED_CURRENT_A:               null,
    DHUM_RATED_POWER_KW:                null,
    DHUM_RATED_VOLTAGE:                 null,
    DHUM_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_dehumidifier t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DHUMAC';

.print 'DHUMDE'
-- DHUMDE # Desiccant Dehumidifier
-- EQUIPMENT: DEHUMIDIFIER
-- s4_classrep.equiclass_dhumde <== ai2_classrep.equiclass_dehumidifier
insert into s4_classrep.equiclass_dhumde by name
select
    equipment_id:                       t.temp_id,
    DHUM_CAPACITY_KG_PER_HOUR:          null,
    DHUM_FLOW_LITRES_PER_SEC:           null,
    DHUM_RATED_POWER_KW:                null,
    DHUM_RATED_TEMPERATURE_DEG_C:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_dehumidifier t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DHUMDE';


.print 'DISTBD'
-- DISTBD # Distribution Board
-- EQUIPMENT: DISTRIBUTION BOARD
-- s4_classrep.equiclass_distbd <== ai2_classrep.equiclass_distribution_board
insert or replace into s4_classrep.equiclass_distbd by name
select
    equipment_id:                       t.temp_id, 
    DIST_FAULT_RATING_KA:               t1."Fault Rating (kA)",
    DIST_NUMBER_OF_PHASE:               not_applicable(),
    DIST_NUMBER_OF_POLES:               t1."Number of poles",
    DIST_NUMBER_OF_WAYS:                not_applicable(),
    DIST_RATED_CURRENT_A:               t1."CurrentIn",
    DIST_RATED_VOLTAGE:                 t1."VoltageIn",
    DIST_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    DIST_SLD_REF_NO:                    not_applicable(),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_distribution_board t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DISTBD';

.print 'DMONAP'
-- DMONAP # Alignment Pins [new class?]
-- EQUIPMENT: ALIGNMENT PIN
-- s4_classrep.equiclass_dmonap <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonap by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONAP';

.print 'DMONCM'
-- DMONCM # Crack Monitoring Point
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmoncm <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmoncm by name
select
    equipment_id:                       t.temp_id,
    DMON_MATERIAL:                      not_applicable(),
    DMON_MAX_POTENTIAL_EXT_MM:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONCM';

.print 'DMONEX'
-- DMONEX # Extensometer
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonex <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonex by name
select
    equipment_id:                       t.temp_id,
    DMON_MATERIAL:                      not_applicable(),
    DMON_MAX_POTENTIAL_EXT_MM:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONEX';

.print 'DMONHP'
-- DMONHP # Hanging Plum Bob
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonhp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonhp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONHP';

.print 'DMONIN'
-- DMONIN # Inclinometer
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonin <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonin by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONIN';

.print 'DMONIP'
-- DMONIP # Inverted Plum Bob
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonip <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonip by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONIP';

.print 'DMONLP'
-- DMONLP # Levelling Pins
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonlp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonlp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONLP';

.print 'DMONSC'
-- DMONSC # Survey Control Point
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonsc <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonsc by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONSC';

.print 'DMONSP'
-- DMONSP # Survey Points
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_dmonsp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dmonsp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DMONSP';


.print 'DRANDR'
-- DRANDR # Drain
-- EQUIPMENT: DRAIN
-- s4_classrep.equiclass_drandr <== ai2_classrep.equiclass_drain
insert into s4_classrep.equiclass_drandr by name
select
    equipment_id:                       t.temp_id,
    DRAN_DIAMETER_M:                    null,
    DRAN_HEIGHT_M:                      null,
    DRAN_LENGTH_M:                      null,
    DRAN_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_drain t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DRANDR';


.print 'DRANMT'
-- DRANMT # Mitre Drain
-- EQUIPMENT: MITRE DRAIN
-- s4_classrep.equiclass_dranmt <== ai2_classrep.equiclass_mitre_drain
insert into s4_classrep.equiclass_dranmt by name
select
    equipment_id:                       t.temp_id,
    DRAN_DIAMETER_M:                    null,
    DRAN_HEIGHT_M:                      null,
    DRAN_LENGTH_M:                      null,
    DRAN_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_mitre_drain t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DRANMT';


.print 'DRANPR'
-- DRANPR # Pressure Relief Well
-- EQUIPMENT: PRESSURE RELIEF WELL [new class?]
-- s4_classrep.equiclass_dranpr <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_dranpr by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DRANPR';

.print 'DRANSO'
-- DRANSO # Soakaway
-- EQUIPMENT: SOAKAWAY
-- s4_classrep.equiclass_dranso <== ai2_classrep.equiclass_soakaway
insert into s4_classrep.equiclass_dranso by name
select
    equipment_id:                       t.temp_id,
    DRAN_CAPACITY_M3:                   null,
    DRAN_LENGTH_M:                      null,
    DRAN_SIDE_DEPTH_M:                  null,
    DRAN_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_soakaway t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DRANSO';

.print 'DRANTO'
-- DRANTO # Toe Drain
-- EQUIPMENT: TOE DRAIN	
-- s4_classrep.equiclass_dranto <== ai2_classrep.equiclass_toe_drain
insert into s4_classrep.equiclass_dranto by name
select
    equipment_id:                       t.temp_id,
    DRAN_DIAMETER_M:                    null,
    DRAN_HEIGHT_M:                      null,
    DRAN_LENGTH_M:                      null,
    DRAN_THICKNESS_M:                   null,
    DRAN_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_toe_drain t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'DRANTO';


.print 'EMTRDC'
-- EMTRDC # Direct Current Motor
-- EQUIPMENT: D.C. MOTOR
-- s4_classrep.equiclass_emtrdc <== ai2_classrep.equiclass_d_c_motor
insert into s4_classrep.equiclass_emtrdc by name
select
    equipment_id:                       t.temp_id,
    EMTR_FRAME_SIZE:                    null,
    EMTR_NUMBER_OF_BRUSHES:             null,
    EMTR_RATED_CURRENT_A:               null,
    EMTR_RATED_POWER_KW:                null,
    EMTR_RATED_SPEED_RPM:               null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_d_c_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'EMTRDC';



.print 'EMTRIN'
-- EMTRIN # Induction Motor
-- EQUIPMENT: AC INDUCTION MOTOR
-- s4_classrep.equiclass_emtrin <== ai2_classrep.equiclass_ac_induction_motor
insert or replace into s4_classrep.equiclass_emtrin by name
select
    equipment_id:                       t.temp_id, 
    EMTR_ANTI_CONDENSATION_HEATERS:     not_applicable(),
    EMTR_ATEX_CODE:                     not_applicable(),
    EMTR_FRAME_SIZE:                    not_applicable(),
    EMTR_MOUNTING_TYPE:                 not_applicable(),
    EMTR_NUMBER_OF_PHASE:               not_applicable(),
    EMTR_RATED_CURRENT_A:               t1."CurrentIn",
    EMTR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    EMTR_RATED_SPEED_RPM:               t1."Speed(RPM)",
    EMTR_RATED_VOLTAGE:                 t1."VoltageIn",
    EMTR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    EMTR_THERMAL_PROTECTION:            not_applicable(),
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ac_induction_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'EMTRIN';

.print 'EMTRIN'
-- EMTRIN # Induction Motor
-- EQUIPMENT: NON-IMMERSIBLE MOTOR
-- s4_classrep.equiclass_emtrin <== ai2_classrep.equiclass_non_immersible_motor
insert or replace into s4_classrep.equiclass_emtrin by name
select
    equipment_id:                       t.temp_id, 
    EMTR_ANTI_CONDENSATION_HEATERS:     not_applicable(),
    EMTR_ATEX_CODE:                     not_applicable(),
    EMTR_FRAME_SIZE:                    not_applicable(),
    EMTR_MOUNTING_TYPE:                 not_applicable(),
    EMTR_NUMBER_OF_PHASE:               not_applicable(),
    EMTR_RATED_CURRENT_A:               t1."CurrentIn",
    EMTR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    EMTR_RATED_SPEED_RPM:               t1."Speed(RPM)",
    EMTR_RATED_VOLTAGE:                 t1."VoltageIn",
    EMTR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    EMTR_THERMAL_PROTECTION:            not_applicable(),
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_non_immersible_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'EMTRIN';

.print 'EMTRSR'
-- EMTRSR # Slip Ring Motor
-- EQUIPMENT: SLIP RING MOTOR
-- s4_classrep.equiclass_emtrsr <== ai2_classrep.equiclass_slip_ring_motor
insert into s4_classrep.equiclass_emtrsr by name
select
    equipment_id:                       t.temp_id,
    EMTR_FRAME_SIZE:                    null,
    EMTR_NUMBER_OF_BRUSHES:             null,
    EMTR_NUMBER_OF_PHASE:               null,
    EMTR_RATED_CURRENT_A:               null,
    EMTR_RATED_POWER_KW:                null,
    EMTR_RATED_SPEED_RPM:               null,
    EMTR_RATED_VOLTAGE:                 null,
    EMTR_RATED_VOLTAGE_UNITS:           null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_slip_ring_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'EMTRSR';

.print 'EMTRSU'
-- EMTRSU # Submersible Motor
-- EQUIPMENT: SUBMERSIBLE MOTOR
-- s4_classrep.equiclass_emtrsu <== ai2_classrep.equiclass_submersible_motor
insert into s4_classrep.equiclass_emtrsu by name
select
    equipment_id:                       t.temp_id,
    EMTR_FRAME_SIZE:                    null,
    EMTR_NUMBER_OF_PHASE:               null,
    EMTR_RATED_CURRENT_A:               null,
    EMTR_RATED_POWER_KW:                null,
    EMTR_RATED_SPEED_RPM:               null,
    EMTR_RATED_VOLTAGE:                 null,
    EMTR_RATED_VOLTAGE_UNITS:           null,
    EMTR_SEAL_LEAKAGE_PROTECTION:       null,
    EMTR_THERMAL_PROTECTION:            null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_submersible_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'EMTRSU';

.print 'ETLYCO'
-- ETLYCO # Coagulation Electrolyser
-- EQUIPMENT: COAGULATION ELECTROLYSER
-- s4_classrep.equiclass_etlyco <== ai2_classrep.equiclass_coagulation_electrolyser
insert into s4_classrep.equiclass_etlyco by name
select
    equipment_id:                       t.temp_id,
    ETLY_FLOW_RATE_M3HR:                null,
    ETLY_RATED_VOLTAGE:                 null,
    ETLY_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_coagulation_electrolyser t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ETLYCO';

.print 'ETLYOS'
-- ETLYOS # OSEC Electrolyser
-- EQUIPMENT: COAGULATION ELECTROLYSER
-- s4_classrep.equiclass_etlyos <== ai2_classrep.equiclass_coagulation_electrolyser
insert into s4_classrep.equiclass_etlyos by name
select
    equipment_id:                       t.temp_id,
    ETLY_RATED_POWER_KW:                null,
    ETLY_RATED_VOLTAGE:                 null,
    ETLY_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_coagulation_electrolyser t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ETLYOS';

.print 'FANSAX'
-- FANSAX # Axial Fan
-- EQUIPMENT: FAN
-- s4_classrep.equiclass_fansax <== ai2_classrep.equiclass_fan
insert into s4_classrep.equiclass_fansax by name
select
    equipment_id:                       t.temp_id,
    FANS_NUMBER_OF_PHASE:               null,
    FANS_RATED_CURRENT_A:               null,
    FANS_RATED_POWER_KW:                null,
    FANS_RATED_SPEED_RPM:               null,
    FANS_RATED_TEMPERATURE_DEG_C:       null,
    FANS_RATED_VOLTAGE:                 null,
    FANS_RATED_VOLTAGE_UNITS:           null,
    FANS_THROUGHPUT_M3_PER_HOUR:        null,
    FANS_TYPE:                          null,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_fan t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FANSAX';


.print 'FANSCE'
-- FANSCE # Centrifugal Fan
-- EQUIPMENT: FAN
-- s4_classrep.equiclass_fansce <== ai2_classrep.equiclass_fan
insert or replace into s4_classrep.equiclass_fansce by name
select
    equipment_id:                       t.temp_id,
    FANS_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    FANS_NUMBER_OF_PHASE:               not_applicable(),
    FANS_RATED_CURRENT_A:               t1."CurrentIn",
    FANS_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    FANS_RATED_SPEED_RPM:               t1."Speed(RPM)",
    FANS_RATED_TEMPERATURE_DEG_C:       not_applicable(),
    FANS_RATED_VOLTAGE:                 t1."VoltageIn",
    FANS_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    FANS_TYPE:                          get_en744_type_of_fan(t1."TypeofFan"),
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_fan t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FANSCE';


.print 'FCDEOF'
-- FCDEOF # Orifice Flow Control Device
-- EQUIPMENT: PENSTOCK
-- s4_classrep.equiclass_fcdeof <== ai2_classrep.equiclass_penstock
insert into s4_classrep.equiclass_fcdeof by name
select
    equipment_id:                       t.temp_id,
    FCDE_DESIGN_HEAD_M:                 null,
    FCDE_DIAMETER_MM:                   null,
    FCDE_DISCHARGE_LITRES_PER_SEC:      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_penstock t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FCDEOF';



.print 'FCDEVX'
-- FCDEVX # Vortex Flow Control Device
-- EQUIPMENT: VORTEX FCD
-- s4_classrep.equiclass_fcdevx <== ai2_classrep.equiclass_vortex_fcd
insert or replace into s4_classrep.equiclass_fcdevx by name
select
    equipment_id:                       t.temp_id,
    FCDE_DESIGN_HEAD_M:                 t1."DeviceDesignHead(m)",
    FCDE_DIAMETER_MM:                   t1."DeviceDiameter(mm)",
    FCDE_DISCHARGE_LITRES_PER_SEC:      t1."DeviceDesignDischarge(l/s)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_vortex_fcd t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FCDEVX';

.print 'FIDAMP'
-- FIDAMP # Fire Damper
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_fidamp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_fidamp by name
select
    equipment_id:                       t.temp_id,
    FIDA_ATEX_CODE:                     not_applicable(),
    FIDA_CASING_LENGTH_MM:              not_applicable(),
    FIDA_DIFF_PRESSURE_MAX_PA:          not_applicable(),
    FIDA_MATERIAL:                      not_applicable(),
    FIDA_NUMBER_BLADES:                 not_applicable(),
    FIDA_RELEASE_TEMP_C:                not_applicable(),
    FIDA_SHAPE:                         not_applicable(),
    FIDA_UPSTREAM_VELOCITY_MSEC:        not_applicable(),
    FIDA_VOLUME_FLOW_MAX_RATE_LS:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FIDAMP';

.print 'FIDANR'
-- FIDANR # Non Return Damper
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_fidanr <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_fidanr by name
select
    equipment_id:                       t.temp_id,
    SPECIFIC_MODEL:                     not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FIDANR';

.print 'FIDASO'
-- FIDASO # Shut Off Damper
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_fidaso <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_fidaso by name
select
    equipment_id:                       t.temp_id,
    SPECIFIC_MODEL:                     not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FIDASO';

.print 'FLAMAR'
-- FLAMAR # Flame Arrestor
-- EQUIPMENT: FLAME ARRESTOR
-- s4_classrep.equiclass_flamar <== ai2_classrep.equiclass_flame_arrestor
insert into s4_classrep.equiclass_flamar by name
select
    equipment_id:                       t.temp_id,
    FLAM_NOMINAL_BORE_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_flame_arrestor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLAMAR';

.print 'FLSTCL'
-- FLSTCL # Channel
-- EQUIPMENT: CHANNEL
-- s4_classrep.equiclass_flstcl <== ai2_classrep.equiclass_channel
insert into s4_classrep.equiclass_flstcl by name
select
    equipment_id:                       t.temp_id,
    FLST_CONSTRUCTION_MATERIAL:         null,
    FLST_DEPTH_M:                       null,
    FLST_LENGTH_M:                      null,
    FLST_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_channel t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLSTCL';

.print 'FLSTFL'
-- FLSTFL # Flow Weir
-- EQUIPMENT: FLOW WEIR
-- s4_classrep.equiclass_flstfl <== ai2_classrep.equiclass_flow_weir
insert into s4_classrep.equiclass_flstfl by name
select
    equipment_id:                       t.temp_id,
    FLST_CONSTRUCTION_MATERIAL:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_flow_weir t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLSTFL';

.print 'FLSTFM'
-- FLSTFM # Flume
-- EQUIPMENT: FLUME
-- s4_classrep.equiclass_flstfm <== ai2_classrep.equiclass_flume
insert into s4_classrep.equiclass_flstfm by name
select
    equipment_id:                       t.temp_id,
    FLST_CHANNEL_MATERIAL:              null,
    FLST_WALL_MATERIAL:                 null,
    FLST_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_flume t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLSTFM';

.print 'FLSTVN'
-- FLSTVN # V Notch Weir
-- EQUIPMENT: V NOTCH FLOW WEIR
-- s4_classrep.equiclass_flstvn <== ai2_classrep.equiclass_v_notch_flow_weir
insert into s4_classrep.equiclass_flstvn by name
select
    equipment_id:                       t.temp_id,
    FLST_CONSTRUCTION_MATERIAL:         null,
    FLST_NOTCH_ANGLE_DEG:               null,
    FLST_NOTCH_HEIGHT_M:                null,
    FLST_NOTCH_WIDTH_M:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_v_notch_flow_weir t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLSTVN';

.print 'FLYWHE'
-- FLYWHE # Flywheel
-- EQUIPMENT: FLYWHEEL
-- s4_classrep.equiclass_flywhe <== ai2_classrep.equiclass_flywheel
insert into s4_classrep.equiclass_flywhe by name
select
    equipment_id:                       t.temp_id,
    FLYW_DIAMETER_MM:                   null,
    SPECIFIC_MODEL:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_flywheel t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FLYWHE';

.print 'FSTNCF'
-- FSTNCF # Coriolis Effect Flow Device
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_fstncf <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_fstncf by name
select
    equipment_id:                       t.temp_id,
    FSTN_PIPE_DIAMETER_MM:              not_applicable(),
    FSTN_RANGE_MAX:                     not_applicable(),
    FSTN_RANGE_MIN:                     not_applicable(),
    FSTN_RANGE_UNITS:                   not_applicable(),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   not_applicable(),
    FSTN_SPECIFIC_ORDER_CODE:           not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNCF';


.print 'FSTNEM'
-- FSTNEM # Electromagnetic Flow Device
-- EQUIPMENT: MAGNETIC FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnem <== ai2_classrep.equiclass_magnetic_flow_instrument
insert or replace into s4_classrep.equiclass_fstnem by name
select
    equipment_id:                       t.temp_id,  
    FSTN_FIELD_VALIDATION_DEVICE:       not_applicable(),
    FSTN_PIPE_DIAMETER_MM:              t1."PipeDiametermm",
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SENS_CALIBRATION_FACTOR_1:     t1."Sensor Calibration Factor 1",
    FSTN_SENS_CALIBRATION_FACTOR_2:     t1."Sensor Calibration Factor 2",
    FSTN_SENS_CALIBRATION_FACTOR_3:     t1."Sensor Calibration Factor 3",
    FSTN_SENS_CALIBRATION_FACTOR_4:     t1."Sensor Calibration Factor 4",
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    FSTN_TRANSDUCER_MODEL:              not_applicable(),
    FSTN_TRANSDUCER_SERIAL_NO:          not_applicable(),
    FSTN_TRANSMITTER_MODEL:             not_applicable(),
    FSTN_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_magnetic_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNEM';

.print 'FSTNIP'
-- FSTNIP # Emag Insertion Probe Flow Device
-- EQUIPMENT: THERMAL FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnip <== ai2_classrep.equiclass_thermal_flow_instrument
insert or replace into s4_classrep.equiclass_fstnip by name
select
    equipment_id:                       t.temp_id,
    FSTN_FIELD_VALIDATION_DEVICE:       not_applicable(),
    FSTN_PIPE_DIAMETER_MM:              t1."PipeDiametermm",
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SENS_CALIBRATION_FACTOR_1:     not_applicable(),
    FSTN_SENS_CALIBRATION_FACTOR_2:     not_applicable(),
    FSTN_SENS_CALIBRATION_FACTOR_3:     not_applicable(),
    FSTN_SENS_CALIBRATION_FACTOR_4:     not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    FSTN_TRANSDUCER_MODEL:              not_applicable(),
    FSTN_TRANSDUCER_SERIAL_NO:          not_applicable(),
    FSTN_TRANSMITTER_MODEL:             not_applicable(),
    FSTN_TRANSMITTER_SERIAL_NO:         not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_thermal_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNIP';

.print 'FSTNLS'
-- FSTNLS # Laser Surface Effect Flow Device
-- EQUIPMENT: LASER SURFACE EFFECT FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnls <== ai2_classrep.equiclass_laser_surface_effect_flow_instrument
insert into s4_classrep.equiclass_fstnls by name
select
    equipment_id:                       t.temp_id,
    FSTN_RANGE_MAX:                     null,
    FSTN_RANGE_MIN:                     null,
    FSTN_RANGE_UNITS:                   null,
    FSTN_RATED_VOLTAGE:                 null,
    FSTN_RATED_VOLTAGE_UNITS:           null,
    FSTN_SIGNAL_TYPE:                   null,
    FSTN_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_laser_surface_effect_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNLS';

.print 'FSTNME'
-- FSTNME # Mechanically Actuated Flow Switch
-- EQUIPMENT: MAGNETIC FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnme <== ai2_classrep.equiclass_magnetic_flow_instrument
insert into s4_classrep.equiclass_fstnme by name
select
    equipment_id:                       t.temp_id,
    FSTN_PIPE_DIAMETER_MM:              null,
    FSTN_RANGE_MAX:                     null,
    FSTN_RANGE_MIN:                     null,
    FSTN_RANGE_UNITS:                   null,
    FSTN_SIGNAL_TYPE:                   null,
    FSTN_VISUAL_INDICATOR:              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_magnetic_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNME';


.print 'FSTNOC'
-- FSTNOC # Open Channel (usonic) Flow Device
-- EQUIPMENT: ULTRASONIC FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnoc <== ai2_classrep.equiclass_ultrasonic_flow_instrument
insert or replace into s4_classrep.equiclass_fstnoc by name
select
    equipment_id:                       t.temp_id,
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    FSTN_TRANSDUCER_MODEL:              not_applicable(),
    FSTN_TRANSDUCER_SERIAL_NO:          not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ultrasonic_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNOC';

.print 'FSTNOP'
-- FSTNOP # Orifice plate (DP) Flow Device
-- EQPT: DIFFERENTIAL PRESSURE FLOW INST
-- s4_classrep.equiclass_fstnop <== ai2_classrep.equiclass_differential_pressure_flow_instrument
insert into s4_classrep.equiclass_fstnop by name
select
    equipment_id:                       t.temp_id,
    FSTN_RANGE_MAX:                     null,
    FSTN_RANGE_MIN:                     null,
    FSTN_RANGE_UNITS:                   null,
    FSTN_RATED_VOLTAGE:                 null,
    FSTN_RATED_VOLTAGE_UNITS:           null,
    FSTN_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_differential_pressure_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNOP';

.print 'FSTNRA'
-- FSTNRA # Open Channel (radar) Flow Device
-- EQUIPMENT: RADAR FLOW INSTRUMENT [new class?]
-- s4_classrep.equiclass_fstnra <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_fstnra by name
select
    equipment_id:                       t.temp_id,
    FSTN_RANGE_MAX:                     not_applicable(),
    FSTN_RANGE_MIN:                     not_applicable(),
    FSTN_RANGE_UNITS:                   not_applicable(),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   not_applicable(),
    FSTN_TRANSDUCER_MODEL:              not_applicable(),
    FSTN_TRANSDUCER_SERIAL_NO:          not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNRA';


.print 'FSTNTH'
-- FSTNTH # Thermal Flow Transmitter
-- s4_classrep.equiclass_fstnth <== ai2_classrep.equiclass_thermal_flow_instrument
insert or replace into s4_classrep.equiclass_fstnth by name
select
    equipment_id:                       t.temp_id, 
    FSTN_OUTPUT_TYPE:                   not_applicable(),
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_thermal_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNTH';


.print 'FSTNTM'
-- FSTNTM # Thermal Mass Flow Transmitter
-- EQUIPMENT: THERMAL MASS FLOW INSTRUMENT
-- s4_classrep.equiclass_fstntm <== ai2_classrep.equiclass_thermal_mass_flow_instrument
insert or replace into s4_classrep.equiclass_fstntm by name
select
    equipment_id:                       t.temp_id,
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_thermal_mass_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNTM';

.print 'FSTNTU'
-- FSTNTU # Rotating Turbine Flow Device
-- EQUIPMENT: TURBINE FLOW INSTRUMENT
-- s4_classrep.equiclass_fstntu <== ai2_classrep.equiclass_turbine_flow_instrument
insert or replace into s4_classrep.equiclass_fstntu by name
select
    equipment_id:                       t.temp_id, 
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_turbine_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNTU';

.print 'FSTNUS'
-- FSTNUS # Closed Pipe Doppler Flow Device
-- EQUIPMENT: DOPPLER FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnus <== ai2_classrep.equiclass_doppler_flow_instrument
insert or replace into s4_classrep.equiclass_fstnus by name
select
    equipment_id:                       t.temp_id, 
    FSTN_OUTPUT_TYPE:                   not_applicable(),
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_doppler_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNUS';

.print 'FSTNVA'
-- FSTNVA # Variable Area Flow Device
-- EQUIPMENT: VARIABLE AREA FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnva <== ai2_classrep.equiclass_variable_area_flow_instrument
insert or replace into s4_classrep.equiclass_fstnva by name
select
    equipment_id:                       t.temp_id, 
    FSTN_OUTPUT_TYPE:                   not_applicable(),
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    FSTN_VISUAL_INDICATOR:              get_en183_yes_no(t1."Visible totaliser"),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_variable_area_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNVA';


.print 'FSTNVE'
-- FSTNVE # Venturi Effect Flow Device
-- EQUIPMENT: VENTURI
-- s4_classrep.equiclass_fstnve <== ai2_classrep.equiclass_venturi
insert or replace into s4_classrep.equiclass_fstnve by name
select
    equipment_id:                       t.temp_id, 
    FSTN_RANGE_MAX:                     not_applicable(),
    FSTN_RANGE_MIN:                     not_applicable(),
    FSTN_RANGE_UNITS:                   not_applicable(),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   not_applicable(),
    FSTN_SPECIFIC_ORDER_CODE:           not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_venturi t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNVE';


.print 'FSTNVO'
-- FSTNVO # Vortex Effect Flow Device
-- EQUIPMENT: VORTEX FLOW INSTRUMENT
-- s4_classrep.equiclass_fstnvo <== ai2_classrep.equiclass_vortex_flow_instrument
insert or replace into s4_classrep.equiclass_fstnvo by name
select
    equipment_id:                       t.temp_id, 
    FSTN_RANGE_MAX:                     t1."Rangemax",
    FSTN_RANGE_MIN:                     t1."Rangemin",
    FSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    FSTN_RATED_VOLTAGE:                 not_applicable(),
    FSTN_RATED_VOLTAGE_UNITS:           not_applicable(),
    FSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    FSTN_SPECIFIC_ORDER_CODE:           not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_vortex_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNVO';

.print 'FSTNWS'
-- FSTNWS # Wind Speed Device
-- EQUIPMENT: WIND SPEED/DIRECTION INSTRUMENT
-- s4_classrep.equiclass_fstnws <== ai2_classrep.equiclass_wind_speed_direction_instrument
insert into s4_classrep.equiclass_fstnws by name
select
    equipment_id:                       t.temp_id,
    FSTN_OUTPUT_TYPE:                   null,
    FSTN_RANGE_MAX:                     null,
    FSTN_RANGE_MIN:                     null,
    FSTN_RANGE_UNITS:                   null,
    FSTN_RATED_VOLTAGE:                 null,
    FSTN_RATED_VOLTAGE_UNITS:           null,
    FSTN_SIGNAL_TYPE:                   null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_wind_speed_direction_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FSTNWS';

.print 'FTUNFC'
-- FTUNFC # Filter Element
-- EQUIPMENT: FILTER COMPONENT
-- s4_classrep.equiclass_ftunfc <== ai2_classrep.equiclass_filter_component
insert into s4_classrep.equiclass_ftunfc by name
select
    equipment_id:                       t.temp_id,
    FTUN_DEPTH_M:                       null,
    FTUN_DEPTH_MM:                      null,
    FTUN_DIAMETER_M:                    null,
    FTUN_DIAMETER_MM:                   null,
    FTUN_FLOW_LITRES_PER_SEC:           null,
    FTUN_LENGTH_M:                      null,
    FTUN_LENGTH_MM:                     null,
    FTUN_TYPE:                          null,
    FTUN_WIDTH_M:                       null,
    FTUN_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_filter_component t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FTUNFC';

.print 'FTUNRJ'
-- FTUNRJ # Reverse Jet Filter
-- EQUIPMENT: FILTER COMPONENT
-- s4_classrep.equiclass_ftunrj <== ai2_classrep.equiclass_filter_component
insert into s4_classrep.equiclass_ftunrj by name
select
    equipment_id:                       t.temp_id,
    FTUN_FLOW_LITRES_PER_SEC:           null,
    FTUN_MATERIAL:                      null,
    FTUN_RATED_POWER_KW:                null,
    FTUN_RATED_VOLTAGE:                 null,
    FTUN_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_filter_component t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'FTUNRJ';


.print 'GASWCP'
-- GASWCP # Capacitive Effect Proximity Switch
-- EQUIPMENT: CAPACITANCE LEVEL INSTRUMENT
-- s4_classrep.equiclass_gaswcp <== ai2_classrep.equiclass_capacitance_level_instrument
insert into s4_classrep.equiclass_gaswcp by name
select
    equipment_id:                       t.temp_id,
    GASW_RATED_VOLTAGE:                 null,
    GASW_RATED_VOLTAGE_UNITS:           null,
    GASW_SENSING_RANGE_BAR:             null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_capacitance_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWCP';



.print 'GASWIP'
-- GASWIP # Inductive Effect Proximity Switch
-- EQUIPMENT: LIMIT SWITCH
-- s4_classrep.equiclass_gaswip <== ai2_classrep.equiclass_limit_switch
insert or replace into s4_classrep.equiclass_gaswip by name
select
    equipment_id:                       t.temp_id,  
    GASW_RATED_VOLTAGE:                 not_applicable(),
    GASW_RATED_VOLTAGE_UNITS:           not_applicable(),
    GASW_SENSING_RANGE_BAR:             not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_limit_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWIP';


.print 'GASWIP'
-- safety switch
-- GASWIP # Inductive Effect Proximity Switch
-- EQUIPMENT: SAFETY SWITCH
-- s4_classrep.equiclass_gaswip <== ai2_classrep.equiclass_safety_switch
insert or replace into s4_classrep.equiclass_gaswip by name
select
    equipment_id:                       t.temp_id,  
    GASW_RATED_VOLTAGE:                 not_applicable(),
    GASW_RATED_VOLTAGE_UNITS:           not_applicable(),
    GASW_SENSING_RANGE_BAR:             not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_safety_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWIP';


.print 'GASWME'
-- GASWME # Mechanical Interlock Position Switch
-- EQUIPMENT: LIMIT SWITCH
-- s4_classrep.equiclass_gaswme <== ai2_classrep.equiclass_limit_switch
insert or replace into s4_classrep.equiclass_gaswme by name
select
    equipment_id:                       t.temp_id, 
    GASW_RATED_VOLTAGE:                 not_applicable(),
    GASW_RATED_VOLTAGE_UNITS:           not_applicable(),
    GASW_SIGNAL_TYPE:                   not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_limit_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWME';


.print 'GASWMG'
-- GASWMG # Magnetic Interlock Position Switch
-- EQUIPMENT: LIMIT SWITCH
-- s4_classrep.equiclass_gaswmg <== ai2_classrep.equiclass_limit_switch
insert or replace into s4_classrep.equiclass_gaswmg by name
select
    equipment_id:                       t.temp_id, 
    GASW_RATED_VOLTAGE:                 not_applicable(),
    GASW_RATED_VOLTAGE_UNITS:           not_applicable(),
    GASW_SIGNAL_TYPE:                   not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_limit_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWMG';

.print 'GASWOP'
-- GASWOP # Light Reflection Position Switch
-- EQUIPMENT: SAFETY SWITCH
-- s4_classrep.equiclass_gaswop <== ai2_classrep.equiclass_safety_switch
insert into s4_classrep.equiclass_gaswop by name
select
    equipment_id:                       t.temp_id,
    GASW_RATED_VOLTAGE:                 null,
    GASW_RATED_VOLTAGE_UNITS:           null,
    GASW_SENSING_RANGE_BAR:             null,
    GASW_SPECIFIC_ORDER_CODE:           null,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_safety_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWOP';

.print 'GASWUS'
-- GASWUS # Ultrasonic Position Switch
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gaswus <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gaswus by name
select
    equipment_id:                       t.temp_id,
    GASW_RATED_VOLTAGE:                 not_applicable(),
    GASW_RATED_VOLTAGE_UNITS:           not_applicable(),
    GASW_SENSING_RANGE_BAR:             not_applicable(),
    GASW_SPECIFIC_ORDER_CODE:           not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GASWUS';

.print 'GATNOD'
-- GATNOD # Gauge Transmitter with Optical Detector
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gatnod <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gatnod by name
select
    equipment_id:                       t.temp_id,
    GATN_RANGE_MAX:                     not_applicable(),
    GATN_RANGE_MIN:                     not_applicable(),
    GATN_RANGE_UNITS:                   not_applicable(),
    GATN_RATED_VOLTAGE:                 not_applicable(),
    GATN_RATED_VOLTAGE_UNITS:           not_applicable(),
    GATN_SIGNAL_TYPE:                   not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GATNOD';

.print 'GATNPO'
-- GATNPO # Potentiometer Based Gauge Transmitter
-- EQUIPMENT: POTENTIMETRIC LEVEL INSTRUMENT
-- s4_classrep.equiclass_gatnpo <== ai2_classrep.equiclass_potentimetric_level_instrument
insert into s4_classrep.equiclass_gatnpo by name
select
    equipment_id:                       t.temp_id,
    GATN_INSTRUMENT_POWER_W:            null,
    GATN_RATED_VOLTAGE:                 null,
    GATN_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_potentimetric_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GATNPO';

.print 'GATNPS'
-- GATNPS # Gauge Transmitter for Pulse Sequences
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gatnps <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gatnps by name
select
    equipment_id:                       t.temp_id,
    GATN_SPECIFIC_ORDER_CODE:           not_applicable(),
    GATN_SUPPLY_VOLTAGE:                not_applicable(),
    GATN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GATNPS';

.print 'GATNUS'
-- GATNUS # Ultrasonic Motion Transmitter
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gatnus <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gatnus by name
select
    equipment_id:                       t.temp_id,
    GATN_INSTRUMENT_POWER_W:            not_applicable(),
    GATN_RANGE_MAX:                     not_applicable(),
    GATN_RANGE_MIN:                     not_applicable(),
    GATN_RANGE_UNITS:                   not_applicable(),
    GATN_RATED_VOLTAGE:                 not_applicable(),
    GATN_RATED_VOLTAGE_UNITS:           not_applicable(),
    GATN_SIGNAL_TYPE:                   not_applicable(),
    GATN_SUPPLY_VOLTAGE:                not_applicable(),
    GATN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GATNUS';

.print 'GCHPNL'
-- GCHPNL # Gas Changeover Panel
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gchpnl <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gchpnl by name
select
    equipment_id:                       t.temp_id,
    GCHP_FLOW_KG_PER_HOUR:              not_applicable(),
    GCHP_RATED_CURRENT_A:               not_applicable(),
    GCHP_RATED_VOLTAGE:                 not_applicable(),
    GCHP_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GCHPNL';


.print 'GMTRGM'
-- GMTRGM # Geared Motor
-- EQUIPMENT: GEARED MOTOR
-- s4_classrep.equiclass_gmtrgm <== ai2_classrep.equiclass_geared_motor
insert or replace into s4_classrep.equiclass_gmtrgm by name
select
    equipment_id:                       t.temp_id,  
    GMTR_ATEX_CODE:                     not_applicable(),
    GMTR_FRAME_SIZE:                    not_applicable(),
    GMTR_MOUNTING_TYPE:                 not_applicable(),
    GMTR_NUMBER_OF_PHASE:               not_applicable(),
    GMTR_RATED_CURRENT_A:               t1."CurrentIn",
    GMTR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    GMTR_RATED_SPEED_RPM:               t1."Speed(RPM)",
    GMTR_RATED_TORQUE_NM:               t1."GearboxTorque",
    GMTR_RATED_VOLTAGE:                 t1."VoltageIn",
    GMTR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    GMTR_SPEED_IN_RPM:                  not_applicable(),
    GMTR_SPEED_OUT_RPM:                 not_applicable(),
    GMTR_TYPE:                          not_applicable(),
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_geared_motor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GMTRGM';

.print 'GRICRA'
-- GRICRA # Rake Classifier
-- EQUIPMENT: CLASSIFIER
-- s4_classrep.equiclass_gricra <== ai2_classrep.equiclass_classifier
insert into s4_classrep.equiclass_gricra by name
select
    equipment_id:                       t.temp_id,
    GRIC_LENGTH_M:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_classifier t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRICRA';


.print 'GRICSC'
-- GRICSC # Screw Classifier
-- EQUIPMENT: CLASSIFIER
-- s4_classrep.equiclass_gricsc <== ai2_classrep.equiclass_classifier
insert or replace into s4_classrep.equiclass_gricsc by name
select
    equipment_id:                       t.temp_id,  
    GRIC_DIAMETER_MM:                   not_applicable(),
    GRIC_LENGTH_MM:                     not_applicable(),
    GRIC_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_classifier t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRICSC';


.print 'GRISCF'
-- GRISCF # Cross Flow Grit Separator
-- EQUIPMENT: SEPARATORS
-- s4_classrep.equiclass_griscf <== ai2_classrep.equiclass_separators
insert into s4_classrep.equiclass_griscf by name
select
    equipment_id:                       t.temp_id,
    GRIS_FLOW_LITRES_PER_SEC:           null,
    GRIS_INLET_SIZE_MM:                 null,
    GRIS_OUTLET_SIZE_MM:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_separators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRISCF';


.print 'GRISCH'
-- GRISCH # Grit Channel
-- EQUIPMENT: CHANNEL
-- s4_classrep.equiclass_grisch <== ai2_classrep.equiclass_channel
insert into s4_classrep.equiclass_grisch by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_channel t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRISCH';


.print 'GRISVF'
-- GRISVF # Vortex Flow Grit Separator
-- EQUIPMENT: SEPARATORS
-- s4_classrep.equiclass_grisvf <== ai2_classrep.equiclass_separators
insert into s4_classrep.equiclass_grisvf by name
select
    equipment_id:                       t.temp_id,
    GRIS_FLOW_LITRES_PER_SEC:           null,
    GRIS_INLET_SIZE_MM:                 null,
    GRIS_OUTLET_SIZE_MM:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_separators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRISVF';


.print 'GRNDER'
-- GRNDER # Grinder
-- EQUIPMENT: MUTRATORS AND COMMINUTORS
-- s4_classrep.equiclass_grnder <== ai2_classrep.equiclass_mutrators_and_comminutors
insert into s4_classrep.equiclass_grnder by name
select
    equipment_id:                       t.temp_id,
    GRND_FLOW_LITRES_PER_SEC:           null,
    GRND_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_mutrators_and_comminutors t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GRNDER';


.print 'GSDOVS'
-- GSDOVS # Vacuum Gas Feed System
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_gsdovs <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_gsdovs by name
select
    equipment_id:                       t.temp_id,
    GSDO_RATED_VOLTAGE:                 not_applicable(),
    GSDO_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'GSDOVS';


.print 'HEATAI'
-- HEATAI # Air Heater
-- EQUIPMENT: MECHANICAL AIR HEATER
-- s4_classrep.equiclass_heatai <== ai2_classrep.equiclass_mechanical_air_heater
insert or replace into s4_classrep.equiclass_heatai by name
select
    equipment_id:                       t.temp_id,  
    HEAT_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_mechanical_air_heater t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATAI';


.print 'HEATBO'
-- HEATBO # Boiler
-- EQUIPMENT: BOILER [no Eq attribute set on ai2]
-- s4_classrep.equiclass_heatbo <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_heatbo by name
select
    equipment_id:                       t.temp_id,
    HEAT_BOILER_TYPE:                   not_applicable(),
    HEAT_FLOW_LITRES_PER_SEC:           not_applicable(),
    HEAT_RATED_POWER_KW:                not_applicable(),
    HEAT_RATED_PRESSURE_BAR:            not_applicable(),
    HEAT_RATED_TEMPERATURE_DEG_C:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATBO';

.print 'HEATEV'
-- HEATEV # Heater Evaporator
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_heatev <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_heatev by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_POWER_KW:                not_applicable(),
    HEAT_RATED_TEMPERATURE_DEG_C:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATEV';

.print 'HEATFA'
-- HEATFA # Fan Heater
-- EQUIPMENT: FAN HEATER
-- s4_classrep.equiclass_heatfa <== ai2_classrep.equiclass_fan_heater
insert into s4_classrep.equiclass_heatfa by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_CURRENT_A:               not_applicable(),
    HEAT_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    HEAT_RATED_VOLTAGE:                 t1."VoltageIn",
    HEAT_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_fan_heater t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATFA';

.print 'HEATGS'
-- HEATGS # Gas Heater
-- EQUIPMENT: HEATING SYSTEM
-- s4_classrep.equiclass_heatgs <== ai2_classrep.equiclass_heating_system
insert into s4_classrep.equiclass_heatgs by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_OUTLET_TEMP_DEG_C:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_heating_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATGS';

.print 'HEATIM'
-- HEATIM # Immersion Heater
-- EQUIPMENT: IMMERSION HEATER
-- s4_classrep.equiclass_heatim <== ai2_classrep.equiclass_immersion_heater
insert or replace into s4_classrep.equiclass_heatim by name
select
    equipment_id:                       t.temp_id, 
    HEAT_RATED_CURRENT_A:               not_applicable(),
    HEAT_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    HEAT_RATED_VOLTAGE:                 t1."VoltageIn",
    HEAT_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_immersion_heater t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATIM';



.print 'HEATOI'
-- HEATOI # Oil Heater
-- EQUIPMENT: HEATING SYSTEM
-- s4_classrep.equiclass_heatoi <== ai2_classrep.equiclass_heating_system
insert into s4_classrep.equiclass_heatoi by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_CURRENT_A:               null,
    HEAT_RATED_INLET_TEMP_DEG_C:        null,
    HEAT_RATED_OUTLET_TEMP_DEG_C:       null,
    HEAT_RATED_POWER_KW:                null,
    HEAT_RATED_VOLTAGE:                 null,
    HEAT_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_heating_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATOI';

.print 'HEATRA'
-- HEATRA # Heating Radiator
-- EQUIPMENT: HEATING SYSTEM
-- s4_classrep.equiclass_heatra <== ai2_classrep.equiclass_heating_system
insert into s4_classrep.equiclass_heatra by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_TEMPERATURE_DEG_C:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_heating_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATRA';

.print 'HEATSH'
-- HEATSH # Storage Heater
-- EQUIPMENT: HEATING SYSTEM
-- s4_classrep.equiclass_heatsh <== ai2_classrep.equiclass_heating_system
insert into s4_classrep.equiclass_heatsh by name
select
    equipment_id:                       t.temp_id,
    HEAT_RATED_CURRENT_A:               null,
    HEAT_RATED_POWER_KW:                null,
    HEAT_RATED_TEMPERATURE_DEG_C:       null,
    HEAT_RATED_VOLTAGE:                 null,
    HEAT_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_heating_system t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATSH';


.print 'HEATTR'
-- HEATTR # Trace Heating
-- EQUIPMENT: TRACE HEATERS
-- s4_classrep.equiclass_heattr <== ai2_classrep.equiclass_trace_heaters
insert or replace into s4_classrep.equiclass_heattr by name
select
    equipment_id:                       t.temp_id,  
    HEAT_NUMBER_OF_PHASE:               not_applicable(),
    HEAT_RATED_CURRENT_A:               not_applicable(),
    HEAT_RATED_POWER_KW:                not_applicable(),
    HEAT_RATED_VOLTAGE:                 t1."VoltageIn",
    HEAT_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_trace_heaters t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATTR';


.print 'HEATTU'
-- HEATTU # Tubular Heater
-- EQUIPMENT: TUBULAR HEATER
-- s4_classrep.equiclass_heattu <== ai2_classrep.equiclass_tubular_heater
insert or replace into s4_classrep.equiclass_heattu by name
select
    equipment_id:                       t.temp_id,  
    HEAT_RATED_CURRENT_A:               not_applicable(),
    HEAT_RATED_POWER_KW:                not_applicable(),
    HEAT_RATED_VOLTAGE:                 not_applicable(),
    HEAT_RATED_VOLTAGE_UNITS:           not_applicable(),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_tubular_heater t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEATTU';

.print 'HEEXCH'
-- HEEXCH # Heat Exchanger
-- EQUIPMENT: HEAT EXCHANGER
-- s4_classrep.equiclass_heexch <== ai2_classrep.equiclass_heat_exchanger
insert into s4_classrep.equiclass_heexch by name
select
    equipment_id:                       t.temp_id,
    HEEX_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_heat_exchanger t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEEXCH';

.print 'HEPLBH'
-- HEPLBH # Borehole Head Plate
-- EQUIPMENT: BOREHOLE HEAD PLATE [new class?]
-- s4_classrep.equiclass_heplbh <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_heplbh by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HEPLBH';

.print 'HIWYBP'
-- HIWYBP # Bridle Path
-- EQUIPMENT: BRIDLE PATH [no Eq attribute set on ai2]
-- s4_classrep.equiclass_hiwybp <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_hiwybp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HIWYBP';

.print 'HIWYPP'
-- HIWYPP # Path
-- EQUIPMENT: PATH  [no Eq attribute set on ai2]
-- s4_classrep.equiclass_hiwypp <== ai2_classrep.???
insert into s4_classrep.equiclass_hiwypp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HIWYPP';

.print 'HIWYRD'
-- HIWYRD # Road
-- EQUIPMENT: ROAD
-- s4_classrep.equiclass_hiwyrd <== ai2_classrep.???
insert into s4_classrep.equiclass_hiwyrd by name
select
    equipment_id:                       t.temp_id,
    HIWY_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HIWYRD';

.print 'HSYSPP'
-- HSYSPP # Hydraulic Power Pack
-- EQUIPMENT: HYDRAULIC POWER PACK
-- s4_classrep.equiclass_hsyspp <== ai2_classrep.???
insert into s4_classrep.equiclass_hsyspp by name
select
    equipment_id:                       t.temp_id,
    HSYS_OIL_RESERVOIR_CAPACITY_L:      null,
    HSYS_RATED_PRESSURE_BAR:            null,
    HSYS_RATED_VOLTAGE:                 null,
    HSYS_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HSYSPP';

.print 'HYDRWO'
-- HYDRWO # Washout Hydrant
-- EQUIPMENT: HYDRANT
-- s4_classrep.equiclass_hydrwo <== ai2_classrep.???
insert into s4_classrep.equiclass_hydrwo by name
select
    equipment_id:                       t.temp_id,
    HYDR_NOMINAL_DIA_MM:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'HYDRWO';

.print 'INTCFG'
-- INTCFG # Fat Oil and Grease Interceptor
-- EQUIPMENT: INTERCEPTOR
-- s4_classrep.equiclass_intcfg <== ai2_classrep.???
insert into s4_classrep.equiclass_intcfg by name
select
    equipment_id:                       t.temp_id,
    INTC_DEPTH_MM:                      null,
    INTC_DIAMETER_MM:                   null,
    INTC_LENGTH_M:                      null,
    INTC_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTCFG';

.print 'INTFCH'
-- INTFCH # Chart Recorder Based Interface
-- EQUIPMENT: RECORDER
-- s4_classrep.equiclass_intfch <== ai2_classrep.???
insert into s4_classrep.equiclass_intfch by name
select
    equipment_id:                       t.temp_id,
    INTF_NUMBER_OF_CHANNELS:            null,
    INTF_RATED_VOLTAGE:                 null,
    INTF_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTFCH';

.print 'INTFCO'
-- INTFCO # Interface Device converting Signals
-- EQUIPMENT: CONVERTER
-- s4_classrep.equiclass_intfco <== ai2_classrep.???
insert into s4_classrep.equiclass_intfco by name
select
    equipment_id:                       t.temp_id,
    INTF_SPECIFIC_ORDER_CODE:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTFCO';

.print 'INTFDI'
-- INTFDI # Interface Device with Digital Readout
-- EQUIPMENT: [UNKNOWN]
-- s4_classrep.equiclass_intfdi <== ai2_classrep.equiclass_source_unknown
insert into s4_classrep.equiclass_intfdi by name
select
    equipment_id:                       t.temp_id,
    INTF_INSTRUMENT_POWER_W:            not_applicable(),
    INTF_SPECIFIC_ORDER_CODE:           not_applicable(),
    INTF_SUPPLY_VOLTAGE:                not_applicable(),
    INTF_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_source_unknown t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTFDI';


.print 'INTFLO'
-- INTFLO # Local Operator Interface for PLCs
-- EQUIPMENT: L.O.I.
-- s4_classrep.equiclass_intflo <== ai2_classrep.equiclass_l_o_i
insert or replace into s4_classrep.equiclass_intflo by name
select
    equipment_id:                       t.temp_id,  
    INTF_INSTRUMENT_POWER_W:            not_applicable(),
    INTF_RATED_VOLTAGE:                 not_applicable(),
    INTF_RATED_VOLTAGE_UNITS:           not_applicable(),
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_l_o_i t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTFLO';

.print 'INTFSC'
-- INTFSC # Interface Display Node for SCADA System
-- EQUIPMENT: SCADA SYSTEM
-- s4_classrep.equiclass_intfsc <== ai2_classrep.???
insert into s4_classrep.equiclass_intfsc by name
select
    equipment_id:                       t.temp_id,
    INTF_INSTRUMENT_POWER_W:            null,
    INTF_RATED_VOLTAGE:                 null,
    INTF_RATED_VOLTAGE_UNITS:           null,
    IP_RATING:                          null,
    SPECIFIC_MODEL:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTFSC';

.print 'INTJLA'
-- INTJLA # Injector lance
-- EQUIPMENT: CHEMICAL DOSING EQUIPMENT
-- s4_classrep.equiclass_intjla <== ai2_classrep.???
insert into s4_classrep.equiclass_intjla by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'INTJLA';



.print 'KISKKI'
-- KISKKI # Kiosk
-- EQUIPMENT: KIOSK
-- s4_classrep.equiclass_kiskki <== ai2_classrep.equiclass_kiosk
insert or replace into s4_classrep.equiclass_kiskki by name
select
    equipment_id:                       t.temp_id,  
    KISK_BASE_HEIGHT_MM:                convert_to_millimetres('METRES', t1."Kiosk Base Height (m)"),
    KISK_CAT_FLAP_AVAILABLE:            get_en435_cat_flap_available(t1."Cat Flap Available"),
    KISK_DEPTH_MM:                      convert_to_millimetres('METRES', t1."Kiosk Depth (m)"),
    KISK_HEIGHT_MM:                     convert_to_millimetres('METRES', t1."Kiosk Height (m)"),
    KISK_MATERIAL:                      get_en471_kiosk_material(t1."Kiosk Material"),
    KISK_WIDTH_MM:                      convert_to_millimetres('METRES', t1."Kiosk Width (m)"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_kiosk t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'KISKKI';


.print 'LIDEEM'
-- LIDEEM # Emergency Lighting
-- EQUIPMENT: EMERGENCY LIGHTING
-- s4_classrep.equiclass_lideem <== ai2_classrep.equiclass_emergency_lighting
insert or replace into s4_classrep.equiclass_lideem by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LIDE_AUTOMATIC_SELF_TEST:           not_applicable(),
    LIDE_BATTERY_SIZE_AH:               not_applicable(),
    LIDE_POWER_SUPPLY_TYPE:             not_applicable(),
    LIDE_RATED_VOLTAGE:                 not_applicable(),
    LIDE_RATED_VOLTAGE_UNITS:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_emergency_lighting t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LIDEEM';

.print 'LIDEEX'
-- LIDEEX # Exterior Lighting
-- EQUIPMENT: BUILDING OUTSIDE LIGHTING
-- s4_classrep.equiclass_lideex <== ai2_classrep.???
insert into s4_classrep.equiclass_lideex by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    LIDE_RATED_VOLTAGE:                 null,
    LIDE_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LIDEEX';

.print 'LIDEHM'
-- LIDEHM # High Mast Lighting Column
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lidehm <== ai2_classrep.???
insert into s4_classrep.equiclass_lidehm by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LIDEHM';

.print 'LIDEIN'
-- LIDEIN # Interior Lighting
-- EQUIPMENT: BUILDING INTERNAL LIGHTING
-- s4_classrep.equiclass_lidein <== ai2_classrep.???
insert into s4_classrep.equiclass_lidein by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LIDEIN';

.print 'LIPOCO'
-- LIPOCO # Lightning Conductor
-- EQUIPMENT: LIGHTNING CONDUCTOR
-- s4_classrep.equiclass_lipoco <== ai2_classrep.???
insert into s4_classrep.equiclass_lipoco by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LIPOCO';

.print 'LISLRS'
-- LISLRS # Round Sling
-- EQUIPMENT: UNCLASSIFIED LIFTING TACKLE
-- s4_classrep.equiclass_lislrs <== ai2_classrep.???
insert into s4_classrep.equiclass_lislrs by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LISL_LENGTH_M:                      null,
    LISL_SAFE_WORKING_LOAD:             null,
    LISL_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LISLRS';

.print 'LLAPAP'
-- LLAPAP # Anchor Point
-- EQUIPMENT: ANCHOR POINT
-- s4_classrep.equiclass_llapap <== ai2_classrep.???
insert into s4_classrep.equiclass_llapap by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLAPAP';

.print 'LLBCBC'
-- EQUIPMENT: BEAM CLAMP
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llbcbc <== ai2_classrep.???
insert into s4_classrep.equiclass_llbcbc by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLBCBC';

.print 'LLBFLI'
-- LLBFLI # Lifting Beams / Frames
-- EQUIPMENT: BEAMS - LIFTING AND SPREADING
-- s4_classrep.equiclass_llbfli <== ai2_classrep.???
insert into s4_classrep.equiclass_llbfli by name
select
    equipment_id:                       t.temp_id,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLBFLI';

.print 'LLBFSP'
-- LLBFSP # Spreader Beam
-- EQUIPMENT: BEAMS - LIFTING AND SPREADING
-- s4_classrep.equiclass_llbfsp <== ai2_classrep.???
insert into s4_classrep.equiclass_llbfsp by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_OVERALL_LENGTH_MM:             null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLBFSP';

.print 'LLCCFL'
-- LLCCFL # Floor Crane
-- EQUIPMENT: CRANES
-- s4_classrep.equiclass_llccfl <== ai2_classrep.equiclass_cranes
insert into s4_classrep.equiclass_llccfl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_cranes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCCFL';

.print 'LLCCGA'
-- LLCCGA # Gantry Crane
-- EQUIPMENT: CRANES
-- s4_classrep.equiclass_llccga <== ai2_classrep.equiclass_cranes
insert into s4_classrep.equiclass_llccga by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_cranes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCCGA';

.print 'LLCCGO'
-- LLCCGO # Goliath Crane
-- EQUIPMENT: CRANES
-- s4_classrep.equiclass_llccgo <== ai2_classrep.equiclass_cranes
insert into s4_classrep.equiclass_llccgo by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_cranes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCCGO';

.print 'LLCCOE'
-- LLCCOE # Overhead Crane - electric
-- EQUIPMENT: CRANES
-- s4_classrep.equiclass_llccoe <== ai2_classrep.equiclass_cranes
insert into s4_classrep.equiclass_llccoe by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_cranes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCCOE';

.print 'LLCCOM'
-- LLCCOM # Overhead Crane - manual
-- EQUIPMENT: CRANES
-- s4_classrep.equiclass_llccom <== ai2_classrep.equiclass_cranes
insert into s4_classrep.equiclass_llccom by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_cranes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCCOM';


.print 'LLCSCS'
-- LLCSCS # Chain Sling
-- EQUIPMENT: CHAIN SLINGS
-- s4_classrep.equiclass_llcscs <== ai2_classrep.equiclass_chain_slings
insert or replace into s4_classrep.equiclass_llcscs by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_EFF_WORKING_LENGTH_MM:         t1."Effective Working Length",
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",          -- TODO validation (only record load if Units are valid)
    LEEA_SAFE_WORKING_LOAD_UNITS:       t1."WorkLoadUnits",	-- TODO validation
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_chain_slings t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLCSCS';


.print 'LLDDDA'
-- LLDDDA # Davit Jib
-- EQUIPMENT: DAVIT
-- s4_classrep.equiclass_llddda <== ai2_classrep.equiclass_davit
insert or replace into s4_classrep.equiclass_llddda by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       t1."WorkLoadUnits",
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_davit t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLDDDA';

.print 'LLDDEP'
-- LLDDEP # Extension Post
-- EQUIPMENT: DAVIT
-- s4_classrep.equiclass_llddep <== ai2_classrep.???
insert into s4_classrep.equiclass_llddep by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLDDEP';




.print 'LLDSDS'
-- LLDSDS # Davit Socket
-- EQUIPMENT: DAVIT SOCKETS
-- s4_classrep.equiclass_lldsds <== ai2_classrep.equiclass_davit_sockets
insert or replace into s4_classrep.equiclass_llddda by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_davit_sockets t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLDSDS';


.print 'LLEBBO'
-- LLEBBO # Eye Bolt
-- EQUIPMENT: EYE BOLTS
-- s4_classrep.equiclass_llebbo <== ai2_classrep.equiclass_eye_bolts
insert or replace into s4_classrep.equiclass_llebbo by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_eye_bolts t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLEBBO';


.print 'LLEBNU'
-- LLEBNU # Eye Nut
-- EQUIPMENT: EYE BOLTS
-- s4_classrep.equiclass_llebnu <== ai2_classrep.???
insert into s4_classrep.equiclass_llebnu by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLEBNU';



.print 'LLFSRP'
-- LLFSRP # Ropes (of Ropes / Slings)
-- EQUIPMENT: ROPES
-- s4_classrep.equiclass_llfsrp <== ai2_classrep.equiclass_ropes
insert or replace into s4_classrep.equiclass_llfsrp by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_ropes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLFSRP';


.print 'LLGGAF'
-- LLGGAF # A-frame
-- EQUIPMENT: GANTRIES
-- s4_classrep.equiclass_llggaf <== ai2_classrep.???
insert into s4_classrep.equiclass_llggaf by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLGGAF';



.print 'LLGGFX'
-- LLGGFX # Fixed Gantry
-- EQUIPMENT: GANTRIES
-- s4_classrep.equiclass_llggfx <== ai2_classrep.equiclass_gantries
insert or replace into s4_classrep.equiclass_llebbo by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_gantries t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLGGFX';


.print 'LLGGPT'
-- LLGGPT # Portable Gantry
-- EQUIPMENT: GANTRIES
-- s4_classrep.equiclass_llggpt <== ai2_classrep.equiclass_gantries
insert or replace into s4_classrep.equiclass_llebbo by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_gantries t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLGGPT';


.print 'LLJCJI'
-- LLJCJI # Jib Crane
-- EQUIPMENT: JIB CRANE
-- s4_classrep.equiclass_lljcji <== ai2_classrep.equiclass_jib_crane
insert or replace into s4_classrep.equiclass_lljcji by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jib_crane t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJCJI';

.print 'LLJCPI'
-- LLJCPI # Pillar Crane
-- EQUIPMENT: JIB CRANE
-- s4_classrep.equiclass_lljcpi <== ai2_classrep.???
insert into s4_classrep.equiclass_lljcpi by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJCPI';



.print 'LLJCPJ'
-- LLJCPJ # Pillar Jib Crane
-- EQUIPMENT: JIB CRANE
-- s4_classrep.equiclass_lljcpj <== ai2_classrep.equiclass_jib_crane
insert or replace into s4_classrep.equiclass_lljcpj by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jib_crane t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJCPJ';


.print 'LLJCSW'
-- LLJCSW # Swing Jib Crane
-- EQUIPMENT: JIB CRANE
-- s4_classrep.equiclass_lljcsw <== ai2_classrep.equiclass_jib_crane
insert or replace into s4_classrep.equiclass_lljcsw by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jib_crane t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJCSW';


.print 'LLJCWA'
-- LLJCWA # Wall Jib Crane
-- EQUIPMENT: JIB CRANE
-- s4_classrep.equiclass_lljcwa <== ai2_classrep.equiclass_jib_crane
insert or replace into s4_classrep.equiclass_lljcwa by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jib_crane t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJCWA';



.print 'LLJJCK'
-- LLJJCK # Jack
-- EQUIPMENT: JACK HYDRAULIC
-- s4_classrep.equiclass_lljjck <== ai2_classrep.equiclass_jack_hydraulic
insert or replace into s4_classrep.equiclass_lljjck by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jack_hydraulic t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJJCK';


.print 'LLJJCK'
-- LLJJCK # Jack
-- EQUIPMENT: JACK RATCHET
-- s4_classrep.equiclass_lljjck <== ai2_classrep.equiclass_jack_ratchet
insert or replace into s4_classrep.equiclass_lljjck by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_jack_ratchet t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJJCK';


.print 'LLJJHM'
-- LLJJHM # Hydraulic Manhole Lifters
-- EQUIPMENT: MOBILE HYDRAULIC LIFTERS
-- s4_classrep.equiclass_lljjhm <== ai2_classrep.equiclass_mobile_hydraulic_lifters
insert into s4_classrep.equiclass_lljjhm by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_mobile_hydraulic_lifters t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLJJHM';

.print 'LLLCLO'
-- LLLCLO # Load Cell
-- EQUIPMENT: WEIGHBRIDGES
-- s4_classrep.equiclass_lllclo <== ai2_classrep.equiclass_weighbridges
insert into s4_classrep.equiclass_lllclo by name
select
    equipment_id:                       t.temp_id,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_weighbridges t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLLCLO';



.print 'LLLHHO'
-- LLLHHO # Hooks
-- EQUIPMENT: LIFTING HOOKS
-- s4_classrep.equiclass_lllhho <== ai2_classrep.equiclass_lifting_hooks
insert or replace into s4_classrep.equiclass_lllhho by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_lifting_hooks t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLLHHO';

.print 'LLLSPU'
-- LLLSPU # Passenger / Utility Lift
-- EQUIPMENT: LIFTS
-- s4_classrep.equiclass_lllspu <== ai2_classrep.equiclass_lifts
insert into s4_classrep.equiclass_lllspu by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_lifts t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLLSPU';




.print 'LLMHCH'
-- LLMHCH # Chain Hoist
-- EQUIPMENT: CHAIN BEAM HOIST-HAND
-- s4_classrep.equiclass_llmhch <== ai2_classrep.equiclass_chain_beam_hoist_hand
insert or replace into s4_classrep.equiclass_llmhch by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_chain_beam_hoist_hand t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMHCH';


.print 'LLMHCO'
-- LLMHCO # Combined Hoist
-- EQUIPMENT: CHAIN BEAM HOIST-HAND
-- s4_classrep.equiclass_llmhco <== ai2_classrep.equiclass_chain_beam_hoist_hand
insert into s4_classrep.equiclass_llmhco by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_chain_beam_hoist_hand t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMHCO';

.print 'LLMHEH'
-- LLMHEH # Engine Hoist
-- EQUIPMENT: CHAIN BEAM HOIST-POWER
-- s4_classrep.equiclass_llmheh <== ai2_classrep.equiclass_chain_beam_hoist_power
insert into s4_classrep.equiclass_llmheh by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_chain_beam_hoist_power t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMHEH';

.print 'LLMHLE'
-- LLMHLE # Lever Block / Lever Hoist / Pull Lift
-- EQUIPMENT: PULL LIFTS
-- s4_classrep.equiclass_llmhle <== ai2_classrep.???
insert into s4_classrep.equiclass_llmhle by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMHLE';

.print 'LLMHRP'
-- LLMHRP # Rope Hoist
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llmhrp <== ai2_classrep.???
insert into s4_classrep.equiclass_llmhrp by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMHRP';

.print 'LLMLMA'
-- LLMLMA # Magnet
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llmlma <== ai2_classrep.???
insert into s4_classrep.equiclass_llmlma by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMLMA';

.print 'LLMLMH'
-- LLMLMH # Manhole Lifter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llmlmh <== ai2_classrep.???
insert into s4_classrep.equiclass_llmlmh by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLMLMH';

.print 'LLPCSS'
-- LLPCSS # Stainless Steel Sub Pump Lifting Chain
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llpcss <== ai2_classrep.???
insert into s4_classrep.equiclass_llpcss by name
select
    equipment_id:                       t.temp_id,
    LEEA_CHAIN_WRITTEN_FREQ_MONTHS:     null,
    LEEA_CHAIN_WRITTEN_SCHEME_NO:       null,
    LEEA_EFF_WORKING_LENGTH_MM:         null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLPCSS';


.print 'LLPHEL'
-- LLPHEL # Electric Hoist
-- EQUIPMENT: CHAIN BEAM HOIST-POWER
-- s4_classrep.equiclass_llphel <== ai2_classrep.equiclass_chain_beam_hoist_power
insert or replace into s4_classrep.equiclass_llphel by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_chain_beam_hoist_power t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLPHEL';

.print 'LLPLCL'
-- LLPLCL # Clamp
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llplcl <== ai2_classrep.???
insert into s4_classrep.equiclass_llplcl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLPLCL';

.print 'LLPLPL'
-- LLPLPL # Plate
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llplpl <== ai2_classrep.???
insert into s4_classrep.equiclass_llplpl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLPLPL';

.print 'LLPTPA'
-- LLPTPA # Pallet Truck
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llptpa <== ai2_classrep.???
insert into s4_classrep.equiclass_llptpa by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLPTPA';

.print 'LLRRSP'
-- LLRRSP # Specialist Beams
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llrrsp <== ai2_classrep.???
insert into s4_classrep.equiclass_llrrsp by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLRRSP';


.print 'LLRRTB'
-- LLRRTB # Runway Tracks and Beams
-- EQUIPMENT: RUNWAYS
-- s4_classrep.equiclass_llrrtb <== ai2_classrep.equiclass_runways
insert or replace into s4_classrep.equiclass_llrrtb by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_runways t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLRRTB';

.print 'LLRTRI'
-- LLRTRI # Rigging Screw
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llrtri <== ai2_classrep.???
insert into s4_classrep.equiclass_llrtri by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLRTRI';

.print 'LLRTTU'
-- LLRTTU # Turnbuckle
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llrttu <== ai2_classrep.???
insert into s4_classrep.equiclass_llrttu by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLRTTU';

.print 'LLSBGI'
-- LLSBGI # Gin Wheel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llsbgi <== ai2_classrep.???
insert into s4_classrep.equiclass_llsbgi by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSBGI';

.print 'LLSBSH'
-- LLSBSH # Sheave Block
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llsbsh <== ai2_classrep.???
insert into s4_classrep.equiclass_llsbsh by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSBSH';

.print 'LLSSAB'
-- LLSSAB # Safety Pin Bow Shackle
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llssab <== ai2_classrep.???
insert into s4_classrep.equiclass_llssab by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSSAB';

.print 'LLSSAD'
-- LLSSAD # Safety Pin Dee shackle
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llssad <== ai2_classrep.???
insert into s4_classrep.equiclass_llssad by name
select
    equipment_id:                       t.temp_id,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSSAD';

.print 'LLSSCB'
-- LLSSCB # Screw Pin Bow Shackle
-- EQUIPMENT: BOW SHACKLES
-- s4_classrep.equiclass_llsscb <== ai2_classrep.equiclass_bow_shackles
insert or replace into s4_classrep.equiclass_llsscb by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_bow_shackles t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSSCB';


.print 'LLSSCD'
-- LLSSCD # Screw Pin Dee shackle
-- EQUIPMENT: DEE SHACKLES
-- s4_classrep.equiclass_llsscd <== ai2_classrep.equiclass_dee_shackles
insert or replace into s4_classrep.equiclass_llsscd by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_dee_shackles t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLSSCD';


.print 'LLTTTR'
-- LLTTTR # Trolley
-- EQUIPMENT: BEAM TROLLEY
-- s4_classrep.equiclass_lltttr <== ai2_classrep.equiclass_beam_trolley
insert or replace into s4_classrep.equiclass_lltttr by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_beam_trolley t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLTTTR';

.print 'LLUABL'
-- LLUABL # Bolt On Lug
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluabl <== ai2_classrep.???
insert into s4_classrep.equiclass_lluabl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUABL';

.print 'LLUABR'
-- LLUABR # Bracket
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluabr <== ai2_classrep.???
insert into s4_classrep.equiclass_lluabr by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUABR';

.print 'LLUACA'
-- LLUACA # Carrier
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluaca <== ai2_classrep.???
insert into s4_classrep.equiclass_lluaca by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUACA';

.print 'LLUACO'
-- LLUACO # Collar
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluaco <== ai2_classrep.???
insert into s4_classrep.equiclass_lluaco by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUACO';

.print 'LLUAGI'
-- LLUAGI # Girder Clip
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluagi <== ai2_classrep.???
insert into s4_classrep.equiclass_lluagi by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUAGI';

.print 'LLUALI'
-- LLUALI # Link
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluali <== ai2_classrep.???
insert into s4_classrep.equiclass_lluali by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUALI';

.print 'LLUEFA'
-- LLUEFA # Fork Lift Attachment
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluefa <== ai2_classrep.???
insert into s4_classrep.equiclass_lluefa by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUEFA';

.print 'LLUEFT'
-- LLUEFT # Fork Lift Truck
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llueft <== ai2_classrep.???
insert into s4_classrep.equiclass_llueft by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUEFT';

.print 'LLUEHI'
-- LLUEHI # Hiab
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluehi <== ai2_classrep.???
insert into s4_classrep.equiclass_lluehi by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUEHI';

.print 'LLUESC'
-- LLUESC # Scissor Lift
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluesc <== ai2_classrep.???
insert into s4_classrep.equiclass_lluesc by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUESC';

.print 'LLUETA'
-- LLUETA # Telehandler Attachment
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llueta <== ai2_classrep.???
insert into s4_classrep.equiclass_llueta by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUETA';

.print 'LLUETL'
-- LLUETL # Telescopic Load Ladder
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lluetl <== ai2_classrep.???
insert into s4_classrep.equiclass_lluetl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLUETL';


.print 'LLWAAB'
-- LLWAAB # Fall Arrest Block
-- EQUIPMENT: FALL ARRESTER
-- s4_classrep.equiclass_llwaab <== ai2_classrep.equiclass_fall_arrester
insert or replace into s4_classrep.equiclass_llwaab by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    MAINTENANCE_FREQUENCY_MONTHS:       not_applicable(),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_fall_arrester t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAAB';

.print 'LLWAAL'
-- LLWAAL # Anchor Line
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwaal <== ai2_classrep.???
insert into s4_classrep.equiclass_llwaal by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAAL';

.print 'LLWAAW'
-- LLWAAW # Fall Arrest Winch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwaaw <== ai2_classrep.???
insert into s4_classrep.equiclass_llwaaw by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAAW';

.print 'LLWABC'
-- LLWABC # Bosins Chair
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwabc <== ai2_classrep.???
insert into s4_classrep.equiclass_llwabc by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWABC';

.print 'LLWAIN'
-- LLWAIN # Inertia Reel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwain <== ai2_classrep.???
insert into s4_classrep.equiclass_llwain by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAIN';

.print 'LLWAKA'
-- LLWAKA # Karabiner
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwaka <== ai2_classrep.???
insert into s4_classrep.equiclass_llwaka by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAKA';

.print 'LLWALY'
-- LLWALY # Lanyard
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwaly <== ai2_classrep.???
insert into s4_classrep.equiclass_llwaly by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWALY';

.print 'LLWAMA'
-- LLWAMA # Man Riding Winch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwama <== ai2_classrep.???
insert into s4_classrep.equiclass_llwama by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWAMA';

.print 'LLWARK'
-- LLWARK # Rescue Kit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwark <== ai2_classrep.???
insert into s4_classrep.equiclass_llwark by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWARK';

.print 'LLWASH'
-- LLWASH # Safety Harness
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwash <== ai2_classrep.???
insert into s4_classrep.equiclass_llwash by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWASH';

.print 'LLWASK'
-- LLWASK # Shock Absorber
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwask <== ai2_classrep.???
insert into s4_classrep.equiclass_llwask by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWASK';

.print 'LLWASL'
-- LLWASL # Safety Line
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwasl <== ai2_classrep.???
insert into s4_classrep.equiclass_llwasl by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    MAINTENANCE_FREQUENCY_MONTHS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWASL';


.print 'LLWATR'
-- LLWATR # Tripod
-- EQUIPMENT: SHEAR LEGS
-- s4_classrep.equiclass_llwatr <== ai2_classrep.equiclass_shear_legs
insert or replace into s4_classrep.equiclass_llwatr by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    MAINTENANCE_FREQUENCY_MONTHS:       not_applicable(),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_shear_legs t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWATR';

.print 'LLWRWI'
-- LLWRWI # Wire Rope Slings
-- EQUIPMENT: ROPES
-- s4_classrep.equiclass_llwrwi <== ai2_classrep.equiclass_ropes
insert or replace into s4_classrep.equiclass_llwrwi by name
select
    equipment_id:                       t.temp_id,  
    INSPECTION_FREQUENCY_MONTHS:        not_applicable(),
    LEEA_SAFE_WORKING_LOAD:             t1."WorkLoad",
    LEEA_SAFE_WORKING_LOAD_UNITS:       get_en337_work_load_units(t1."WorkLoadUnits"),
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_ropes t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWRWI';


.print 'LLWSPS'
-- LLWSPS # Polyester Round Slings
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwsps <== ai2_classrep.???
insert into s4_classrep.equiclass_llwsps by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWSPS';

.print 'LLWSWS'
-- LLWSWS # Webbing Slings (belt)
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwsws <== ai2_classrep.???
insert into s4_classrep.equiclass_llwsws by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWSWS';

.print 'LLWWLO'
-- LLWWLO # Load Lifting Winch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_llwwlo <== ai2_classrep.???
insert into s4_classrep.equiclass_llwwlo by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    LEEA_SAFE_WORKING_LOAD:             null,
    LEEA_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LLWWLO';

.print 'LSTNCO'
-- LSTNCO # Conductive Level Device
-- EQUIPMENT: CONDUCTIVITY LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnco <== ai2_classrep.equiclass_conductivity_level_instrument
insert or replace into s4_classrep.equiclass_lstnco by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_OUTPUT_TYPE:                   not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_conductivity_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNCO';

.print 'LSTNCP'
-- LSTNCP # Capacitive Level Device
-- EQUIPMENT: CAPACITANCE LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstncp <== ai2_classrep.equiclass_capacitance_level_instrument
insert or replace into s4_classrep.equiclass_lstncp by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_OUTPUT_TYPE:                   not_applicable(),
    LSTN_RANGE_MAX:                     not_applicable(),
    LSTN_RANGE_MIN:                     not_applicable(),
    LSTN_RANGE_UNITS:                   not_applicable(),
    LSTN_SIGNAL_TYPE:                   not_applicable(),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_capacitance_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNCP';


.print 'LSTNFL'
-- LSTNFL # Level Float Device
-- EQUIPMENT: FLOAT LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnfl <== ai2_classrep.equiclass_float_level_instrument
insert or replace into s4_classrep.equiclass_lstnfl by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_float_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNFL';


.print 'LSTNME'
-- LSTNME # Mechanical Level Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lstnme <== ai2_classrep.???
insert into s4_classrep.equiclass_lstnme by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    LSTN_OUTPUT_TYPE:                   null,
    LSTN_RANGE_MAX:                     null,
    LSTN_RANGE_MIN:                     null,
    LSTN_RANGE_UNITS:                   null,
    LSTN_SIGNAL_TYPE:                   null,
    LSTN_SUPPLY_VOLTAGE:                null,
    LSTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNME';

.print 'LSTNMG'
-- LSTNMG # Magnetic Level Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lstnmg <== ai2_classrep.???
insert into s4_classrep.equiclass_lstnmg by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    LSTN_OUTPUT_TYPE:                   null,
    LSTN_RANGE_MAX:                     null,
    LSTN_RANGE_MIN:                     null,
    LSTN_RANGE_UNITS:                   null,
    LSTN_SIGNAL_TYPE:                   null,
    LSTN_SUPPLY_VOLTAGE:                null,
    LSTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNMG';

.print 'LSTNNU'
-- LSTNNU # Radioactive Source Level Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lstnnu <== ai2_classrep.???
insert into s4_classrep.equiclass_lstnnu by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    LSTN_RANGE_MAX:                     null,
    LSTN_RANGE_MIN:                     null,
    LSTN_RANGE_UNITS:                   null,
    LSTN_SIGNAL_TYPE:                   null,
    LSTN_SPECIFIC_ORDER_CODE:           null,
    LSTN_SUPPLY_VOLTAGE:                null,
    LSTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNNU';

.print 'LSTNOP'
-- LSTNOP # Optical Light Level Device
-- EQUIPMENT: OPTICAL LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnop <== ai2_classrep.equiclass_optical_level_instrument
insert into s4_classrep.equiclass_lstnop by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    LSTN_OUTPUT_TYPE:                   null,
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_TYPE:                   null,
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_optical_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNOP';


.print 'LSTNPR'
-- LSTNPR # Pressure converted for Level Device
-- EQUIPMENT: PRESSURE FOR LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnpr <== ai2_classrep.equiclass_pressure_for_level_instrument
insert or replace into s4_classrep.equiclass_lstnpr by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_pressure_for_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNPR';


.print 'LSTNPU'
-- LSTNPU # Ultrasonic Doppler Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lstnpu <== ai2_classrep.???
insert into s4_classrep.equiclass_lstnpu by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    LSTN_OUTPUT_TYPE:                   null,
    LSTN_RANGE_MAX:                     null,
    LSTN_RANGE_MIN:                     null,
    LSTN_RANGE_UNITS:                   null,
    LSTN_SIGNAL_TYPE:                   null,
    LSTN_SUPPLY_VOLTAGE:                null,
    LSTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNPU';



.print 'LSTNRD'
-- LSTNRD # Radar Level Device
-- s4_classrep.equiclass_lstnrd <== ai2_classrep.equiclass_radar_level_instrument
insert or replace into s4_classrep.equiclass_lstnrd by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_GUIDANCE:               not_applicable(),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_radar_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNRD';


.print 'LSTNTF'
-- LSTNTF # Vibrating Tuning Fork Level Device
-- EQUIPMENT: TUNING FORK LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstntf <== ai2_classrep.equiclass_tuning_fork_level_instrument
insert or replace into s4_classrep.equiclass_lstntf by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_OUTPUT_TYPE:                   not_applicable(),    -- TODO can this be deduced?
    LSTN_RANGE_MAX:                     not_applicable(),
    LSTN_RANGE_MIN:                     not_applicable(),
    LSTN_RANGE_UNITS:                   not_applicable(),
    LSTN_SIGNAL_TYPE:                   not_applicable(),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_tuning_fork_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNTF';

.print 'LSTNTP'
-- LSTNTP # Tipping Bucket Type Rain Gauge Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_lstntp <== ai2_classrep.???
insert into s4_classrep.equiclass_lstntp by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNTP';


.print 'LSTNUS'
-- LSTNUS # Sludge Blanket Level Device
-- EQUIPMENT: SLUDGE BLANKET LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnus <== ai2_classrep.equiclass_sludge_blanket_level_instrument
insert or replace into s4_classrep.equiclass_lstnus by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
    LSTN_TRANSDUCER_MODEL:              not_applicable(),
    LSTN_TRANSDUCER_SERIAL_NO:          not_applicable(),
    LSTN_TRANSMITTER_MODEL:             not_applicable(),
    LSTN_TRANSMITTER_SERIAL_NO:         not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_sludge_blanket_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNUS';


.print 'LSTNUT'
-- LSTNUT # Ultrasonic Time of Flight Level Device
-- EQUIPMENT: ULTRASONIC LEVEL INSTRUMENT
-- s4_classrep.equiclass_lstnut <== ai2_classrep.equiclass_ultrasonic_level_instrument
insert or replace into s4_classrep.equiclass_lstnut by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    LSTN_RANGE_MAX:                     t1."Rangemax",
    LSTN_RANGE_MIN:                     t1."Rangemin",
    LSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    LSTN_RELAY_1_FUNCTION:              t1."Relay 1 Function",
    LSTN_RELAY_1_OFF_LEVEL_M:           t1."Relay 1 off Level (m)",
    LSTN_RELAY_1_ON_LEVEL_M:            t1."Relay 1 on Level (m)",
    LSTN_RELAY_2_FUNCTION:              t1."Relay 2 Function",
    LSTN_RELAY_2_OFF_LEVEL_M:           t1."Relay 2 off Level (m)",
    LSTN_RELAY_2_ON_LEVEL_M:            t1."Relay 2 on Level (m)",
    LSTN_RELAY_3_FUNCTION:              t1."Relay 3 Function",
    LSTN_RELAY_3_OFF_LEVEL_M:           t1."Relay 3 off Level (m)",
    LSTN_RELAY_3_ON_LEVEL_M:            t1."Relay 3 on Level (m)",
    LSTN_RELAY_4_FUNCTION:              t1."Relay 4 Function",
    LSTN_RELAY_4_OFF_LEVEL_M:           t1."Relay 4 off Level (m)",
    LSTN_RELAY_4_ON_LEVEL_M:            t1."Relay 4 on Level (m)",
    LSTN_RELAY_5_FUNCTION:              t1."Relay 5 Function",
    LSTN_RELAY_5_OFF_LEVEL_M:           t1."Relay 5 off Level (m)",
    LSTN_RELAY_5_ON_LEVEL_M:            t1."Relay 5 on Level (m)",
    LSTN_RELAY_6_FUNCTION:              t1."Relay 6 Function",
    LSTN_RELAY_6_OFF_LEVEL_M:           t1."Relay 6 off Level (m)",
    LSTN_RELAY_6_ON_LEVEL_M:            t1."Relay 6 on Level (m)",
    LSTN_SET_TO_SNORT:                  not_applicable(),
    LSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    LSTN_SUPPLY_VOLTAGE:                not_applicable(),
    LSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
    LSTN_TRANSDUCER_MODEL:              t1."Transducer Type",
    LSTN_TRANSDUCER_SERIAL_NO:          t1."Transducer Serial No",
    LSTN_TRANSMITTER_MODEL:             not_applicable(),
    LSTN_TRANSMITTER_SERIAL_NO:         not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ultrasonic_level_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'LSTNUT';


.print 'MACTOR'
-- MACTOR # Macerator
-- EQUIPMENT: ???
-- s4_classrep.equiclass_mactor <== ai2_classrep.???
insert into s4_classrep.equiclass_mactor by name
select
    equipment_id:                       t.temp_id,
    MACT_RATED_POWER_KW:                null,
    MACT_RATED_SPEED_RPM:               null,
    MACT_RATED_VOLTAGE:                 null,
    MACT_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MACTOR';

.print 'MAGNCD'
-- MAGNCD # Magnetic Capture Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_magncd <== ai2_classrep.???
insert into s4_classrep.equiclass_magncd by name
select
    equipment_id:                       t.temp_id,
    MAGN_HEIGHT_MM:                     null,
    MAGN_LENGTH_MM:                     null,
    MAGN_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MAGNCD';


.print 'MCCEPA'
-- MCCEPA # Motor Control Centre Panel
-- EQUIPMENT: MCC UNIT
-- s4_classrep.equiclass_mccepa <== ai2_classrep.equiclass_mcc_unit
insert or replace into s4_classrep.equiclass_mccepa by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    MCCE_FAULT_RATING_KA:               t1."Fault Rating (kA)",
    MCCE_NUMBER_OF_PHASE:               not_applicable(),
    MCCE_NUMBER_OF_WAYS:                not_applicable(),
    MCCE_RATED_CURRENT_A:               not_applicable(),
    MCCE_RATED_VOLTAGE:                 t1."VoltageIn",
    MCCE_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    MCCE_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_mcc_unit t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MCCEPA';


.print 'METREL'
-- METREL # Electricity Meter
-- EQUIPMENT: ELECTRIC METER
-- s4_classrep.equiclass_metrel <== ai2_classrep.equiclass_electric_meter
insert or replace into s4_classrep.equiclass_metrel by name
select
    equipment_id:                       t.temp_id,  
    METR_HH_METER:                      t1."HH/nonHHsite",
    METR_MPAN_NUMBER:                   t1."MPANnumber",
    METR_NUMBER_OF_PHASE:               not_applicable(),
    METR_RATED_VOLTAGE:                 not_applicable(),
    METR_RATED_VOLTAGE_UNITS:           not_applicable(),
    METR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_electric_meter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'METREL';



.print 'MIXRRO'
-- MIXRRO # Rotary Mixer
-- EQUIPMENT: STIRRERS, MIXERS + AGITATORS
-- s4_classrep.equiclass_mixrro <== ai2_classrep.equiclass_stirrers_mixers_agitators
insert or replace into s4_classrep.equiclass_mixrro by name
select
    equipment_id:                       t.temp_id,  
    MIXR_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    MIXR_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_stirrers_mixers_agitators t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MIXRRO';


.print 'MIXRST'
-- MIXRST # Static Mixer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_mixrst <== ai2_classrep.???
insert into s4_classrep.equiclass_mixrst by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MIXRST';

.print 'MIXRSU'
-- MIXRSU # Submersible Mixer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_mixrsu <== ai2_classrep.???
insert into s4_classrep.equiclass_mixrsu by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    MIXR_IMPELLER_TYPE:                 null,
    MIXR_RATED_CURRENT_A:               null,
    MIXR_RATED_POWER_KW:                null,
    MIXR_RATED_SPEED_RPM:               null,
    MIXR_RATED_VOLTAGE:                 null,
    MIXR_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MIXRSU';

.print 'MOLPAP'
-- MOLPAP # Access Platform
-- EQUIPMENT: ???
-- s4_classrep.equiclass_molpap <== ai2_classrep.???
insert into s4_classrep.equiclass_molpap by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    MOLP_SAFE_WORKING_LOAD:             null,
    MOLP_SAFE_WORKING_LOAD_UNITS:       null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MOLPAP';

.print 'MOSWHM'
-- MOSWHM # Humidity measuring Moisture Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_moswhm <== ai2_classrep.???
insert into s4_classrep.equiclass_moswhm by name
select
    equipment_id:                       t.temp_id,
    MOSW_RANGE_MAX:                     null,
    MOSW_RANGE_MIN:                     null,
    MOSW_RANGE_UNITS:                   null,
    MOSW_RATED_VOLTAGE:                 null,
    MOSW_RATED_VOLTAGE_UNITS:           null,
    MOSW_SIGNAL_TYPE:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'MOSWHM';

.print 'NAVBBY'
-- NAVBBY # Navigation Buoy
-- EQUIPMENT: ???
-- s4_classrep.equiclass_navbby <== ai2_classrep.???
insert into s4_classrep.equiclass_navbby by name
select
    equipment_id:                       t.temp_id,
    NAVB_DIAMETER_MM:                   null,
    NAVB_HEIGHT_MM:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NAVBBY';

.print 'NETWCM'
-- NETWCM # Condition Monitoring Comms Network
-- EQUIPMENT: ???
-- s4_classrep.equiclass_netwcm <== ai2_classrep.???
insert into s4_classrep.equiclass_netwcm by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    NETW_INSTRUMENT_POWER_W:            null,
    NETW_SPECIFIC_ORDER_CODE:           null,
    NETW_SUPPLY_VOLTAGE:                null,
    NETW_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWCM';



.print 'NETWCO'
-- NETWCO # Network Node converting Signals
-- EQUIPMENT: NETWORK SWITCH
-- s4_classrep.equiclass_netwco <== ai2_classrep.equiclass_network_switch
insert or replace into s4_classrep.equiclass_netwco by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    NETW_INSTRUMENT_POWER_W:            not_applicable(),
    NETW_SUPPLY_VOLTAGE:                t1."VoltageIn",
    NETW_SUPPLY_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_network_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWCO';


.print 'NETWEN'
-- NETWEN # Ethernet Network Hub
-- EQUIPMENT: NETWORK SWITCH
-- s4_classrep.equiclass_netwen <== ai2_classrep.equiclass_network_switch
insert or replace into s4_classrep.equiclass_netwen by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          not_applicable(),
    NETW_SUPPLY_VOLTAGE:                t1."VoltageIn",
    NETW_SUPPLY_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_network_switch t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWEN';


.print 'NETWMB'
-- NETWMB # MODBUS Network Hub
-- EQUIPMENT: NETWORK
-- s4_classrep.equiclass_netwmb <== ai2_classrep.equiclass_network
insert or replace into s4_classrep.equiclass_netwmo by name
select
    equipment_id:                       t.temp_id, 
    IP_RATING:                          not_applicable(),
    NETW_SUPPLY_VOLTAGE:                t1."VoltageIn",
    NETW_SUPPLY_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_network t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWMB';


.print 'NETWMO'
-- NETWMO # Modem
-- EQUIPMENT: MODEM
-- s4_classrep.equiclass_netwmo <== ai2_classrep.equiclass_modem
insert or replace into s4_classrep.equiclass_netwmo by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    NETW_SUPPLY_VOLTAGE:                t1."VoltageIn",
    NETW_SUPPLY_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_modem t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWMO';


.print 'NETWPB'
-- NETWPB # PROFIBUS Network Hub
-- EQUIPMENT: ???
-- s4_classrep.equiclass_netwpb <== ai2_classrep.???
insert into s4_classrep.equiclass_netwpb by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    NETW_SUPPLY_VOLTAGE:                null,
    NETW_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWPB';




.print 'NETWRA'
-- NETWRA # Network Device connecting via Radio
-- EQUIPMENT: RADIO TX/RX CONTROL EQUIPMENT
-- s4_classrep.equiclass_netwra <== ai2_classrep.equiclass_radio_tx_rx_control_equipment
insert or replace into s4_classrep.equiclass_netwra by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    NETW_SUPPLY_VOLTAGE:                not_applicable(),
    NETW_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_radio_tx_rx_control_equipment t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWRA';


.print 'NETWTL'
-- NETWTL # Telemetry System Network Node
-- EQUIPMENT: TELEMETRY OUTSTATION
-- s4_classrep.equiclass_netwtl <== ai2_classrep.equiclass_telemetry_outstation
insert or replace into s4_classrep.equiclass_netwtl by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    NETW_SUPPLY_VOLTAGE:                not_applicable(),
    NETW_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_telemetry_outstation t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'NETWTL';


.print 'ODCOIO'
-- ODCOIO # Ionisation Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_odcoio <== ai2_classrep.???
insert into s4_classrep.equiclass_odcoio by name
select
    equipment_id:                       t.temp_id,
    ODCO_RATED_POWER_KW:                null,
    ODCO_RATED_VOLTAGE:                 null,
    ODCO_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ODCOIO';

.print 'ODSYAD'
-- ODSYAD # Odour Adsorber
-- EQUIPMENT: ???
-- s4_classrep.equiclass_odsyad <== ai2_classrep.???
insert into s4_classrep.equiclass_odsyad by name
select
    equipment_id:                       t.temp_id,
    ODSY_CAPACITY_M3:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ODSYAD';

.print 'ODSYFI'
-- ODSYFI # Odour Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_odsyfi <== ai2_classrep.???
insert into s4_classrep.equiclass_odsyfi by name
select
    equipment_id:                       t.temp_id,
    ODSY_CAPACITY_M3:                   null,
    ODSY_FILTER_CONST_MATERIAL:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ODSYFI';

.print 'ODSYSC'
-- ODSYSC # Odour Scrubber
-- EQUIPMENT: ???
-- s4_classrep.equiclass_odsysc <== ai2_classrep.???
insert into s4_classrep.equiclass_odsysc by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'ODSYSC';

.print 'OVFLSH'
-- OVFLSH # Overflow Shaft
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ovflsh <== ai2_classrep.???
insert into s4_classrep.equiclass_ovflsh by name
select
    equipment_id:                       t.temp_id,
    OVFL_CONSTRUCTION_MATERIAL:         null,
    OVFL_OVERFLOW_OD_LEVEL_M:           null,
    OVFL_SHAFT_HEIGHT_M:                null,
    OVFL_SHAFT_INTERNAL_DIAMETER_M:     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'OVFLSH';

.print 'OVFLSP'
-- OVFLSP # Spillway Channel Overflow
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ovflsp <== ai2_classrep.???
insert into s4_classrep.equiclass_ovflsp by name
select
    equipment_id:                       t.temp_id,
    OVFL_BASE_CONST_MATERIAL:           null,
    OVFL_OVERFLOW_OD_LEVEL_M:           null,
    OVFL_SPILLWAY_CHANNEL_DEPTH_M:      null,
    OVFL_SPILLWAY_CHANNEL_LENGTH_M:     null,
    OVFL_SPILLWAY_CHANNEL_WIDTH_M:      null,
    OVFL_WALL_CONST_MATERIAL:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'OVFLSP';

.print 'OVFLWE'
-- OVFLWE # Overflow
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ovflwe <== ai2_classrep.???
insert into s4_classrep.equiclass_ovflwe by name
select
    equipment_id:                       t.temp_id,
    OVFL_CONSTRUCTION_MATERIAL:         null,
    OVFL_OVERFLOW_LENGTH_M:             null,
    OVFL_OVERFLOW_OD_LEVEL_M:           null,
    OVFL_OVERFLOW_WIDTH_M:              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'OVFLWE';


.print 'PEIZHY'
-- PEIZHY # Hydraulic Type Piezometer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_peizhy <== ai2_classrep.???
insert into s4_classrep.equiclass_peizhy by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PEIZHY';

.print 'PEIZPN'
-- PEIZPN # Pneumatic Type Piezometer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_peizpn <== ai2_classrep.???
insert into s4_classrep.equiclass_peizpn by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PEIZPN';

.print 'PEIZVB'
-- PEIZVB # Vibrating Wire Piezometer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_peizvb <== ai2_classrep.???
insert into s4_classrep.equiclass_peizvb by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PEIZVB';

.print 'PELTER'
-- PELTER # Pelletiser
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pelter <== ai2_classrep.???
insert into s4_classrep.equiclass_pelter by name
select
    equipment_id:                       t.temp_id,
    PELT_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PELTER';

.print 'PIPERM'
-- PIPERM # Rising Main
-- EQUIPMENT: ???
-- s4_classrep.equiclass_piperm <== ai2_classrep.???
insert into s4_classrep.equiclass_piperm by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PIPERM';


.print 'POCPPA'
-- POCPPA # Power Changeover Panel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pocppa <== ai2_classrep.???
insert into s4_classrep.equiclass_pocppa by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    POCP_NUMBER_OF_PHASE:               null,
    POCP_RATED_CURRENT_A:               null,
    POCP_RATED_POWER_KW:                null,
    POCP_RATED_VOLTAGE:                 null,
    POCP_RATED_VOLTAGE_UNITS:           null,
    POCP_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'POCPPA';

.print 'PODEBA'
-- PODEBA # Battery Storage
-- EQUIPMENT: ???
-- s4_classrep.equiclass_podeba <== ai2_classrep.???
insert into s4_classrep.equiclass_podeba by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEBA';

.print 'PODEBC'
-- PODEBC # Battery Charger
-- EQUIPMENT: ???
-- s4_classrep.equiclass_podebc <== ai2_classrep.???
insert into s4_classrep.equiclass_podebc by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    PODE_CHARGING_CURRENT_MA:           null,
    PODE_RATED_POWER_KW:                null,
    PODE_RATED_VOLTAGE:                 null,
    PODE_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEBC';


.print 'PODEDL'
-- PODEDL # DC Power Supply for ELV Circuits
-- EQUIPMENT: POWER SUPPLY
-- s4_classrep.equiclass_podedl <== ai2_classrep.equiclass_power_supply
insert or replace into s4_classrep.equiclass_podedl by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    OUTPUT_RIPPLE:                      not_applicable(),
    PODE_INPUT_CURRENT_A:               t1."CurrentIn",
    PODE_INPUT_VOLTAGE:                 t1."VoltageIn",
    PODE_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    PODE_OUTPUT_CURRENT_A:              t1."CurrentOut",
    PODE_OUTPUT_VOLTAGE:                t1."VoltageOut",
    PODE_OUTPUT_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    PODE_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    PODE_TYPE:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_power_supply t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEDL';



.print 'PODEPC'
-- PODEPC # Phase Converter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_podepc <== ai2_classrep.???
insert into s4_classrep.equiclass_podepc by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    PODE_INPUT_PHASE:                   null,
    PODE_INPUT_VOLTAGE:                 null,
    PODE_INPUT_VOLTAGE_UNITS:           null,
    PODE_NUMBER_OF_PHASE:               null,
    PODE_OUTPUT_PHASE:                  null,
    PODE_OUTPUT_VOLTAGE:                null,
    PODE_OUTPUT_VOLTAGE_UNITS:          null,
    PODE_RATED_CURRENT_A:               null,
    PODE_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEPC';

.print 'PODEPF'
-- PODEPF # Power Supply Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_podepf <== ai2_classrep.???
insert into s4_classrep.equiclass_podepf by name
select
    equipment_id:                       t.temp_id,
    PODE_NUMBER_OF_PHASE:               null,
    PODE_RATED_VOLTAGE:                 null,
    PODE_RATED_VOLTAGE_UNITS:           null,
    PODE_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEPF';



.print 'PODETU'
-- PODETU # Telemetry Uninterruptable Power Supply
-- EQUIPMENT: POWER SUPPLY
-- s4_classrep.equiclass_podetu <== ai2_classrep.equiclass_power_supply
insert or replace into s4_classrep.equiclass_podetu by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    PODE_BATTERY_BACKUP_TIME_MIN:       not_applicable(),
    PODE_BATTERY_RECHARGE_TIME_H:       not_applicable(),
    PODE_INPUT_CURRENT_A:               t1."CurrentIn",
    PODE_INPUT_VOLTAGE:                 t1."VoltageIn",
    PODE_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    PODE_NUMBER_OF_PHASE:               not_applicable(),
    PODE_OUTPUT_CURRENT_A:              t1."CurrentOut",
    PODE_OUTPUT_VOLTAGE:                t1."VoltageOut",
    PODE_OUTPUT_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    PODE_RATED_TEMPERATURE_DEG_C:       not_applicable(),
    PODE_SLD_REF_NO:                    not_applicable(),
    RATED_POWER_KVA:                    convert_to_kva(t1."RatingUnits", t1."Rating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_power_supply t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODETU';


.print 'PODEUP'
-- PODEUP # Uninterruptable Power Supply
-- EQUIPMENT: POWER SUPPLY
-- s4_classrep.equiclass_podeup <== ai2_classrep.equiclass_power_supply
insert or replace into s4_classrep.equiclass_podeup by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
    PODE_BATTERY_BACKUP_TIME_MIN:       not_applicable(),
    PODE_BATTERY_RECHARGE_TIME_H:       not_applicable(),
    PODE_INPUT_CURRENT_A:               t1."CurrentIn",
    PODE_INPUT_VOLTAGE:                 t1."VoltageIn",
    PODE_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    PODE_NUMBER_OF_PHASE:               not_applicable(),
    PODE_OUTPUT_CURRENT_A:              t1."CurrentOut",
    PODE_OUTPUT_VOLTAGE:                t1."VoltageOut",
    PODE_OUTPUT_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    PODE_RATED_TEMPERATURE_DEG_C:       not_applicable(),
    PODE_SLD_REF_NO:                    not_applicable(),
    RATED_POWER_KVA:                    convert_to_kva(t1."RatingUnits", t1."Rating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_power_supply t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEUP';


.print 'PODEUP'
-- PODEUP # Uninterruptable Power Supply
-- EQUIPMENT: UPS SYSTEMS
-- s4_classrep.equiclass_podeup <== ai2_classrep.equiclass_ups_systems
insert or replace into s4_classrep.equiclass_podeup by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    PODE_BATTERY_BACKUP_TIME_MIN:       not_applicable(),
    PODE_BATTERY_RECHARGE_TIME_H:       not_applicable(),
    PODE_INPUT_CURRENT_A:               t1."CurrentIn" ,
    PODE_INPUT_VOLTAGE:                 t1."VoltageIn",
    PODE_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    PODE_NUMBER_OF_PHASE:               not_applicable(),
    PODE_OUTPUT_CURRENT_A:              not_applicable(),
    PODE_OUTPUT_VOLTAGE:                t1."VoltageOut",
    PODE_OUTPUT_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    PODE_RATED_TEMPERATURE_DEG_C:       not_applicable(),
    PODE_SLD_REF_NO:                    not_applicable(),
    RATED_POWER_KVA:                    convert_to_kva(t1."RatingUnits", t1."Rating"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ups_systems t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PODEUP';

.print 'POFCCP'
-- POFCCP # Power Factor Capacitor
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pofccp <== ai2_classrep.???
insert into s4_classrep.equiclass_pofccp by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    POFC_NUMBER_OF_PHASE:               null,
    POFC_RATED_CURRENT_A:               null,
    POFC_RATED_POWER_KW:                null,
    POFC_RATED_VOLTAGE:                 null,
    POFC_RATED_VOLTAGE_UNITS:           null,
    POFC_SLD_REF_NO:                    null,
    RATED_POWER_KVAR:                   null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'POFCCP';

.print 'POGEAC'
-- POGEAC # Alternator
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pogeac <== ai2_classrep.???
insert into s4_classrep.equiclass_pogeac by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    POGE_FIXED_OR_MOBILE:               null,
    POGE_FRAME_SIZE:                    null,
    POGE_LOSS_OF_MAINS_PROTECTION:      null,
    POGE_NUMBER_OF_PHASE:               null,
    POGE_RATED_CURRENT_A:               null,
    POGE_RATED_SPEED_RPM:               null,
    POGE_RATED_VOLTAGE:                 null,
    POGE_RATED_VOLTAGE_UNITS:           null,
    POGE_VOLTAGE_REGULATION:            null,
    RATED_POWER_KVA:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'POGEAC';

.print 'POGESP'
-- POGESP # Solar Photovoltaic Panel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pogesp <== ai2_classrep.???
insert into s4_classrep.equiclass_pogesp by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    POGE_MAX_POWER_KW:                  null,
    POGE_PANEL_LENGTH_MM:               null,
    POGE_PANEL_WIDTH_MM:                null,
    POGE_SHORT_CIRCUIT_CURRENT_KA:      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'POGESP';

.print 'PROFAC'
-- PROFAC # Activated Carbon Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profac <== ai2_classrep.???
insert into s4_classrep.equiclass_profac by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFAC';

.print 'PROFBA'
-- PROFBA # Biological Aeration Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profba <== ai2_classrep.???
insert into s4_classrep.equiclass_profba by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFBA';

.print 'PROFCF'
-- PROFCF # Continuous Flow Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profcf <== ai2_classrep.???
insert into s4_classrep.equiclass_profcf by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
    PROF_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFCF';

.print 'PROFCT'
-- PROFCT # Contact Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profct <== ai2_classrep.???
insert into s4_classrep.equiclass_profct by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFCT';

.print 'PROFCW'
-- PROFCW # Constructed Wetland
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profcw <== ai2_classrep.???
insert into s4_classrep.equiclass_profcw by name
select
    equipment_id:                       t.temp_id,
    PROF_SURFACE_AREA_M2:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFCW';

.print 'PROFDM'
-- PROFDM # Drum Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profdm <== ai2_classrep.???
insert into s4_classrep.equiclass_profdm by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFDM';

.print 'PROFHR'
-- PROFHR # High Rate Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profhr <== ai2_classrep.???
insert into s4_classrep.equiclass_profhr by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFHR';

.print 'PROFME'
-- PROFME # Membrane Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profme <== ai2_classrep.???
insert into s4_classrep.equiclass_profme by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFME';

.print 'PROFNI'
-- PROFNI # Nitrifying Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profni <== ai2_classrep.???
insert into s4_classrep.equiclass_profni by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFNI';

.print 'PROFPA'
-- PROFPA # Cloth Media Disc Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profpa <== ai2_classrep.???
insert into s4_classrep.equiclass_profpa by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_TYPE:             null,
    SPECIFIC_MODEL:                     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFPA';

.print 'PROFPC'
-- PROFPC # Percolating Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profpc <== ai2_classrep.???
insert into s4_classrep.equiclass_profpc by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFPC';

.print 'PROFPR'
-- PROFPR # Pressure Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profpr <== ai2_classrep.???
insert into s4_classrep.equiclass_profpr by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFPR';

.print 'PROFRB'
-- PROFRB # WW RBC(Bio Disc)
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profrb <== ai2_classrep.???
insert into s4_classrep.equiclass_profrb by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFRB';

.print 'PROFRG'
-- PROFRG # Rapid Gravity Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profrg <== ai2_classrep.???
insert into s4_classrep.equiclass_profrg by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
    PROF_FILTER_MEDIA_SIZE:             null,
    PROF_FILTER_MEDIA_TYPE:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFRG';


.print 'PROFSA'
-- PROFSA # Submerged Aerated Process Filter
-- EQUIPMENT: WW CLOTH MEDIA FILTER
-- s4_classrep.equiclass_profsa <== ai2_classrep.equiclass_ww_cloth_media_filter
insert or replace into s4_classrep.equiclass_profsa by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         not_applicable(),
    PROF_FILTER_MEDIA_SIZE:             not_applicable(),
    PROF_FILTER_MEDIA_TYPE:             not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_cloth_media_filter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFSA';


.print 'PROFSA'
-- PROFSA # Submerged Aerated Process Filter
-- EQUIPMENT: WW PERCOLATING FILTER
-- s4_classrep.equiclass_profsa <== ai2_classrep.equiclass_ww_percolating_filter
insert or replace into s4_classrep.equiclass_profsa by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         not_applicable(),
    PROF_FILTER_MEDIA_SIZE:             not_applicable(),
    PROF_FILTER_MEDIA_TYPE:             not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_percolating_filter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFPC';


.print 'PROFSN'
-- PROFSN # Sand Filter
-- s4_classrep.equiclass_profsn <== ai2_classrep.equiclass_ww_sand_filter
insert or replace into s4_classrep.equiclass_profsn by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         not_applicable(),
    PROF_FILTER_MEDIA_TYPE:             'SAND',
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_sand_filter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFSN';


.print 'PROFSS'
-- PROFSS # Slow Sand Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_profss <== ai2_classrep.???
insert into s4_classrep.equiclass_profss by name
select
    equipment_id:                       t.temp_id,
    PROF_FILTER_CONST_MATERIAL:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PROFSS';



.print 'PSTNDI'
-- PSTNDI # Diaphragm Type Pressure Device
-- EQUIPMENT: DIFFERENTIAL PRESSURE FLOW INSTRUMENT
-- s4_classrep.equiclass_pstndi <== ai2_classrep.equiclass_differential_pressure_flow_instrument
insert or replace into s4_classrep.equiclass_pstndi by name
select
    equipment_id:                       t.temp_id,  
    PSTN_PRESSURE_INSTRUMENT_TYPE:     'DIFFERENTIAL',
    PSTN_RANGE_MAX:                     t1."Rangemax",
    PSTN_RANGE_MIN:                     t1."Rangemin",
    PSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    PSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    PSTN_SUPPLY_VOLTAGE:                not_applicable(),
    PSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_differential_pressure_flow_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PSTNDI';


.print 'PSTNDI'
-- PSTNDI # Diaphragm Type Pressure Device
-- EQUIPMENT: GAUGE PRESSURE
-- s4_classrep.equiclass_pstndi <== ai2_classrep.equiclass_gauge_pressure
insert or replace into s4_classrep.equiclass_pstndi by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    PSTN_PRESSURE_INSTRUMENT_TYPE:     'GAUGE',
    PSTN_RANGE_MAX:                     t1."Rangemax",
    PSTN_RANGE_MIN:                     t1."Rangemin",
    PSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    PSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    PSTN_SUPPLY_VOLTAGE:                t1."VoltageIn",
    PSTN_SUPPLY_VOLTAGE_UNITS:          get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_gauge_pressure t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PSTNDI';



.print 'PSTNDI'
-- PSTNDI # Diaphragm Type Pressure Device
-- s4_classrep.equiclass_pstndi <== ai2_classrep.equiclass_pressure_switches
insert or replace into s4_classrep.equiclass_pstndi by name
select
    equipment_id:                       t.temp_id,  
    PSTN_PRESSURE_INSTRUMENT_TYPE:      not_applicable(),
    PSTN_RANGE_MAX:                     t1."Rangemax",
    PSTN_RANGE_MIN:                     t1."Rangemin",
    PSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    PSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    PSTN_SUPPLY_VOLTAGE:                not_applicable(),
    PSTN_SUPPLY_VOLTAGE_UNITS:          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_pressure_switches t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PSTNDI';


.print 'PTDESP'
-- PTDESP # Surge Protection Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ptdesp <== ai2_classrep.???
insert into s4_classrep.equiclass_ptdesp by name
select
    equipment_id:                       t.temp_id,
    PTDE_NUMBER_OF_PHASE:               null,
    PTDE_RATED_VOLTAGE:                 null,
    PTDE_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PTDESP';



.print 'PUMPAX'
-- PUMPAX # Axial Pump
-- EQUIPMENT: AXIAL PUMP
-- s4_classrep.equiclass_pumpax <== ai2_classrep.equiclass_axial_pump
insert or replace into s4_classrep.equiclass_pumpax by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    PUMP_IMPELLER_TYPE:                 t1."ImpellerType",
    PUMP_INLET_SIZE_MM:                 not_applicable(),
    PUMP_OUTLET_SIZE_MM:                not_applicable(),
    PUMP_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    PUMP_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_axial_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPAX';

.print 'PUMPBH'
-- PUMPBH # Borehole Pump
-- EQUIPMENT: BOREHOLE PUMP
-- s4_classrep.equiclass_pumpbh <== ai2_classrep.equiclass_borehole_pump
insert or replace into s4_classrep.equiclass_pumpbh by name
select
    equipment_id:                       t.temp_id, 
    PUMP_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    PUMP_INSTALLED_DESIGN_HEAD_M:       convert_to_metres(t1."DutyHeadUnits", t1."DutyHead"),
    PUMP_NUMBER_OF_STAGE:               t1."NoOfStages",
    PUMP_OUTLET_SIZE_MM:                convert_to_millimetres(t1."SizeUnits", t1."Size"),
    PUMP_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    PUMP_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_borehole_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPBH';



.print 'PUMPCE'
-- PUMPCE # Centrifugal Pump
-- EQUIPMENT: CENTRIFUGAL PUMP
-- s4_classrep.equiclass_pumpce <== ai2_classrep.equiclass_centrifugal_pump
insert or replace into s4_classrep.equiclass_pumpce by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    PUMP_IMPELLER_TYPE:                 t1."ImpellerType",
    PUMP_INLET_SIZE_MM:                 convert_to_millimetres(t1."SizeUnits", t1."Size"),
    PUMP_INSTALLED_DESIGN_HEAD_M:       convert_to_metres(t1."DutyHeadUnits", t1."DutyHead"),
    PUMP_MEDIA_TYPE:                    not_applicable(),
    PUMP_NUMBER_OF_STAGE:               t1."NoOfStages",
    PUMP_OUTLET_SIZE_MM:                not_applicable(),
    PUMP_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    PUMP_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_centrifugal_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPCE';


.print 'PUMPDI'
-- PUMPDI # Diaphragm Pump
-- EQUIPMENT: DIAPHRAGM PUMP
-- s4_classrep.equiclass_pumpdi <== ai2_classrep.equiclass_diaphragm_pump
insert or replace into s4_classrep.equiclass_pumpdi by name
select
    equipment_id:                       t.temp_id,  
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t2."InsulationClass"),
    IP_RATING:                          get_ip_rating(t2."IPRating"),
    PUMP_DIAPHRAGM_MATERIAL:            get_diaphragm_material(t1."Diaphragm Material"),
    PUMP_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    PUMP_INLET_SIZE_MM:                 convert_to_millimetres(t1."SizeUnits", t1."Size"),
    PUMP_INSTALLED_DESIGN_HEAD_M:       convert_to_metres(t1."DutyHeadUnits", t1."DutyHead"),
    PUMP_MEDIA_TYPE:                    not_applicable(),
    PUMP_MOTOR_TYPE:                    get_en483_integral_motor_type(t2."IntegralMotorType"),    -- imm or non-imm
    PUMP_OUTLET_SIZE_MM:                not_applicable(),
    PUMP_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    PUMP_RATED_SPEED_RPM:               t1."Speed(RPM)",
from equi_translate.worklist t
left join ai2_classrep.equiclass_diaphragm_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
left join ai2_classrep.equimixin_integral_motor t2 on t2.ai2_pli_number = t.ai2_pli_number    
where t.equi_class = 'PUMPDI';


.print 'PUMPEJ'
-- PUMPEJ # Ejector Pump
-- s4_classrep.equiclass_pumpej <== ai2_classrep.equiclass_ejector_pump
insert or replace into s4_classrep.equiclass_pumpej by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    PUMP_INLET_SIZE_MM:                 convert_to_millimetres(t1."SizeUnits", t1."Size"),
    PUMP_OUTLET_SIZE_MM:                not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ejector_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPEJ';


.print 'PUMPGE'
-- PUMPGE # Gear Pump
-- s4_classrep.equiclass_pumpge <== ai2_classrep.equiclass_gear_pump
insert or replace into s4_classrep.equiclass_pumpge by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_gear_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPGE';

.print 'PUMPHR'
-- PUMPHR # Helical Rotor Pump
-- s4_classrep.equiclass_pumphr <== ai2_classrep.equiclass_progressive_cavity_pump
insert or replace into s4_classrep.equiclass_pumphr by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_MEDIA_TYPE:                    null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_PRESSURE_BAR:            null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_progressive_cavity_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPHR';


.print 'PUMPLO'
-- PUMPLO # Lobe Pump
-- EQUIPMENT: ???
-- s4_classrep.equiclass_pumplo <== ai2_classrep.???
insert into s4_classrep.equiclass_pumplo by name
select
    equipment_id:                       t.temp_id,
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPLO';



.print 'PUMPMA'
-- PUMPMA # Maceration Pump
-- s4_classrep.equiclass_pumpma <== ai2_classrep.equiclass_macipump
insert or replace into s4_classrep.equiclass_pumpma by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_macipump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPMA';


.print 'PUMPPB'
-- PUMPPB # Peristaltic Buffer Pump
-- s4_classrep.equiclass_pumppb <== ai2_classrep.equiclass_peristaltic_pump
insert or replace into s4_classrep.equiclass_pumppb by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_HOSE_EXTERNAL_DIAMETER_MM:     null,
    PUMP_HOSE_INTERNAL_DIAMETER_MM:     null,
    PUMP_HOSE_LENGTH_MM:                null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_LUBRICANT_TYPE:                null,
    PUMP_LUBRICANT_VOLUME_LTRS_L:       null,
    PUMP_RATED_CURRENT_A:               null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
    PUMP_RATED_VOLTAGE:                 null,
    PUMP_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_peristaltic_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPPB';


.print 'PUMPPE'
-- PUMPPE # Peristaltic Pump
-- s4_classrep.equiclass_pumppe <== ai2_classrep.equiclass_peristaltic_pump
insert or replace into s4_classrep.equiclass_pumppe by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_HOSE_EXTERNAL_DIAMETER_MM:     null,
    PUMP_HOSE_INTERNAL_DIAMETER_MM:     null,
    PUMP_HOSE_LENGTH_MM:                null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_LUBRICANT_TYPE:                null,
    PUMP_LUBRICANT_VOLUME_LTRS_L:       null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_peristaltic_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPPE';


.print 'PUMPPG'
-- PUMPPG # Plunger Pump
-- s4_classrep.equiclass_pumppg <== ai2_classrep.equiclass_plunger_pump
insert or replace into s4_classrep.equiclass_pumppg by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_PRESSURE_BAR:            null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_plunger_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPPG';


.print 'PUMPRA'
-- PUMPRA # Ram Pump
-- s4_classrep.equiclass_pumpra <== ai2_classrep.equiclass_ram_pump
insert or replace into s4_classrep.equiclass_pumpra by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_PRESSURE_BAR:            null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_ram_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPRA';


.print 'PUMPSC'
-- PUMPSC # Screw Pump
-- s4_classrep.equiclass_pumpsc <== ai2_classrep.equiclass_screw_pump
insert or replace into s4_classrep.equiclass_pumpsc by name
select
    equipment_id:                       t.temp_id, 
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INSTALLED_DESIGN_HEAD_M:       null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_screw_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPSC';

-- PUMPSU # Submersible Pump



.print 'PUMPVA'
-- PUMPVA # Vacuum Pump
-- s4_classrep.equiclass_pumpva <== ai2_classrep.equiclass_vacuum_pump
insert or replace into s4_classrep.equiclass_pumpva by name
select
    equipment_id:                       t.temp_id,  
    PUMP_FLOW_LITRES_PER_SEC:           null,
    PUMP_INLET_SIZE_MM:                 null,
    PUMP_OUTLET_SIZE_MM:                null,
    PUMP_RATED_POWER_KW:                null,
    PUMP_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_vacuum_pump t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'PUMPVA';



.print 'REATRE'
-- REATRE # Reactor
-- EQUIPMENT: ???
-- s4_classrep.equiclass_reatre <== ai2_classrep.???
insert into s4_classrep.equiclass_reatre by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    INSULATION_LEVELS:                  null,
    IP_RATING:                          null,
    REAT_COOLING_TYPE:                  null,
    REAT_DIAGRAM:                       null,
    REAT_FREQUENCY_RATING_RANGE_HZ:     null,
    REAT_IMPEDANCE_OHM:                 null,
    REAT_INSULATING_LIQUID_LTRS_L:      null,
    REAT_INSULATING_LIQUID_TYPE:        null,
    REAT_MASS_CORE_WINDINGS_KG:         null,
    REAT_MASS_INSULATING_LIQUID_KG:     null,
    REAT_NUMBER_OF_PHASE:               null,
    REAT_RATED_CURRENT_A:               null,
    REAT_RATED_POWER_KW:                null,
    REAT_RATED_VOLTAGE:                 null,
    REAT_RATED_VOLTAGE_UNITS:           null,
    REAT_SHORT_CIRCUIT_CURRENT_KA:      null,
    REAT_SHORT_CIRCUIT_DURATION_S:      null,
    REAT_TEMPERATURE_RISE_K:            null,
    REAT_TOTAL_MASS_KG:                 null,
    REAT_TRANSPORTATION_MASS_KG:        null,
    REAT_TYPE:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'REATRE';


.print 'RELYPF'
-- RELYPF # Phase Failure Relay
-- EQUIPMENT: ???
-- s4_classrep.equiclass_relypf <== ai2_classrep.???
insert into s4_classrep.equiclass_relypf by name
select
    equipment_id:                       t.temp_id,
    RELY_NUMBER_OF_PHASE:               null,
    RELY_RATED_VOLTAGE:                 null,
    RELY_RATED_VOLTAGE_UNITS:           null,
    RELY_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'RELYPF';

.print 'RESVOW'
-- RESVOW # Open Water Reservoir
-- EQUIPMENT: ???
-- s4_classrep.equiclass_resvow <== ai2_classrep.???
insert into s4_classrep.equiclass_resvow by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'RESVOW';


.print 'SAMPCH'
-- SAMPCH # Refrigerated Unit for Liquid Samples
-- s4_classrep.equiclass_sampch <== ai2_classrep.equiclass_urban_wastewater_sampler
insert or replace into s4_classrep.equiclass_sampch by name
select
    equipment_id:                       t.temp_id,  
    SAMP_INSTRUMENT_POWER_W:            null,
    SAMP_SAMPLE_VOLUME_ML:              null,
    SAMP_SUPPLY_VOLTAGE:                null,
    SAMP_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_urban_wastewater_sampler t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SAMPCH';

.print 'SAMPCY'
-- SAMPCY # Unit to store Cryptosporidium Samples
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sampcy <== ai2_classrep.???
insert into s4_classrep.equiclass_sampcy by name
select
    equipment_id:                       t.temp_id,
    SAMP_INSTRUMENT_POWER_W:            null,
    SAMP_SAMPLE_VOLUME_ML:              null,
    SAMP_SPECIFIC_ORDER_CODE:           null,
    SAMP_SUPPLY_VOLTAGE:                null,
    SAMP_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SAMPCY';

.print 'SAMPPB'
-- SAMPPB # Plumbosolvency Sampler Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_samppb <== ai2_classrep.???
insert into s4_classrep.equiclass_samppb by name
select
    equipment_id:                       t.temp_id,
    SAMP_INSTRUMENT_POWER_W:            null,
    SAMP_RATED_TEMPERATURE_DEG_C:       null,
    SAMP_RATED_VOLTAGE:                 null,
    SAMP_RATED_VOLTAGE_UNITS:           null,
    SAMP_URN:                           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SAMPPB';

.print 'SCPRLS'
-- SCPRLS # Linear Scraper
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scprls <== ai2_classrep.???
insert into s4_classrep.equiclass_scprls by name
select
    equipment_id:                       t.temp_id,
    SCPR_LENGTH_M:                      null,
    SCPR_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCPRLS';

.print 'SCPRRO'
-- SCPRRO # Rotary Scraper
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scprro <== ai2_classrep.???
insert into s4_classrep.equiclass_scprro by name
select
    equipment_id:                       t.temp_id,
    SCPR_LENGTH_M:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCPRRO';


.print 'SCRFBA'
-- SCRFBA # Band Screen
-- s4_classrep.equiclass_scrfba <== ai2_classrep.equiclass_screens
insert or replace into s4_classrep.equiclass_scrfba by name
select
    equipment_id:                       t.temp_id,  
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_screens t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFBA';

.print 'SCRFBR'
-- SCRFBR # Brush Screen
-- s4_classrep.equiclass_scrfbr <== ai2_classrep.equiclass_screens
insert or replace into s4_classrep.equiclass_scrfbr by name
select
    equipment_id:                       t.temp_id,  
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_screens t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFBR';


.print 'SCRFDC'
-- SCRFDC # Drum Screen
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfdc <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfdc by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFDC';



.print 'SCRFES'
-- SCRFES # Escalator Fine Screen
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfes <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfes by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFES';


.print 'SCRFRB'
-- SCRFRB # Raked Bar Screen
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfrb <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfrb by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFRB';


.print 'SCRFRS'
-- SCRFRS # Replaceable Screening Sack
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfrs <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfrs by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFRS';


.print 'SCRFSE'
-- SCRFSE # Step Screen
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfse <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfse by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFSE';



.print 'SCRFST'
-- SCRFST # Static Screen
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scrfst <== ai2_classrep.???
insert into s4_classrep.equiclass_scrfst by name
select
    equipment_id:                       t.temp_id,
    SCRF_APERTURE_SIZE_MM:              null,
    SCRF_APERTURE_TYPE:                 null,
    SCRF_FLOW_LITRES_PER_SEC:           null,
    SCRF_SCREEN_LENGTH_MM:              null,
    SCRF_SCREEN_PANEL_MATERIAL:         null,
    SCRF_SCREEN_WIDTH_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCRFST';


.print 'SCUMSY'
-- SCUMSY # Scum Removal System
-- EQUIPMENT: ???
-- s4_classrep.equiclass_scumsy <== ai2_classrep.???
insert into s4_classrep.equiclass_scumsy by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SCUMSY';



.print 'SECDGR'
-- SECDGR # Grill
-- EQUIPMENT: ???
-- s4_classrep.equiclass_secdgr <== ai2_classrep.???
insert into s4_classrep.equiclass_secdgr by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SECDGR';

.print 'SECDRD'
-- SECDRD # Roller Shutter Door
-- EQUIPMENT: ???
-- s4_classrep.equiclass_secdrd <== ai2_classrep.???
insert into s4_classrep.equiclass_secdrd by name
select
    equipment_id:                       t.temp_id,
    SECD_HEIGHT_MM:                     null,
    SECD_SHUTTER_OPERATION:             null,
    SECD_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SECDRD';

.print 'SECDSG'
-- SECDSG # Security Gate
-- EQUIPMENT: ???
-- s4_classrep.equiclass_secdsg <== ai2_classrep.???
insert into s4_classrep.equiclass_secdsg by name
select
    equipment_id:                       t.temp_id,
    SECD_HEIGHT_MM:                     null,
    SECD_LENGTH_MM:                     null,
    SECD_TYPE:                          null,
    SECD_WIDTH_MM:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SECDSG';

.print 'SFERBA'
-- SFERBA # Breathing Apparatus Cylinder
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sferba <== ai2_classrep.???
insert into s4_classrep.equiclass_sferba by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    SFER_CYLINDER_MATERIAL:             null,
    SFER_DURATION_MIN:                  null,
    SFER_SAFE_WORKING_PRESSURE_BAR:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SFERBA';

.print 'SFEREB'
-- SFEREB # Emergency Breathing Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sfereb <== ai2_classrep.???
insert into s4_classrep.equiclass_sfereb by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    SFER_CYLINDER_MATERIAL:             null,
    SFER_DURATION_MIN:                  null,
    SFER_SAFE_WORKING_PRESSURE_BAR:     null,
    SFER_STANDARDS:                     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SFEREB';

.print 'SFERLB'
-- SFERLB # Life Buoy
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sferlb <== ai2_classrep.???
insert into s4_classrep.equiclass_sferlb by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SFERLB';

.print 'SFERPB'
-- SFERPB # Portable Breathing Apparatus
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sferpb <== ai2_classrep.???
insert into s4_classrep.equiclass_sferpb by name
select
    equipment_id:                       t.temp_id,
    INSPECTION_FREQUENCY_MONTHS:        null,
    SFER_DURATION_MIN:                  null,
    SFER_SAFE_WORKING_PRESSURE_BAR:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SFERPB';

.print 'SGERBP'
-- SGERBP # Bypass Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerbp <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerbp by name
select
    equipment_id:                       t.temp_id,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERBP';

.print 'SGERCF'
-- SGERCF # Contactor Feeder
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgercf <== ai2_classrep.???
insert into s4_classrep.equiclass_sgercf by name
select
    equipment_id:                       t.temp_id,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERCF';

.print 'SGERCO'
-- SGERCO # Changeover Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerco <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerco by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SGER_FAULT_RATING_KA:               null,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_POWER_KW:                null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERCO';

.print 'SGEREI'
-- SGEREI # Electrical Isolation Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerei <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerei by name
select
    equipment_id:                       t.temp_id,
    SGER_FUSE_RATING_A:                 null,
    SGER_INPUT_VOLTAGE:                 null,
    SGER_INPUT_VOLTAGE_UNITS:           null,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_NUMBER_OF_WAYS:                null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_POWER_KW:                null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGEREI';

.print 'SGERFC'
-- SGERFC # Fuse Connection Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerfc <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerfc by name
select
    equipment_id:                       t.temp_id,
    SGER_FUSE_RATING_A:                 null,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_NUMBER_OF_WAYS:                null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_POWER_KW:                null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERFC';

.print 'SGERFS'
-- SGERFS # Fused Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerfs <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerfs by name
select
    equipment_id:                       t.temp_id,
    SGER_FUSE_RATING_A:                 null,
    SGER_NUMBER_OF_PHASE:               null,
    SGER_NUMBER_OF_WAYS:                null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_POWER_KW:                null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERFS';

.print 'SGERIS'
-- SGERIS # Isolator Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgeris <== ai2_classrep.???
insert into s4_classrep.equiclass_sgeris by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SGER_INPUT_CURRENT_A:               null,
    SGER_INPUT_VOLTAGE:                 null,
    SGER_INPUT_VOLTAGE_UNITS:           null,
    SGER_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERIS';

.print 'SGERNE'
-- SGERNE # Neutral Earth Contactor
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerne <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerne by name
select
    equipment_id:                       t.temp_id,
    SGER_COOLING_TYPE:                  null,
    SGER_DURATION_MIN:                  null,
    SGER_MANUFACTURING_TOLERANCE:       null,
    SGER_RESISTANCE_AT_20DEGC_OHM:      null,
    SGER_RESISTOR_GRID_MATERIAL:        null,
    SGER_SLD_REF_NO:                    null,
    SGER_SYSTEM_VOLTAGE:                null,
    SGER_SYSTEM_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERNE';

.print 'SGEROS'
-- SGEROS # Oil Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgeros <== ai2_classrep.???
insert into s4_classrep.equiclass_sgeros by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SGER_FAULT_RATING_KA:               null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGEROS';

.print 'SGERRM'
-- SGERRM # Ring Main Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgerrm <== ai2_classrep.???
insert into s4_classrep.equiclass_sgerrm by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SGER_CIRCUIT_BREAKER_RATING_A:      null,
    SGER_CT_RATIO:                      null,
    SGER_FAULT_RATING_KA:               null,
    SGER_PROTECTION_RELAY_TYPE:         null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
    SGER_TALLUS_UNIT:                   null,
    SGER_TYPE:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERRM';

.print 'SGERSF'
-- SGERSF # SF6 Switch
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sgersf <== ai2_classrep.???
insert into s4_classrep.equiclass_sgersf by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SGER_FAULT_RATING_KA:               null,
    SGER_RATED_CURRENT_A:               null,
    SGER_RATED_VOLTAGE:                 null,
    SGER_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SGERSF';

.print 'SHWRDE'
-- SHWRDE # Domestic Electrical Shower
-- EQUIPMENT: ???
-- s4_classrep.equiclass_shwrde <== ai2_classrep.???
insert into s4_classrep.equiclass_shwrde by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SHWR_RATED_VOLTAGE:                 null,
    SHWR_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SHWRDE';



.print 'SIGGUS'
-- SIGGUS # Ultrasonic Signal Generator
-- EQUIPMENT: ???
-- s4_classrep.equiclass_siggus <== ai2_classrep.???
insert into s4_classrep.equiclass_siggus by name
select
    equipment_id:                       t.temp_id,
    SIGG_FREQUENCY_KHZ:                 null,
    SIGG_RATED_POWER_W:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SIGGUS';

.print 'SIGNSA'
-- SIGNSA # Safety Sign
-- EQUIPMENT: ???
-- s4_classrep.equiclass_signsa <== ai2_classrep.???
insert into s4_classrep.equiclass_signsa by name
select
    equipment_id:                       t.temp_id,
    SIGN_TYPE:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SIGNSA';

.print 'SILOXX'
-- SILOXX # Silo
-- EQUIPMENT: ???
-- s4_classrep.equiclass_siloxx <== ai2_classrep.???
insert into s4_classrep.equiclass_siloxx by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SILOXX';

.print 'SKIMDE'
-- SKIMDE # Decanter Skimmer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_skimde <== ai2_classrep.???
insert into s4_classrep.equiclass_skimde by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SKIMDE';

.print 'SKIMLN'
-- SKIMLN # Linear Skimmer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_skimln <== ai2_classrep.???
insert into s4_classrep.equiclass_skimln by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SKIMLN';

.print 'SLABSL'
-- SLABSL # Slab
-- EQUIPMENT: ???
-- s4_classrep.equiclass_slabsl <== ai2_classrep.???
insert into s4_classrep.equiclass_slabsl by name
select
    equipment_id:                       t.temp_id,
    SLAB_LENGTH_M:                      null,
    SLAB_SIDE_DEPTH_M:                  null,
    SLAB_SURFACE_AREA_M2:               null,
    SLAB_WIDTH_M:                       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLABSL';

.print 'SLIPLN'
-- SLIPLN # Linear Slide Assembly
-- EQUIPMENT: ???
-- s4_classrep.equiclass_slipln <== ai2_classrep.???
insert into s4_classrep.equiclass_slipln by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SLIP_NUMBER_OF_BRUSHES:             null,
    SLIP_RATED_CURRENT_A:               null,
    SLIP_RATED_POWER_KW:                null,
    SLIP_RATED_TEMPERATURE_DEG_C:       null,
    SLIP_RATED_VOLTAGE:                 null,
    SLIP_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLIPLN';



.print 'SLIPRA'
-- SLIPRA # Slip Ring Assembly
-- s4_classrep.equiclass_slipra <== ai2_classrep.equiclass_slip_ring_assembly
insert or replace into s4_classrep.equiclass_slipra by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          null,
    SLIP_NUMBER_OF_BRUSHES:             null,
    SLIP_RATED_CURRENT_A:               null,
    SLIP_RATED_POWER_KW:                null,
    SLIP_RATED_VOLTAGE:                 null,
    SLIP_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_slip_ring_assembly t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLIPRA';


.print 'SLPRBE'
-- SLPRBE # Belt Press
-- EQUIPMENT: ???
-- s4_classrep.equiclass_slprbe <== ai2_classrep.???
insert into s4_classrep.equiclass_slprbe by name
select
    equipment_id:                       t.temp_id,
    SLPR_BELT_WIDTH_MM:                 null,
    SLPR_FLOW_CUBIC_METRE_PER_HOUR:     null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLPRBE';

.print 'SLPRPL'
-- SLPRPL # Plate Press
-- EQUIPMENT: ???
-- s4_classrep.equiclass_slprpl <== ai2_classrep.???
insert into s4_classrep.equiclass_slprpl by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLPRPL';

.print 'SLPRSP'
-- SLPRSP # Screw Press
-- EQUIPMENT: ???
-- s4_classrep.equiclass_slprsp <== ai2_classrep.???
insert into s4_classrep.equiclass_slprsp by name
select
    equipment_id:                       t.temp_id,
    SLPR_NUMBER_SCREWS:                 null,
    SLPR_RATED_POWER_KW:                null,
    SLPR_SCREW_DIAMETER_MM:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SLPRSP';

.print 'SOCKET'
-- SOCKET # Panel Socket
-- EQUIPMENT: ???
-- s4_classrep.equiclass_socket <== ai2_classrep.???
insert into s4_classrep.equiclass_socket by name
select
    equipment_id:                       t.temp_id,
    SOCK_NUMBER_OF_PHASE:               null,
    SOCK_RATED_CURRENT_A:               null,
    SOCK_RATED_VOLTAGE:                 null,
    SOCK_RATED_VOLTAGE_UNITS:           null,
    SOCK_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SOCKET';

.print 'SOCKGE'
-- SOCKGE # Generator Connection
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sockge <== ai2_classrep.???
insert into s4_classrep.equiclass_sockge by name
select
    equipment_id:                       t.temp_id,
    SOCK_CONNECTION_TYPE:               null,
    SOCK_NUMBER_OF_PHASE:               null,
    SOCK_RATED_CURRENT_A:               null,
    SOCK_RATED_VOLTAGE:                 null,
    SOCK_RATED_VOLTAGE_UNITS:           null,
    SOCK_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SOCKGE';

.print 'SOLEEM'
-- SOLEEM # Solenoid Electromagnetic
-- EQUIPMENT: ???
-- s4_classrep.equiclass_soleem <== ai2_classrep.???
insert into s4_classrep.equiclass_soleem by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    SOLE_COIL_VOLTAGE:                  null,
    SOLE_COIL_VOLTAGE_UNITS:            null,
    SOLE_RATED_CURRENT_A:               null,
    SOLE_RATED_POWER_W:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SOLEEM';

.print 'SPTNAC'
-- SPTNAC # Accelerometer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sptnac <== ai2_classrep.???
insert into s4_classrep.equiclass_sptnac by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SPTN_RANGE_MAX:                     null,
    SPTN_RANGE_MIN:                     null,
    SPTN_RANGE_UNITS:                   null,
    SPTN_SUPPLY_VOLTAGE:                null,
    SPTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SPTNAC';



.print 'SPTNRO'
-- SPTNRO # Rotation Monitor
-- s4_classrep.equiclass_sptnro <== ai2_classrep.equiclass_inductive_sensor
insert or replace into s4_classrep.equiclass_sptnro by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          null,
    SPTN_RANGE_MAX:                     null,
    SPTN_RANGE_MIN:                     null,
    SPTN_RANGE_UNITS:                   null,
    SPTN_SUPPLY_VOLTAGE:                null,
    SPTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_inductive_sensor t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SPTNRO';


.print 'SPTNVI'
-- SPTNVI # Vibration Monitor
-- EQUIPMENT: ???
-- s4_classrep.equiclass_sptnvi <== ai2_classrep.???
insert into s4_classrep.equiclass_sptnvi by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          null,
    SPTN_RANGE_MAX:                     null,
    SPTN_RANGE_MIN:                     null,
    SPTN_RANGE_UNITS:                   null,
    SPTN_SUPPLY_VOLTAGE:                null,
    SPTN_SUPPLY_VOLTAGE_UNITS:          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SPTNVI';

.print 'SSUDBA'
-- SSUDBA # Basin
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ssudba <== ai2_classrep.???
insert into s4_classrep.equiclass_ssudba by name
select
    equipment_id:                       t.temp_id,
    BASETYPE:                           null,
    COMMON_NAME:                        null,
    DWMP_AREA:                          null,
    FUNCTION_NODE:                      null,
    LEGAL_STATUS:                       null,
    LOCATION_DESCRIPTION:               null,
    NOTES:                              null,
    STC25_REF:                          null,
    TYPE_OF_ABANDONMENT:                null,
    YWREF:                              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SSUDBA';

.print 'SSUDBP'
-- SSUDBP # Balancing Pond
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ssudbp <== ai2_classrep.???
insert into s4_classrep.equiclass_ssudbp by name
select
    equipment_id:                       t.temp_id,
    BASETYPE:                           null,
    COMMON_NAME:                        null,
    DWMP_AREA:                          null,
    FUNCTION_NODE:                      null,
    LEGAL_STATUS:                       null,
    LOCATION_DESCRIPTION:               null,
    NOTES:                              null,
    OUTFALL_DISCHARGE_STC_REF:          null,
    STC25_REF:                          null,
    TYPE_OF_ABANDONMENT:                null,
    YWREF:                              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SSUDBP';

.print 'SSUDGC'
-- SSUDGC # SUD Geocellular
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ssudgc <== ai2_classrep.???
insert into s4_classrep.equiclass_ssudgc by name
select
    equipment_id:                       t.temp_id,
    COMMON_NAME:                        null,
    DWMP_AREA:                          null,
    FUNCTION_NODE:                      null,
    LEGAL_STATUS:                       null,
    LOCATION_DESCRIPTION:               null,
    NOTES:                              null,
    OUTFALL_DISCHARGE_STC_REF:          null,
    STC25_REF:                          null,
    TYPE_OF_ABANDONMENT:                null,
    YWREF:                              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SSUDGC';

.print 'SSUDSW'
-- SSUDSW # Swale
-- EQUIPMENT: ???
-- s4_classrep.equiclass_ssudsw <== ai2_classrep.???
insert into s4_classrep.equiclass_ssudsw by name
select
    equipment_id:                       t.temp_id,
    DWMP_AREA:                          null,
    LOCATION_DESCRIPTION:               null,
    NOTES:                              null,
    OUTFALL_DISCHARGE_STC_REF:          null,
    STC25_REF:                          null,
    TYPE_OF_ABANDONMENT:                null,
    YWREF:                              null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SSUDSW';

.print 'STAKFA'
-- STAKFA # Flare Stack
-- EQUIPMENT: ???
-- s4_classrep.equiclass_stakfa <== ai2_classrep.???
insert into s4_classrep.equiclass_stakfa by name
select
    equipment_id:                       t.temp_id,
    STAK_BORE_DIAMETER_MM:              null,
    STAK_FLOW_CUBIC_METRE_PER_HOUR:     null,
    STAK_RATED_TEMPERATURE_DEG_C:       null,
    STAK_STACK_HEIGHT_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STAKFA';

.print 'STAKFL'
-- STAKFL # Flue Stack
-- EQUIPMENT: ???
-- s4_classrep.equiclass_stakfl <== ai2_classrep.???
insert into s4_classrep.equiclass_stakfl by name
select
    equipment_id:                       t.temp_id,
    STAK_BORE_DIAMETER_MM:              null,
    STAK_STACK_HEIGHT_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STAKFL';

.print 'STAKVS'
-- STAKVS # Vent Stack
-- EQUIPMENT: ???
-- s4_classrep.equiclass_stakvs <== ai2_classrep.???
insert into s4_classrep.equiclass_stakvs by name
select
    equipment_id:                       t.temp_id,
    STAK_DIAMETER_MM:                   null,
    STAK_MATERIAL:                      null,
    STAK_STACK_HEIGHT_MM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STAKVS';


.print 'STARAT'
-- STARAT # Auto Transformer Starter
-- EQUIPMENT: AUTO TRANSFORMER STARTER
-- s4_classrep.equiclass_starat <== ai2_classrep.equiclass_auto_transformer_starter
insert or replace into s4_classrep.equiclass_starat by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_CURRENT_A:               not_applicable(),
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_auto_transformer_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARAT';


.print 'STARDO'
-- STARDO # Direct On Line Starter
-- s4_classrep.equiclass_stardo <== ai2_classrep.equiclass_direct_on_line_starter
insert or replace into s4_classrep.equiclass_stardo by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_NUMBER_OF_WAYS:                not_applicable(),
    STAR_RATED_CURRENT_A:               t1."CurrentIn",
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_direct_on_line_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARDO';


.print 'STARDT'
-- STARDT # Star-Delta Starter
-- EQUIPMENT: STAR-DELTA STARTER
-- s4_classrep.equiclass_stardt <== ai2_classrep.equiclass_star_delta_starter
insert or replace into s4_classrep.equiclass_stardt by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_CURRENT_A:               t1."CurrentIn",
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_star_delta_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARDT';


.print 'STARLQ'
-- STARLQ # Liquid Resistance Starter
-- EQUIPMENT: RESISTANCE STARTER
-- s4_classrep.equiclass_starlq <== ai2_classrep.equiclass_resistance_starter
insert or replace into s4_classrep.equiclass_starlq by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_CURRENT_A:               t1."CurrentIn",
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_resistance_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARLQ';


.print 'STARRE'
-- STARRE # Resistance Starter
-- EQUIPMENT: RESISTANCE STARTER
-- s4_classrep.equiclass_starre <== ai2_classrep.equiclass_resistance_starter
insert or replace into s4_classrep.equiclass_starre by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_CURRENT_A:               t1."CurrentIn",
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_resistance_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARRE';


.print 'STARRV'
-- STARRV # Reversing Starter
-- EQUIPMENT: REVERSING STARTER
-- s4_classrep.equiclass_starrv <== ai2_classrep.equiclass_reversing_starter
insert or replace into s4_classrep.equiclass_starrv by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_CURRENT_A:               not_applicable(),
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_RATED_VOLTAGE:                 t1."VoltageIn",
    STAR_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_reversing_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARRV';


.print 'STARSS'
-- STARSS # Soft Starter
-- EQUIPMENT: SOFT STARTER
-- s4_classrep.equiclass_starss <== ai2_classrep.equiclass_soft_starter
insert or replace into s4_classrep.equiclass_starss by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_INPUT_CURRENT_A:               t1."CurrentIn",
    STAR_INPUT_VOLTAGE:                 t1."VoltageIn",
    STAR_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_soft_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARSS';


.print 'STARVF'
-- STARVF # Variable Frequency Starter
-- EQUIPMENT: VARIABLE FREQUENCY STARTER
-- s4_classrep.equiclass_starvf <== ai2_classrep.equiclass_variable_frequency_starter
insert or replace into s4_classrep.equiclass_starvf by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    STAR_INPUT_CURRENT_A:               t1."CurrentIn",
    STAR_INPUT_VOLTAGE:                 t1."VoltageIn",
    STAR_INPUT_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    STAR_MOUNTING_TYPE:                 not_applicable(),
    STAR_NUMBER_OF_PHASE:               not_applicable(),
    STAR_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    STAR_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_variable_frequency_starter t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STARVF';


.print 'STRNBF'
-- STRNBF # Strainer with Bag Filter
-- EQUIPMENT: STRAINER
-- s4_classrep.equiclass_strnbf <== ai2_classrep.equiclass_strainer
insert or replace into s4_classrep.equiclass_strnbf by name
select
    equipment_id:                       t.temp_id,  
    STRN_DISCHARGE_SIZE_MM:             not_applicable(),
    STRN_PRESSURE_RATING_BAR:           not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_strainer t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STRNBF';


.print 'STRNER'
-- STRNER # Strainer
-- EQUIPMENT: STRAINER
-- s4_classrep.equiclass_strner <== ai2_classrep.equiclass_strainer
insert or replace into s4_classrep.equiclass_strner by name
select
    equipment_id:                       t.temp_id,  
    STRN_DISCHARGE_SIZE_MM:             not_applicable(),
    STRN_FLOW_LITRES_PER_SEC:           convert_to_litres_per_second(t1."FlowUnits", t1."Flow"),
    STRN_TYPE:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_strainer t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'STRNER';

.print 'SWPANL'
-- SWPANL # Switch Panel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_swpanl <== ai2_classrep.???
insert into s4_classrep.equiclass_swpanl by name
select
    equipment_id:                       t.temp_id,
    SWPA_NUMBER_OF_PHASE:               null,
    SWPA_RATED_VOLTAGE:                 null,
    SWPA_RATED_VOLTAGE_UNITS:           null,
    SWPA_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'SWPANL';

.print 'TANKCC'
-- TANKCC # Clean Water Compartment
-- EQUIPMENT: ???
-- s4_classrep.equiclass_tankcc <== ai2_classrep.???
insert into s4_classrep.equiclass_tankcc by name
select
    equipment_id:                       t.temp_id,
    TANK_BOTTOM_WATER_LEVEL_MAOD:       null,
    TANK_COLUMN_MATERIAL:               null,
    TANK_FLOOR_MATERIAL:                null,
    TANK_RESERVOIR_COVERING:            null,
    TANK_ROOF_MATERIAL:                 null,
    TANK_TANK_LEVEL:                    null,
    TANK_TOP_WATER_LEVEL_MAOD:          null,
    TANK_WALL_MATERIAL:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKCC';


.print 'TANKPR'
-- 002 TANKPR # Process Tank
-- EQUIPMENT: WW BALANCING TANK
-- s4_classrep.equiclass_tankpr <== ai2_classrep.equiclass_ww_balancing_tank
insert or replace into s4_classrep.equiclass_tankpr by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_balancing_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKPR';


.print 'TANKPR'
-- 002 TANKPR # Process Tank
-- EQUIPMENT: WW FLOCCULATION TANK
-- s4_classrep.equiclass_tankpr <== ai2_classrep.equiclass_ww_flocculation_tank
insert or replace into s4_classrep.equiclass_tankpr by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_flocculation_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKPR';


.print 'TANKPR'
-- 002 TANKPR # Process Tank
-- EQUIPMENT: WW HUMUS TANK
-- s4_classrep.equiclass_tankpr <== ai2_classrep.equiclass_ww_humus_tank
insert or replace into s4_classrep.equiclass_tankpr by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_humus_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKPR';


.print 'TANKPR'
-- 002 TANKPR # Process Tank
-- EQUIPMENT: WW PRIMARY SEDIMENTATION TANK
-- s4_classrep.equiclass_tankpr <== ai2_classrep.equiclass_ww_primary_sedimentation_tank
insert or replace into s4_classrep.equiclass_tankpr by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_primary_sedimentation_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKPR';


.print 'TANKPR'
-- 002 TANKPR # Process Tank
-- EQUIPMENT: WW STORM SEDIMENTATION TANK
-- s4_classrep.equiclass_tankpr <== ai2_classrep.equiclass_ww_storm_sedimentation_tank
insert or replace into s4_classrep.equiclass_tankpr by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_storm_sedimentation_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKPR';


.print 'TANKST'
-- 002 TANKST # Storage Tank
-- EQUIPMENT: CW CHEMICAL STORAGE TANK
-- s4_classrep.equiclass_tankst <== ai2_classrep.equiclass_cw_chemical_storage_tank
insert or replace into s4_classrep.equiclass_tankst by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_cw_chemical_storage_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKST';


.print 'TANKST'
-- 002 TANKST # Storage Tank
-- EQUIPMENT: WW CHEMICAL STORAGE TANK
-- s4_classrep.equiclass_tankst <== ai2_classrep.equiclass_ww_chemical_storage_tank
insert or replace into s4_classrep.equiclass_tankst by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_chemical_storage_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKST';


.print 'TANKST'
-- 002 TANKST # Storage Tank
-- EQUIPMENT: WW SERVICE WATER STORAGE TANK
-- s4_classrep.equiclass_tankst <== ai2_classrep.equiclass_ww_service_water_storage_tank
insert or replace into s4_classrep.equiclass_tankst by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_service_water_storage_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKST';


.print 'TANKST'
-- 002 TANKST # Storage Tank
-- EQUIPMENT: WW SLUDGE STORAGE TANK
-- s4_classrep.equiclass_tankst <== ai2_classrep.equiclass_ww_sludge_storage_tank
insert or replace into s4_classrep.equiclass_tankst by name
select
    equipment_id:                       t.temp_id,  
    TANK_TANK_CONSTRUCTION:             get_en164_tank_construction(t1."TankConstruction"),
    TANK_TANK_COVERING:                 not_applicable(),
    TANK_TANK_LEVEL:                    get_en12_tank_level(t1."TankLevel"),
    TANK_TANK_USE:                      not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_sludge_storage_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TANKST';


.print 'TBINWA'
-- TBINWA # Water Turbine
-- EQUIPMENT: ???
-- s4_classrep.equiclass_tbinwa <== ai2_classrep.???
insert into s4_classrep.equiclass_tbinwa by name
select
    equipment_id:                       t.temp_id,
    TBIN_FLOW_LITRES_PER_SEC:           null,
    TBIN_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TBINWA';

.print 'TBINWI'
-- TBINWI # Wind Turbine
-- EQUIPMENT: ???
-- s4_classrep.equiclass_tbinwi <== ai2_classrep.???
insert into s4_classrep.equiclass_tbinwi by name
select
    equipment_id:                       t.temp_id,
    TBIN_RATED_POWER_KW:                null,
    TBIN_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TBINWI';

.print 'THIKBT'
-- THIKBT # Belt Thickener
-- EQUIPMENT: ???
-- s4_classrep.equiclass_thikbt <== ai2_classrep.???
insert into s4_classrep.equiclass_thikbt by name
select
    equipment_id:                       t.temp_id,
    THIK_BELT_WIDTH_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'THIKBT';

.print 'THIKDR'
-- THIKDR # Drum Thickener
-- EQUIPMENT: ???
-- s4_classrep.equiclass_thikdr <== ai2_classrep.???
insert into s4_classrep.equiclass_thikdr by name
select
    equipment_id:                       t.temp_id,
    THIK_DSCHG_CUBIC_MTR_PER_HOUR:      null,
    THIK_RATED_SPEED_RPM:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'THIKDR';

.print 'THIKPF'
-- THIKPF # Picket Fence Thickener
-- EQUIPMENT: ???
-- s4_classrep.equiclass_thikpf <== ai2_classrep.???
insert into s4_classrep.equiclass_thikpf by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'THIKPF';

.print 'TNNLIN'
-- TNNLIN # Tunnel Inlet
-- EQUIPMENT: ???
-- s4_classrep.equiclass_tnnlin <== ai2_classrep.???
insert into s4_classrep.equiclass_tnnlin by name
select
    equipment_id:                       t.temp_id,
    TMA_NOTICE_REQUIRED:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TNNLIN';

.print 'TNNLOL'
-- TNNLOL # Tunnel Outlet
-- EQUIPMENT: ???
-- s4_classrep.equiclass_tnnlol <== ai2_classrep.???
insert into s4_classrep.equiclass_tnnlol by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TNNLOL';


.print 'TRFMAC'
-- 002 TRFMAC # Air Cooled Transformer
-- EQUIPMENT: LV AIR COOLED TRANSFORMER
-- s4_classrep.equiclass_trfmac <== ai2_classrep.equiclass_lv_air_cooled_transformer
insert or replace into s4_classrep.equiclass_trfmac by name
select
    equipment_id:                       t.temp_id, 
    INSULATION_CLASS_DEG_C:             get_en83_insulation_class(t1."InsulationClass"),
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    TRFM_BUCHHOLZ:                      not_applicable(),
    TRFM_IMPEDANCE:                     not_applicable(),
    TRFM_NUMBER_OF_PHASE:               not_applicable(),
    TRFM_NUMBER_OF_WAYS:                not_applicable(),
    TRFM_OIL_QUANTITY_LTRS_L:           not_applicable(),
    TRFM_PRIMARY_CURRENT_A:             t1."CurrentIn",
    TRFM_PRIMARY_VOLTAGE:               t1."VoltageIn",
    TRFM_PRIMARY_VOLTAGE_UNITS:         get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    TRFM_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    TRFM_SECONDARY_CURRENT_A:           not_applicable(),
    TRFM_SECONDARY_VOLTAGE:             t1."VoltageOut",
    TRFM_SECONDARY_VOLTAGE_UNITS:       get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    TRFM_SLD_REF_NO:                    not_applicable(),
    TRFM_TAP_SETTING:                   not_applicable(),
    TRFM_WINDING_CONNECTION_TYPE:       not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_lv_air_cooled_transformer t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRFMAC';


.print 'TRFMLV'
-- TRFMLV # LV Air Cooled Transformer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trfmlv <== ai2_classrep.???
insert into s4_classrep.equiclass_trfmlv by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    TRFM_NUMBER_OF_WAYS:                null,
    TRFM_PRIMARY_CURRENT_A:             null,
    TRFM_PRIMARY_VOLTAGE:               null,
    TRFM_PRIMARY_VOLTAGE_UNITS:         null,
    TRFM_RATED_POWER_W:                 null,
    TRFM_SECONDARY_CURRENT_A:           null,
    TRFM_SECONDARY_VOLTAGE:             null,
    TRFM_SECONDARY_VOLTAGE_UNITS:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRFMLV';

.print 'TRFMOC'
-- TRFMOC # Oil Cooled Transformer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trfmoc <== ai2_classrep.???
insert into s4_classrep.equiclass_trfmoc by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    TRFM_BUCHHOLZ:                      null,
    TRFM_IMPEDANCE:                     null,
    TRFM_NUMBER_OF_PHASE:               null,
    TRFM_OIL_QUANTITY_LTRS_L:           null,
    TRFM_PCB_PPM:                       null,
    TRFM_PRIMARY_CURRENT_A:             null,
    TRFM_PRIMARY_VOLTAGE:               null,
    TRFM_PRIMARY_VOLTAGE_UNITS:         null,
    TRFM_RATED_POWER_KW:                null,
    TRFM_SECONDARY_CURRENT_A:           null,
    TRFM_SECONDARY_VOLTAGE:             null,
    TRFM_SECONDARY_VOLTAGE_UNITS:       null,
    TRFM_TAP_SETTING:                   null,
    TRFM_TERMINAL_TYPE:                 null,
    TRFM_WINDING_CONNECTION_TYPE:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRFMOC';

.print 'TRFMRT'
-- TRFMRT # Rectifier Transformer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trfmrt <== ai2_classrep.???
insert into s4_classrep.equiclass_trfmrt by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    TRFM_NUMBER_OF_PHASE:               null,
    TRFM_PRIMARY_VOLTAGE:               null,
    TRFM_PRIMARY_VOLTAGE_UNITS:         null,
    TRFM_RATED_CURRENT_A:               null,
    TRFM_RATED_POWER_KW:                null,
    TRFM_SECONDARY_VOLTAGE:             null,
    TRFM_SECONDARY_VOLTAGE_UNITS:       null,
    TRFM_SLD_REF_NO:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRFMRT';

.print 'TRIPBU'
-- TRIPBU # Tripping Battery Unit
-- EQUIPMENT: TRIPPING SET
-- s4_classrep.equiclass_tripbu <== ai2_classrep.equiclass_tripping_set
insert into s4_classrep.equiclass_tripbu by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    TRIP_NUMBER_OF_PHASE:               not_applicable(),
    TRIP_RATED_CURRENT_A:               t1."CurrentIn",
    TRIP_RATED_VOLTAGE:                 t1."VoltageIn",
    TRIP_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageOutACOrDC"),
    TRIP_TYPE:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_tripping_set t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRIPBU';


.print 'TRUTBG'
-- 002 TRUTBG # Bevel Gearbox
-- EQUIPMENT: GEARBOX
-- s4_classrep.equiclass_trutbg <== ai2_classrep.equiclass_gearbox
insert or replace into s4_classrep.equiclass_trutbg by name
select
    equipment_id:                       t.temp_id,  
    TRUT_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    TRUT_RATED_TORQUE_NM:               t1."GearboxTorque",
    TRUT_SPEED_IN_RPM:                  t1."Speed(RPM)",
    TRUT_SPEED_OUT_RPM:                 not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_gearbox t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTBG';


.print 'TRUTCY'
-- TRUTCY # Cycloidal Gearbox
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trutcy <== ai2_classrep.???
insert into s4_classrep.equiclass_trutcy by name
select
    equipment_id:                       t.temp_id,
    SPECIFIC_MODEL:                     null,
    TRUT_RATED_POWER_KW:                null,
    TRUT_RATED_TORQUE_NM:               null,
    TRUT_SPEED_IN_RPM:                  null,
    TRUT_SPEED_OUT_RPM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTCY';



.print 'TRUTHB'
-- TRUTHB # Helical Bevel Gearbox
-- EQUIPMENT: ???
-- s4_classrep.equiclass_truthb <== ai2_classrep.???
insert into s4_classrep.equiclass_truthb by name
select
    equipment_id:                       t.temp_id,
    TRUT_RATED_POWER_KW:                null,
    TRUT_RATED_TORQUE_NM:               null,
    TRUT_SPEED_IN_RPM:                  null,
    TRUT_SPEED_OUT_RPM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTHB';



.print 'TRUTHG'
-- 002 TRUTHG # Helical Gearbox
-- EQUIPMENT: GEARBOX
-- s4_classrep.equiclass_truthg <== ai2_classrep.equiclass_gearbox
insert or replace into s4_classrep.equiclass_truthg by name
select
    equipment_id:                       t.temp_id,  
    TRUT_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    TRUT_RATED_TORQUE_NM:               t1."GearboxTorque",
    TRUT_SPEED_IN_RPM:                  t1."Speed(RPM)",
    TRUT_SPEED_OUT_RPM:                 not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_gearbox t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTHG';



.print 'TRUTPG'
-- 002 TRUTPG # Planetary Gearbox
-- EQUIPMENT: GEARBOX
-- s4_classrep.equiclass_trutpg <== ai2_classrep.equiclass_gearbox
insert or replace into s4_classrep.equiclass_trutpg by name
select
    equipment_id:                       t.temp_id,  
    TRUT_RATED_POWER_KW:                convert_to_kilowatts(t1."RatingUnits", t1."Rating"),
    TRUT_RATED_TORQUE_NM:               t1."GearboxTorque",
    TRUT_SPEED_IN_RPM:                  t1."Speed(RPM)",
    TRUT_SPEED_OUT_RPM:                 not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_gearbox t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTPG';

.print 'TRUTSG'
-- TRUTSG # Spur Gearbox
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trutsg <== ai2_classrep.???
insert into s4_classrep.equiclass_trutsg by name
select
    equipment_id:                       t.temp_id,
    TRUT_RATED_POWER_KW:                null,
    TRUT_RATED_TORQUE_NM:               null,
    TRUT_SPEED_IN_RPM:                  null,
    TRUT_SPEED_OUT_RPM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTSG';


.print 'TRUTVA'
-- TRUTVA # Variator Gearbox
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trutva <== ai2_classrep.???
insert into s4_classrep.equiclass_trutva by name
select
    equipment_id:                       t.temp_id,
    TRUT_INPUT_SPEED_RPM:               null,
    TRUT_RATED_POWER_KW:                null,
    TRUT_RATED_TORQUE_NM:               null,
    TRUT_SPEED_OUT_MAX_RPM:             null,
    TRUT_SPEED_OUT_MIN_RPM:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTVA';



.print 'TRUTWG'
-- TRUTWG # Worm Gearbox
-- EQUIPMENT: ???
-- s4_classrep.equiclass_trutwg <== ai2_classrep.???
insert into s4_classrep.equiclass_trutwg by name
select
    equipment_id:                       t.temp_id,
    TRUT_RATED_POWER_KW:                null,
    TRUT_RATED_TORQUE_NM:               null,
    TRUT_SPEED_IN_RPM:                  null,
    TRUT_SPEED_OUT_RPM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TRUTWG';




.print 'TSTNTT'
-- 002 TSTNTT # Temperature Monitoring Device
-- EQUIPMENT: TEMPERATURE INSTRUMENT
-- s4_classrep.equiclass_tstntt <== ai2_classrep.equiclass_temperature_instrument
insert or replace into s4_classrep.equiclass_tstntt by name
select
    equipment_id:                       t.temp_id,  
    TSTN_OUTPUT_TYPE:                   not_applicable(),
    TSTN_RANGE_MAX:                     t1."Rangemax",
    TSTN_RANGE_MIN:                     t1."Rangemin",
    TSTN_RANGE_UNITS:                   get_en132_rangeunit(t1."Rangeunit"),
    TSTN_SIGNAL_TYPE:                   signal_from_mmu(t1."Signalmin", t1."Signalmax", t1."Signalunit"),
    TSTN_THERMOWELL_SIZE_MM:            not_applicable(),
    TSTN_TYPE:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_temperature_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'TSTNTT';


.print 'UVUNIT'
-- 002 UVUNIT # Ultraviolet Unit
-- EQUIPMENT: ULTRA VIOLET UNIT
-- s4_classrep.equiclass_uvunit <== ai2_classrep.equiclass_ultra_violet_unit
insert or replace into s4_classrep.equiclass_uvunit by name
select
    equipment_id:                       t.temp_id,  
    IP_RATING:                          get_ip_rating(t1."IPRating"),
    UVUN_FLOW_CUBIC_METRE_PER_HOUR:     convert_to_cubic_metres_per_hour(t1."FlowUnits", t1."Flow"),
    UVUN_NUMBER_OF_LAMPS:               not_applicable(),
    UVUN_NUMBER_OF_PHASE:               not_applicable(),
    UVUN_RATED_CURRENT_A:               t1."CurrentIn",
    UVUN_RATED_POWER_KW:                convert_to_kilowatts(t1."PowerUnits", t1."Power"),
    UVUN_RATED_VOLTAGE:                 t1."VoltageIn",
    UVUN_RATED_VOLTAGE_UNITS:           get_en3_voltage_ac_or_dc(t1."VoltageInACOrDC"),
    UVUN_SLD_REF_NO:                    not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_ultra_violet_unit t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'UVUNIT';

.print 'VALVAS'
-- VALVAS # Angle Seat Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvas <== ai2_classrep.???
insert into s4_classrep.equiclass_valvas by name
select
    equipment_id:                       t.temp_id,
    SPECIFIC_MODEL:                     null,
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_PRESSURE_BAR:            null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVAS';


.print 'VALVAV'
-- VALVAV # Air Release Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvav <== ai2_classrep.???
insert into s4_classrep.equiclass_valvav by name
select
    equipment_id:                       t.temp_id,
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVAV';



.print 'VALVBA'
-- 002 VALVBA # Ball Valve
-- s4_classrep.equiclass_valvba <== ai2_classrep.equiclass_isolating_valves
insert or replace into s4_classrep.equiclass_valvba by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 null,
    VALV_MEDIA_TYPE:                    null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVBA';



.print 'VALVBE'
-- VALVBE # Bellmouth Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvbe <== ai2_classrep.???
insert into s4_classrep.equiclass_valvbe by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVBE';


.print 'VALVBP'
-- 002 VALVBP # Butterfly Valve
-- s4_classrep.equiclass_valvbp <== ai2_classrep.equiclass_isolating_valves
insert or replace into s4_classrep.equiclass_valvbp by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 null,
    VALV_MEDIA_TYPE:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVBP';


.print 'VALVDC'
-- VALVDC # Disc Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvdc <== ai2_classrep.???
insert into s4_classrep.equiclass_valvdc by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVDC';


.print 'VALVDE'
-- VALVDE # Decant Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvde <== ai2_classrep.???
insert into s4_classrep.equiclass_valvde by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVDE';


.print 'VALVDI'
-- VALVDI # Diaphragm Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvdi <== ai2_classrep.???
insert into s4_classrep.equiclass_valvdi by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVDI';



.print 'VALVDO'
-- VALVDO # Dome Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvdo <== ai2_classrep.???
insert into s4_classrep.equiclass_valvdo by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVDO';



.print 'VALVDR'
-- VALVDR # Directional Control Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvdr <== ai2_classrep.???
insert into s4_classrep.equiclass_valvdr by name
select
    equipment_id:                       t.temp_id,
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVDR';




.print 'VALVFL'
-- 002 VALVFL # Flap Valve
-- s4_classrep.equiclass_valvfl <== ai2_classrep.equiclass_flap_valve
insert or replace into s4_classrep.equiclass_valvfl by name
select
    equipment_id:                       t.temp_id, 
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_flap_valve t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VAVLFL';


.print 'VALVFT'
-- VALVFT # 
-- s4_classrep.equiclass_valvft <== ai2_classrep.equiclass_isolating_valves
insert or replace into s4_classrep.equiclass_valvft by name
select
    equipment_id:                       t.temp_id, 
    SPECIFIC_MODEL:                     null,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVFT';


.print 'VALVFT'
-- VALVFT # Float Operated Valve
-- s4_classrep.equiclass_valvga <== ai2_classrep.equiclass_isolating_valves
insert or replace into s4_classrep.equiclass_valvga by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVGA';


.print 'VALVFU'
-- VALVFU # Flush Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvfu <== ai2_classrep.???
insert into s4_classrep.equiclass_valvfu by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVFU';


.print 'VALVGA'
-- VALVGA # Gate Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvga <== ai2_classrep.???
insert into s4_classrep.equiclass_valvga by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVGA';


.print 'VALVGL'
-- VALVGL # Globe Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvgl <== ai2_classrep.???
insert into s4_classrep.equiclass_valvgl by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVGL';



.print 'VALVLO'
-- VALVLO # Loading Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvlo <== ai2_classrep.???
insert into s4_classrep.equiclass_valvlo by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVLO';


.print 'VALVMW'
-- VALVMW # Multi Way Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvmw <== ai2_classrep.???
insert into s4_classrep.equiclass_valvmw by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_TEMPERATURE_DEG_C:       null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVMW';



.print 'VALVNE'
-- VALVNE # Needle Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvne <== ai2_classrep.???
insert into s4_classrep.equiclass_valvne by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVNE';




.print 'VALVNR'
-- VALVNR # Non Return Valve
-- s4_classrep.equiclass_valvnr <== ai2_classrep.equiclass_non_return_valve
insert or replace into s4_classrep.equiclass_valvnr by name
select
    equipment_id:                       t.temp_id, 
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_TEMPERATURE_DEG_C:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_non_return_valve t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVNR';

.print 'VALVPB'
-- VALVPB # Pressure Intensifier Booster
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvpb <== ai2_classrep.???
insert into s4_classrep.equiclass_valvpb by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_MAX_PRESSURE_RATIO:            null,
    VALV_SET_PRESSURE_BAR:              null,
    VALV_SUPPLY_PRESSURE_BAR:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPB';


.print 'VALVPE'
-- VALVPE # Penstock Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvpe <== ai2_classrep.???
insert into s4_classrep.equiclass_valvpe by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPE';


.print 'VALVPG'
-- VALVPG # Plug Valve
-- s4_classrep.equiclass_valvpg <== ai2_classrep.equiclass_isolating_valves
insert or replace into s4_classrep.equiclass_valvpg by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 convert_to_millimetres(t1."SizeUnits", t1."Size"),
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPG';

.print 'VALVPI'
-- VALVPI # Pinch Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvpi <== ai2_classrep.???
insert into s4_classrep.equiclass_valvpi by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPI';



.print 'VALVPR'
-- VALVPR # Pressure Reducing Valve
-- s4_classrep.equiclass_valvpr <== ai2_classrep.equiclass_pressure_reducing_valve
insert or replace into s4_classrep.equiclass_valvpr by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 t1."Valvesize(mm)",
    VALV_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_pressure_reducing_valve t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPR';


.print 'VALVPR'
-- 002 VALVPR # Pressure Reducing Valve
-- s4_classrep.equiclass_valvpr <== ai2_classrep.equiclass_pressure_reducing_valve_water
insert or replace into s4_classrep.equiclass_valvpr by name
select
    equipment_id:                       t.temp_id,  
    VALV_INLET_SIZE_MM:                 null,
    VALV_RATED_PRESSURE_BAR:            null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_pressure_reducing_valve_water t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPR';

.print 'VALVPV'
-- VALVPV # Pressure and Vacuum Relief Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvpv <== ai2_classrep.???
insert into s4_classrep.equiclass_valvpv by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_OUTLET_SIZE_MM:                null,
    VALV_SET_RANGE_MAX:                 null,
    VALV_SET_RANGE_MIN:                 null,
    VALV_SET_RANGE_UNITS:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVPV';



.print 'VALVRA'
-- VALVRA # Ram Valve
-- EQUIPMENT: ISOLATING VALVES
-- s4_classrep.equiclass_valvra <== ai2_classrep.equiclass_isolating_valves
insert into s4_classrep.equiclass_valvra by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_OUTLET_SIZE_MM:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_isolating_valves t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVRA';



.print 'VALVRE'
-- 002 VALVRE # Pressure Regulating Valve
-- s4_classrep.equiclass_valvre <== ai2_classrep.equiclass_pressure_regulating_valve 
insert or replace into s4_classrep.equiclass_valvre by name
select
    equipment_id:                       t.temp_id,  
    VALV_BORE_DIAMETER_MM:              null,
    VALV_FLOW_LITRES_PER_SEC:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_pressure_regulating_valve t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVRE';


.print 'VALVSC'
-- VALVSC # Pressure Sustaining Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvsc <== ai2_classrep.???
insert into s4_classrep.equiclass_valvsc by name
select
    equipment_id:                       t.temp_id,
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVSC';



.print 'VALVSF'
-- 002 VALVSF # Safety Pressure Relief Valve
-- s4_classrep.equiclass_valvsf <== ai2_classrep.equiclass_relief_safety_valve
insert or replace into s4_classrep.equiclass_valvsf by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 convert_to_millimetres(t1."SizeUnits", t1."Size"),
    VALV_RATED_PRESSURE_BAR:            null, -- TODO
from equi_translate.worklist t
left join ai2_classrep.equiclass_relief_safety_valve t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVSF';


.print 'VALVSL'
-- VALVSL # Solenoid Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvsl <== ai2_classrep.???
insert into s4_classrep.equiclass_valvsl by name
select
    equipment_id:                       t.temp_id,
    INSULATION_CLASS_DEG_C:             null,
    IP_RATING:                          null,
    VALV_COIL_VOLTAGE:                  null,
    VALV_COIL_VOLTAGE_UNITS:            null,
    VALV_FLOW_LITRES_PER_SEC:           null,
    VALV_INLET_SIZE_MM:                 null,
    VALV_MEDIA_TYPE:                    null,
    VALV_RATED_CURRENT_A:               null,
    VALV_RATED_POWER_W:                 null,
    VALV_RATED_TEMPERATURE_DEG_C:       null,
    VALV_VALVE_CONFIGURATION:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVSL';

.print 'VALVVI'
-- VALVVI # Vacuum Interface Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvvi <== ai2_classrep.???
insert into s4_classrep.equiclass_valvvi by name
select
    equipment_id:                       t.temp_id,
    VALV_INLET_SIZE_MM:                 null,
    VALV_STC25_REF:                     null,
    VALV_TELEMETERED:                   null,
    VALV_TIMING_S:                      null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVVI';

.print 'VALVVR'
-- VALVVR # Vacuum Regulator Valve
-- EQUIPMENT: ???
-- s4_classrep.equiclass_valvvr <== ai2_classrep.???
insert into s4_classrep.equiclass_valvvr by name
select
    equipment_id:                       t.temp_id,
    VALV_FLOW_LITRES_PER_HOUR:          null,
    VALV_PORT_SIZE_CONNECTION_MM:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VALVVR';

.print 'VEGRAG'
-- VEGRAG # Air Grate
-- EQUIPMENT: ???
-- s4_classrep.equiclass_vegrag <== ai2_classrep.???
insert into s4_classrep.equiclass_vegrag by name
select
    equipment_id:                       t.temp_id,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEGRAG';

.print 'VEPRAC'
-- VEPRAC # Autoclave
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprac <== ai2_classrep.???
insert into s4_classrep.equiclass_veprac by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PRESSURE_MAX_BAR:              null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRAC';



.print 'VEPRAO'
-- 002 VEPRAO # Air and Oil Receiver Vessel
-- s4_classrep.equiclass_veprao <== ai2_classrep.equiclass_oil_air_receiver
insert or replace into s4_classrep.equiclass_veprao by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
    VEPR_BAR_LITRES:                    t1."bar Litres",
    VEPR_MANUFACTURED_YEAR:             try_cast(t1."ManufacturedYear" as integer),
    VEPR_PV_CAPACITY_LTRS_L:            t1."P.V.CapacityLtrs",
    VEPR_PV_VERIFICATION_DATE:          t1."PV Verification Status Date",
    VEPR_PV_VERIFICATION_STATUS:        t1."PV Verification Status",
    VEPR_SAFE_WORKING_PRESSURE_BAR:     t1."S.W.P.", -- TODO unit check...
    VEPR_SWP_DATE:                      t1."TestDate",
    VEPR_SWP_LOCATION:                  t1."S W Procedure Type-Loc",
    VEPR_SWP_NAME:                      t1."Safe Working Procedure Name",
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             t1."TestPressurebars",
    VEPR_WRITTEN_SCHEME_NUMBER:         t1."SchemeNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_oil_air_receiver t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRAO';


.print 'VEPRAR'
-- 002 VEPRAR # Air Receiver Vessel
-- s4_classrep.equiclass_veprar <== ai2_classrep.equiclass_air_receiver
insert or replace into s4_classrep.equiclass_veprar by name
select
    equipment_id:                       t.temp_id,  
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
    VEPR_BAR_LITRES:                    t1."Bar Litres",
    VEPR_MANUFACTURED_YEAR:             t1."ManufacturedYear",
    VEPR_MATERIAL:                      null,
    VEPR_PV_CAPACITY_LTRS_L:            t1."P.V.CapacityLtrs",
    VEPR_PV_VERIFICATION_DATE:          t1."PV Verification Status Date",
    VEPR_PV_VERIFICATION_STATUS:        t1."PV Verification Status",
    VEPR_SAFE_WORKING_PRESSURE_BAR:     if(t1."S.W.P.Units" = 'BAR', t1."S.W.P.", null),
    VEPR_SWP_DATE:                      t1."Date of Safe Working Procedure",
    VEPR_SWP_LOCATION:                  get_en815_s_w_procedure_loc(t1."S W Procedure Type-Loc"),
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      get_en815_s_w_procedure_type(t1."S W Procedure Type-Loc"),
    VEPR_TEST_PRESSURE_BAR:             t1."TestPressurebars",
    VEPR_WRITTEN_SCHEME_NUMBER:         t1."SchemeNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_air_receiver t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRAR';


.print 'VEPRAW'
-- 002 VEPRAW # Air and Water Receiver Vessel
-- s4_classrep.equiclass_vepraw <== ai2_classrep.equiclass_water_air_receiver
insert or replace into s4_classrep.equiclass_veprar by name
select
    equipment_id:                       t.temp_id,  
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_MATERIAL:                      null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_water_air_receiver t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRAW';


.print 'VEPRFI'
-- VEPRFI # Pressurised Filter
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprfi <== ai2_classrep.???
insert into s4_classrep.equiclass_veprfi by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_CAPACITY_LTRS_L:               null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_MATERIAL:                      null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRFI';

.print 'VEPRGH'
-- VEPRGH # Gas Holder
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprgh <== ai2_classrep.???
insert into s4_classrep.equiclass_veprgh by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_RATED_TEMPERATURE_DEG_C:       null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_TEST_PRESSURE_BAR:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRGH';

.print 'VEPRNW'
-- VEPRNW # Nitrogen and Water Receiver Vessel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprnw <== ai2_classrep.???
insert into s4_classrep.equiclass_veprnw by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_MATERIAL:                      null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRNW';

.print 'VEPROZ'
-- VEPROZ # Ozone Generator
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veproz <== ai2_classrep.???
insert into s4_classrep.equiclass_veproz by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_OZONE_OUTPUT_KG_PER_HRA:       null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPROZ';

.print 'VEPRPA'
-- VEPRPA # Pasteurisation Vessel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprpa <== ai2_classrep.???
insert into s4_classrep.equiclass_veprpa by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRPA';

.print 'VEPRPD'
-- 002 VEPRPD # Pulsation Damper
-- s4_classrep.equiclass_veprpd <== ai2_classrep.equiclass_pulsation_damper
insert or replace into s4_classrep.equiclass_veprpd by name
select
    equipment_id:                       t.temp_id,  
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         t1."YWRef",
    TEST_CERT_NO:                       t1."TestCertNo",
    VEPR_BAR_LITRES:                    t1."Bar Litres",
    VEPR_MANUFACTURED_YEAR:             t1."ManufacturedYear",
    VEPR_MATERIAL:                      null,
    VEPR_PV_CAPACITY_LTRS_L:            t1."P.V.CapacityLtrs",
    VEPR_PV_VERIFICATION_DATE:          t1."PV Verification Status Date",
    VEPR_PV_VERIFICATION_STATUS:        t1."PV Verification Status",
    VEPR_RATED_TEMPERATURE_DEG_C:       null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     if(t1."S.W.P.Units" = 'BAR', t1."S.W.P.", null),
    VEPR_SWP_DATE:                      t1."Date of Safe Working Procedure",
    VEPR_SWP_LOCATION:                  get_en815_s_w_procedure_loc(t1."S W Procedure Type-Loc"),
    VEPR_SWP_NAME:                      t1."Safe Working Procedure Name",
    VEPR_SWP_TYPE:                      get_en815_s_w_procedure_type(t1."S W Procedure Type-Loc"),
    VEPR_TEST_PRESSURE_BAR:             t1."TestPressurebars",
    VEPR_WRITTEN_SCHEME_NUMBER:         t1."SchemeNo",
from equi_translate.worklist t
left join ai2_classrep.equiclass_pulsation_damper t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRPD';


.print 'VEPRPR'
-- VEPRPR # Pressure Vessel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprpr <== ai2_classrep.???
insert into s4_classrep.equiclass_veprpr by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_CAPACITY_LTRS_L:               null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_MATERIAL:                      null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRPR';

.print 'VEPRSB'
-- VEPRSB # Steam Boiler
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprsb <== ai2_classrep.???
insert into s4_classrep.equiclass_veprsb by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_RATED_TEMPERATURE_DEG_C:       null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRSB';

.print 'VEPRSS'
-- VEPRSS # Steam System
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprss <== ai2_classrep.???
insert into s4_classrep.equiclass_veprss by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRSS';

.print 'VEPRVA'
-- VEPRVA # Vacuum Vessel
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veprva <== ai2_classrep.???
insert into s4_classrep.equiclass_veprva by name
select
    equipment_id:                       t.temp_id,
    PV_INSPECTION_FREQUENCY_MONTHS:     null,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    VEPR_BAR_LITRES:                    null,
    VEPR_MANUFACTURED_YEAR:             null,
    VEPR_PV_CAPACITY_LTRS_L:            null,
    VEPR_PV_VERIFICATION_DATE:          null,
    VEPR_PV_VERIFICATION_STATUS:        null,
    VEPR_SAFE_WORKING_PRESSURE_BAR:     null,
    VEPR_SWP_DATE:                      null,
    VEPR_SWP_LOCATION:                  null,
    VEPR_SWP_NAME:                      null,
    VEPR_SWP_TYPE:                      null,
    VEPR_TEST_PRESSURE_BAR:             null,
    VEPR_WRITTEN_SCHEME_NUMBER:         null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VEPRVA';

.print 'VESLBB'
-- VESLBB # Biogas Bag
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veslbb <== ai2_classrep.???
insert into s4_classrep.equiclass_veslbb by name
select
    equipment_id:                       t.temp_id,
    VESL_TANK_LEVEL:                    null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VESLBB';

.print 'VESLBH'
-- VESLBH # Biogas Holder
-- EQUIPMENT: ???
-- s4_classrep.equiclass_veslbh <== ai2_classrep.???
insert into s4_classrep.equiclass_veslbh by name
select
    equipment_id:                       t.temp_id,
    VESL_BAR_LITRES:                    null,
    VESL_MANUFACTURED_YEAR:             null,
    VESL_PV_CAPACITY_LTRS_L:            null,
    VESL_PV_VERIFICATION_DATE:          null,
    VESL_PV_VERIFICATION_STATUS:        null,
    VESL_TEST_DATE:                     null,
    VESL_TEST_PRESSURE_BAR:             null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VESLBH';

.print 'VIBRUN'
-- VIBRUN # Vibration Unit
-- EQUIPMENT: ???
-- s4_classrep.equiclass_vibrun <== ai2_classrep.???
insert into s4_classrep.equiclass_vibrun by name
select
    equipment_id:                       t.temp_id,
    VIBR_RATED_POWER_KW:                null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'VIBRUN';

.print 'WACAPC'
-- WACAPC # Pressure Wash Carriage
-- EQUIPMENT: ???
-- s4_classrep.equiclass_wacapc <== ai2_classrep.???
insert into s4_classrep.equiclass_wacapc by name
select
    equipment_id:                       t.temp_id,
    WACA_RATED_VOLTAGE:                 null,
    WACA_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WACAPC';

.print 'WASFTN'
-- WASFTN # Water Softener
-- EQUIPMENT: ???
-- s4_classrep.equiclass_wasftn <== ai2_classrep.???
insert into s4_classrep.equiclass_wasftn by name
select
    equipment_id:                       t.temp_id,
    WASF_FLOW_LITRES_PER_SEC:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WASFTN';

.print 'WASHPR'
-- WASHPR # Pressure Washer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_washpr <== ai2_classrep.???
insert into s4_classrep.equiclass_washpr by name
select
    equipment_id:                       t.temp_id,
    WASH_FLOW_LITRES_PER_SEC:           null,
    WASH_RATED_CURRENT_A:               null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WASHPR';

.print 'WASHWH'
-- WASHWH # Wheel Washer
-- EQUIPMENT: ???
-- s4_classrep.equiclass_washwh <== ai2_classrep.???
insert into s4_classrep.equiclass_washwh by name
select
    equipment_id:                       t.temp_id,
    WASH_RATED_VOLTAGE:                 null,
    WASH_RATED_VOLTAGE_UNITS:           null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WASHWH';

.print 'WBRDGE'
-- WBRDGE # Weighbridge
-- EQUIPMENT: ???
-- s4_classrep.equiclass_wbrdge <== ai2_classrep.???
insert into s4_classrep.equiclass_wbrdge by name
select
    equipment_id:                       t.temp_id,
    STATUTORY_REFERENCE_NUMBER:         null,
    TEST_CERT_NO:                       null,
    WBRD_SAFE_WORKING_LOAD:             null,
    WBRD_SAFE_WORKING_LOAD_UNITS:       null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WBRDGE';

.print 'WEIROF'
-- WEIROF # Weir Overflow
-- EQUIPMENT: ???
-- s4_classrep.equiclass_weirof <== ai2_classrep.???
insert into s4_classrep.equiclass_weirof by name
select
    equipment_id:                       t.temp_id,
    WEIR_CONSTRUCTION_MATERIAL:         null,
    WEIR_HEIGHT_M:                      null,
    WEIR_LENGTH_M:                      null,
    WEIR_OVERFLOW_LENGTH_M:             null,
    WEIR_OVERFLOW_OD_LEVEL_M:           null,
    WEIR_OVERFLOW_WIDTH_M:              null,
    WEIR_THICKNESS_M:                   null,
    WEIR_TOP_OD_LEVEL_M:                null,
    WEIR_TUNNEL_HEIGHT_M:               null,
    WEIR_TUNNEL_INTERNAL_DIA_M:         null,
    WEIR_TUNNEL_LENGTH_M:               null,
    WEIR_TUNNEL_WIDTH_M:                null,
    WEIR_TYPE:                          null,
from equi_translate.worklist t
left join ai2_classrep.equiclass_todo t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WEIROF';


.print 'WELLDR'
-- WELLDR # Dry Well
-- EQUIPMENT: DRY WELL
-- s4_classrep.equiclass_welldr <== ai2_classrep.equiclass_dry_well
insert into s4_classrep.equiclass_welldr by name
select
    equipment_id:                       t.temp_id,
    WELL_TANK_CONSTRUCTION:             t1."TankConstruction",
from equi_translate.worklist t
left join ai2_classrep.equiclass_dry_well t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WELLDR';



.print 'WELLWT'
-- WELLWT # Wet Well
-- s4_classrep.equiclass_wellwt <== ai2_classrep.equiclass_ww_chemical_storage_tank
insert or replace into s4_classrep.equiclass_wellwt by name
select
    equipment_id:                       t.temp_id, 
    WELL_TANK_CONSTRUCTION:             t1."TankConstruction",
    WELL_TANK_LEVEL:                    t1."TankLevel",
from equi_translate.worklist t
left join ai2_classrep.equiclass_ww_chemical_storage_tank t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WELLWT';

.print 'WETNSG'
-- WETNSG # Strain Gauge Load Cell Device
-- EQUIPMENT: ???
-- s4_classrep.equiclass_wetnsg <== ai2_classrep.equiclass_strain_gauge_pressure_instrument
insert into s4_classrep.equiclass_wetnsg by name
select
    equipment_id:                       t.temp_id,
    IP_RATING:                          not_applicable(),
from equi_translate.worklist t
left join ai2_classrep.equiclass_strain_gauge_pressure_instrument t1 on t1.ai2_pli_number = t.ai2_pli_number
where t.equi_class = 'WETNSG';


