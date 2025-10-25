pro tintg,help=help
;+
; NAME: TINTG
;       
;
; ========================================================
; Syntax: tintg,help=help
; ========================================================
;
;   tintg Prints integration time stored in !b[0] header
;   -----
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18july2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'tintg' & return & endif 
;
tsec=!b[0].tintg & tmin=tsec/60. & thr=tmin/60.
;no
fmt='("Integration Time = ",f8.1," min = ",f6.1," hrs")'
print & print,tmin,thr,format=fmt & print
;
return
end
