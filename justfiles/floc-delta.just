# To be included with `import` not `mod`


clean :
    rm -f .asset_data/floc_delta_db.duckdb 

run-floc-delta-impl ih06-xlsx worklist-xlsx output-xlsx :
    mkdir -p .asset_data
    duckdb -init duckrc .asset_data/floc_delta_db.duckdb \
        -c "set variable source_ih06_xlsx = '{{ih06-xlsx}}';" \
        -c "set variable floc_delta_worklist_xlsx = '{{worklist-xlsx}}';" \
        -c "set variable uploader_floc_masterdata_json = '.asset_data/excel_uploader_create_floc_masterdata.json';" \
        -c "set variable uploader_floc_attributes_json = '.asset_data/excel_uploader_create_floc_attributes.json';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_simple_floc_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_excel_uploader_floc_views.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/s4_repr/create_ih06_floc_table.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/s4_repr/read_ih06_floc_export.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/floc_delta/floc_delta.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/floc_checks/simple_floc_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/export_excel_uploader_floc_json.sql" \
        -c "select * from simple_repr.checker_results;" \
        -c "attach '.asset_data/new_floc_delta.sqlite' as sqlite_db (type sqlite);" \
        -c ".read $WORK_DEV_ROOT/asset_utils/excel_uploader/create_floc_create_sqlite_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/excel_uploader_floc_insert_into.sql" \
        -c "detach sqlite_db;" \
        -f "shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --upload_type FlocCreate \
        --output_file {{output-xlsx}} \
        --masterdata_json ".asset_data/excel_uploader_create_floc_masterdata.json" \
        --classifications_json ".asset_data/excel_uploader_create_floc_attributes.json"


