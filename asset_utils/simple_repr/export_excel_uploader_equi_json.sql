--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


.bail on
load excel;


copy 
    (select * from simple_repr.equi_create_masterdata) 
to ($uploader_equi_masterdata_json) (format json, array true);

copy 
    (select * from simple_repr.equi_create_attributes) 
to ($uploader_equi_attributes_json) (format json, array true);

