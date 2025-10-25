pro zzz,help=help
;+
; NAME:
;       zzz
;
;            ==============================================
;            Syntax: zzz,help=help
;            ==============================================
;
;   zzz      procedure to ensure that test_csv.pro is working correctly
;            and read the created csv file.
;   ---   
;
; KEYWORDS:
;             HELP - if set gives syntax help.
;
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE              MODIFICATION:
;  sji        11nov2021 to nov2021   Template Created
;
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'zzz' & return & endif
;
fname='/mnt/drang/idl/tmbidlV8/sandboxes/sji/csv/testfile'
;
get_lun,U
openr,U,fname
;
test=read_csv(fname)
print,test
;
;
return
end
