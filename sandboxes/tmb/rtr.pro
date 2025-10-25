pro rtr,help=help
;+
; NAME: RTR
;       
;
; ========================================================
; Syntax: rtr,help=help
; ========================================================
;
;   rtr Alias for 3He PNe reductions commands 
;   ---
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 02aug2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'rtr' & return & endif 
;
freey & xroll & xx & rrlflag & pause
for i=0,5 do begin & !nregion[i]=!nregion[i]-247 & endfor   
setx,!nregion[0],!nregion[5] & xx & rrlflag & pause
smo,5 & bbb,5 & rrlflag   
mk & scaley & zz & rrlflag & pause
;
return
end
