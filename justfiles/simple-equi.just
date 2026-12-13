# To be included with `import` not `mod`

run-simple-equi-impl masterdata-worklist-xlsx attributes-worklist-xlsx upload-prefix :
    mkdir -p .asset_data
    just masterdata-worklist-to-parquet {{masterdata-worklist-xlsx}}
    just attributes-worklist-to-parquet {{attributes-worklist-xlsx}}
    just check-simple-equi
    just gen-upload-file {{upload-prefix}}

masterdata-worklist-to-parquet masterdata-worklist :
    echo "here.2"
    duckdb -init duckrc \
        -c "set variable source_se_masterdata_xlsx = '{{masterdata-worklist}}';" \
        -c "set variable dest_se_masterdata_parquet = '.asset_data/simple_equi_masterdata.parquet';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_equi/gen_masterdata_parquet.sql" \
        -f "shutdownrc"

attributes-worklist-to-parquet attributes-worklist :
    duckdb -init duckrc \
        -c "set variable source_se_attributes_xlsx = '{{attributes-worklist}}';" \
        -c "set variable dest_se_attributes_parquet = '.asset_data/simple_equi_attributes.parquet';" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_equi/gen_attributes_parquet.sql" \
        -f "shutdownrc"

check-simple-equi :
    duckdb -init duckrc \
        -c "attach '.asset_data/simple_equi_masterdata.parquet' as masterdata_worklist;" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/setup_checker_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/equi_checks/simple_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/equi_checks/super_equi_checks.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_file_checkers/equi_checks/temp_id_checks.sql" \
        -c "select * from checker_results;" \
        -c "detach masterdata_worklist;" \
        -f "shutdownrc"


gen-upload-file upload-prefix :
    duckdb -init duckrc \
        -c "attach '.asset_data/simple_equi_masterdata.parquet' as masterdata_worklist;" \
        -c "attach '.asset_data/simple_equi_attributes.parquet' as attributes_worklist;" \
        -c "attach '.asset_data/new_simple_equi.sqlite' as sqlite_db (type sqlite);" \
        -c ".read $WORK_DEV_ROOT/asset_utils/excel_uploader/create_equi_create_sqlite_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/simple_equi/excel_uploader_insert_into.sql" \
        -c "detach sqlite_db;" \
        -c "detach attributes_worklist;" \
        -c "detach masterdata_worklist;" \
        -f "shutdownrc"

    dotnet run --project $WORK_CSHARP_ROOT/GenExcelUpload \
        --database_file .asset_data/new_simple_equi.sqlite \
        --upload_type EquiCreate \
        --output_folder . \
        --output_basename {{upload-prefix}}

