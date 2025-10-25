pro rgal,lgal,dsun,rgal,help=help,noprint=noprint
;+
; NAME: rgal
;       
;
; ========================================================
; Syntax: rgal,lgal,dsun,rgal,help=help,noprint=noprint
; ========================================================
;
;   rgal  Calculates the Galactocentric radius, rgal, for 
;   ----  an input direction in the Galactic plane, lgal,
;         and line of sight distace, dsun.
;
;         rgal, dsun in kpc  lgal in degrees 
;
;   KEYWORDS: /help     gives help
;             /noprint  if set no messages printed 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 24apr2023 tmb only tested for first qadrant
;      17may2023 tmb added noprint Keyword
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'rgal' & return & endif 
;
   r0=8.5d                      ; assume distance to Galactic Center
   gl=lgal*!dtor 
   rgal=dsun*dsun + r0*r0 - 2.d*r0*dsun*cos(gl)
   rgal=sqrt(rgal)
;
if Keyword_Set(noprint) then goto,flush
;
   clgal='Lgal = ' & cdsun='Dsun = ' & crgal='Rgal = '
   ckpc =' kpc '   & cdeg =' deg '
;
   msg = clgal+fstring(lgal,'(f6.2)')+cdeg
   msg = msg+cdsun+fstring(dsun,'(f6.2)')+ckpc
   msg = msg+crgal+fstring(rgal,'(f6.2)')+ckpc
   print,msg
; 
flush:
return
end
