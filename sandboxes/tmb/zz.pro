pro zz,help=help
;+
; NAME: ZZ
;       
;
; ========================================================
; Syntax: zz,help=help
; ========================================================
;
;   zz Alais for the commands: Erase Show Zline
;   ---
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
if Keyword_Set(help) then begin & get_help,'zz' & return & endif 
;
xx & zline 
;
return
end
