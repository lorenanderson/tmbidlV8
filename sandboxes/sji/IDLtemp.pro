pro IDLtemp,help=help
;+
; NAME:
;       IDLtemp
;
;            ==============================================
;            Syntax: IDLtemp,help=help
;            ==============================================
;
;   IDLtemp  procedure to...
;   -------   
;
; KEYWORDS:
;             HELP - if set gives syntax help.
;
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE              MODIFICATION:
;  sji        06jul2021 to 22jul2021   Template Created
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'IDLtemp' & return & endif
;
return
end
