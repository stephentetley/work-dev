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


ih06-to-parquet ih06xlsx :
    duckdb -init duckrc .asset_data/floc_delta_db.duckdb \
        -c "set variable source_ih06_xlsx = '{{ih06xlsx}}';" \
        -c "set variable dest_minimal_floc_parquet = '.asset_data/existing_flocs.parquet';" \
        -f "$WORK_DEV_ROOT/asset_utils/gen_parquet/ih06_minimal_floc/ih06_minimal_floc.sql" \
        -f "shutdownrc"


make-deltas-xlsx worklist-xlsx :
    duckdb -init duckrc \
        -c "set variable existing_flocs_parquet = '.asset_data/existing_flocs.parquet';" \
        -c "set variable floc_delta_worklist_xlsx = '{{worklist-xlsx}}';" \
        -c "set variable dest_simple_floc_xlsx = '.asset_data/new_delta_flocs.xlsx';" \
        -f "$WORK_DEV_ROOT/asset_utils/floc_delta/floc_delta.sql" \
        -f "shutdownrc"


simple-floc-to-parquet :
    duckdb -init duckrc \
        -c "set variable source_simple_floc_xlsx = '.asset_data/new_delta_flocs.xlsx';" \
        -c "set variable dest_simple_floc_parquet = '.asset_data/new_deltas_simple_floc.parquet';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_floc/gen_parquet.sql" \
        -f "shutdownrc"


check-simple-floc :
    duckdb -init duckrc \
        -c "attach '.asset_data/new_deltas_simple_floc.parquet' as simple_floc_worklist;" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/floc_checks/simple_floc_checks.sql" \
        -c "select * from checker_results;" \
        -c "detach simple_floc_worklist;" \
        -f "shutdownrc"

gen-upload-file upload-prefix :
    duckdb -init duckrc \
        -c "set variable simple_floc_parquet = '.asset_data/new_deltas_simple_floc.parquet';" \
        -c "attach '.asset_data/new_floc_delta.sqlite' as sqlite_db (type sqlite);" \
        -c ".read $WORK_DEV_ROOT/asset_utils/excel_uploader/create_floc_create_sqlite_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_floc/excel_uploader_insert_into.sql" \
        -c "detach sqlite_db;" \
        -f "shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --database_file .asset_data/new_floc_delta.sqlite \
        --upload_type FlocCreate \
        --output_folder . \
        --output_basename {{upload-prefix}}

