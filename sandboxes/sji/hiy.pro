pro hiy,help=help
;+
; NAME:
;       hiy
;
;            ==============================================
;            Syntax: hiy, help=help
;            ==============================================
;
;   hiy      procedure to get y-values of HI data from hico.pro
;   ---   
;
; KEYWORDS:
;             HELP - if set gives syntax help.
;
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE         MODIFICATION:
;  sji        02nov2021           Procedure created
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'hiy' & return & endif
;
yvals=-!b[0].data
hiy=yvals[0:nptxhix-1]
;
return
end
