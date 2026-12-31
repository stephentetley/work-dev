# To be included with `import` not `mod`




run-equi-translate-impl worklist upload-prefix : 
    mkdir -p .asset_data
    
    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c "set variable worklist_xlsx = '{{worklist}}';" \
        -c "set variable masterdata_answers_json = '.asset_data/ai2_equi_masterdata.json';" \
        -c "set variable attributes_answers_json = '.asset_data/ai2_equi_attributes.json';" \
        -c "set variable pli_numbers_json = '.asset_data/ai2_pli_numbers.json';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_simple_equi_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/create_equi_translate_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/create_macros.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/create_ai2_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/create_s4_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/read_worklist.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/export_pli_numbers_json.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/read_ai2_answers_json.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/insert_into_ai2_classrep.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_ai2_classrep_to_s4.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_ai2_tank_shapes_to_s4.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/translate_s4_to_simple_attribs.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_masterdata.sql" \
        -c "select * from simple_repr.equi_masterdata order by temp_id;" \
        -c "select * from simple_repr.equi_attributes order by temp_id, class_name, attribute_name;" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/simple_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/super_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/temp_id_checks.sql" \
        -c "select * from simple_repr.checker_results;" \
        -c "attach '.asset_data/new_equi_translate.sqlite' as sqlite_db (type sqlite);" \
        -c ".read $WORK_DEV_ROOT/asset_utils/excel_uploader/create_equi_create_sqlite_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/excel_uploader_equi_insert_into.sql" \
        -c "detach sqlite_db;" \
        -c ".read shutdownrc"


    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --database_file .asset_data/new_equi_translate.sqlite \
        --upload_type EquiCreate \
        --output_folder . \
        --output_basename {{upload-prefix}}

run-clean :
    rm -rf .asset_data


run-setup : 
    mkdir -p .asset_data
    
    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/create_equi_translate_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/create_macros.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/create_ai2_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/create_s4_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_simple_equi_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_excel_uploader_equi_views.sql" \
        -c ".read shutdownrc"

run-process-worklist worklist :
    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c "set variable worklist_xlsx = '{{worklist}}';" \
        -c "set variable pli_numbers_json = '.asset_data/ai2_pli_numbers.json';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/read_worklist.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/export_pli_numbers_json.sql" \
        -c ".read shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GetAI2Data \
        --equi_ids_json .asset_data/ai2_pli_numbers.json \
        --mock_db_path $WORK_CSHARP_ROOT/../data/ai2_mock_db.sqlite3 \
        --output_folder .asset_data

    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c "set variable masterdata_answers_json = '.asset_data/ai2_equi_masterdata.json';" \
        -c "set variable attributes_answers_json = '.asset_data/ai2_equi_attributes.json';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/read_ai2_answers_json.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/insert_into_ai2_classrep.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_ai2_classrep_to_s4.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_ai2_tank_shapes_to_s4.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/frontend/translate_masterdata.sql" \
        -c ".read $WORK_DEV_ROOT/generated/equi_translate/translate_s4_to_simple_attribs.sql" \
        -c "select * from simple_repr.equi_masterdata order by temp_id;" \
        -c "select * from simple_repr.equi_attributes order by temp_id, class_name, attribute_name;" \
        -c ".read shutdownrc"

run-check-simple-repr :
    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/delete_from_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/simple_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/super_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/equi_checks/temp_id_checks.sql" \
        -c "select * from simple_repr.checker_results order by source_file, source_row;" \
        -c ".read shutdownrc"

run-export-uploader-files output-xlsx:
    duckdb -init duckrc .asset_data/equi_translate_db.duckdb \
        -c "set variable uploader_equi_masterdata_json = '.asset_data/excel_uploader_create_equi_masterdata.json';" \
        -c "set variable uploader_equi_attributes_json = '.asset_data/excel_uploader_create_equi_attributes.json';" \
        -c "select * from simple_repr.equi_create_masterdata;" \
        -c "select * from simple_repr.equi_create_attributes;" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/export_excel_uploader_equi_json.sql" \
        -c ".read shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --upload_type EquiCreate \
        --output_file {{output-xlsx}} \
        --masterdata_json ".asset_data/excel_uploader_create_equi_masterdata.json" \
        --classifications_json ".asset_data/excel_uploader_create_equi_attributes.json"

