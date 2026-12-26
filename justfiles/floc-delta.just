# To be included with `import` not `mod`


clean :
    rm -f .asset_data/floc_delta_db.duckdb 

run-floc-delta-impl ih06-xlsx worklist-xlsx upload-prefix :
    mkdir -p .asset_data
    duckdb -init duckrc .asset_data/floc_delta_db.duckdb \
        -c "set variable source_ih06_xlsx = '{{ih06-xlsx}}';" \
        -c "set variable floc_delta_worklist_xlsx = '{{worklist-xlsx}}';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/create_simple_floc_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/s4_repr/create_ih06_floc_table.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/s4_repr/read_ih06_floc_export.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/floc_delta/floc_delta.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/floc_checks/simple_floc_checks.sql" \
        -c "select * from simple_repr.checker_results;" \
        -c "attach '.asset_data/new_floc_delta.sqlite' as sqlite_db (type sqlite);" \
        -c ".read $WORK_DEV_ROOT/asset_utils/excel_uploader/create_floc_create_sqlite_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_repr/excel_uploader_floc_insert_into.sql" \
        -c "detach sqlite_db;" \
        -f "shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --database_file .asset_data/new_floc_delta.sqlite \
        --upload_type FlocCreate \
        --output_folder . \
        --output_basename {{upload-prefix}}


