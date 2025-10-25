pro test_csv,data,header=header,help=help
;+
; NAME:
;       test_csv
;
;             ==============================================
;             Syntax: test_csv,data,,header=header,help=help
;             ==============================================
;
;   test_csv  procedure to create a test csv file
;   --------   
;
; INPUTS:     DATA   - a structure of the data which is to be formatted.
;
; KEYWORDS:
;             HELP   - if set gives syntax help.
;             HEADER - assigns a header for the created csv file.
;                      (see write_csv syntax for more)
;
;-
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE                MODIFICATION:
;  sji        16nov2021 to 18nov2021     Procedure Created
;
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'test_csv' & return & endif
;
fname='/mnt/drang/idl/tmbidlV8/sandboxes/sji/csv/testfile'
write_csv,fname,data,header=header
;
return
end
