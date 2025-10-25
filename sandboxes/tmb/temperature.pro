pro temperature,rgal,temp,help=help,noprint=noprint
;+
; NAME: temperature 
;       
;
; =======================================================
; Syntax: temperature,rgal,temp,help=help,noprint=noprint
; =======================================================
;
;   temperature  Calculates the electron temperature
;   -----------  for input Rgal.  Uses Trey's Te vs Rgal 
;                fit for first Galactic quadrant HII regions
;                 from WISE census: 
;
;   Te [K] = 4493 + 359 x Rgal [kpc]
;          = 6647. for Rgal = 6.0 kpc 
;
;   KEYWORDS: /help     gives help
;             /noprint  if set no messages printed 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 07jun2023 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) or n_params() ne 2 then begin
   get_help,'temperature' & return & endif
;
; find the nearest KDE Rgal to input Rgal
;
temp = 4493 + 359 * rgal 
;
if Keyword_Set(noprint) then goto,flush
;
   crgal='Rgal = ' & ctmp ='Te = ' 
   ckpc =' kpc '   & ckelvin =' K'
;
   msg = crgal+fstring(rgal,'(f6.2)')+ckpc
   print,msg
   msg = ctmp+fstring(temp,'(f6.0)')+ckelvin
   print,msg
; 
flush:
return
end
