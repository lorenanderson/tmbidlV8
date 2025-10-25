;+
;NAME: he3ShiftPlot.pro
;
;PURPOSE: plot different 3He bands that have been shifted within
;         the band.  Use shiftAve.pro.
;   
;CALLING SEQUENCE: 
; ===============================================================
; SYNTAX: he3ShiftPlot, ns, help=help
; ===============================================================
;
;INPUTS:  
;
;     -ns          nsave locations to average (first is reference)
;
;OPTIONAL KEYWORDS:
;
;     -help        give help on syntax
;
;OUTPUTS:
;
;EXAMPLE: he3ShiftPlot, [5,6,7]
;
;MODIFICATION HISTORY:
;    13 Sep 2011 - Dana S. Balser
;
;-

pro he3ShiftPlot, ns, help=help
;
On_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
;
; filter on SDFITS date
;
if Keyword_Set(help) then begin
print,' ==============================================================='
print,' SYNTAX: shiftAve, ns'
print,' ==============================================================='
return
endif
;
is_jd_ok,ok
if ok ne 1 and ~Keyword_Set(restFreq) then begin
   print,'Spectrum does not have a valid rest frequency.'
   return
endif

; Loop over all ns locations
for i=0,(n_elements(ns)-2) do begin
    if (i eq 0) then begin
        shiftPlot, ns[i], ns[i+1]
    endif else begin
        shiftPlot, ns[0], ns[i+1], /zero
    endelse
endfor

return
end
