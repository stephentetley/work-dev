--
-- Copyright 2026 Stephen Tetley
-- 
-- Use of this source code is governed by the Apache 2.0 license
-- that can be found in the LICENSE file.
--


.bail on
load excel;


copy 
    (select distinct on (ai2_pli_number) ai2_pli_number from equi_translate.worklist) 
to ($pli_numbers_json) (format json, array true);

