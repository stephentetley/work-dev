# To be included with `import` not `mod`

# output is generated in the folder `generated` a subfolder of the folder 
# the "top level" just file is run from. 


run-gen-sql-impl :
    mkdir -p generated
    duckdb -init duckrc \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/gensql/gen_create_ai2_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/gensql/gen_create_s4_classrep_tables.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/gensql/gen_delete_from_s4_classrep.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/gensql/gen_insert_into_ai2_classrep.sql" \
        -c ".read $WORK_DEV_ROOT/asset_utils/equi_translate/gensql/gen_translate_s4_to_simple_attribs.sql" \
        -c ".read shutdownrc"
