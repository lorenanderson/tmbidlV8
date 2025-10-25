;+
;NAME: he3ShiftAve.pro
;
;PURPOSE: average different 3He bands that have been shifted within
;         the band.  Use shiftAve.pro.
;   
;CALLING SEQUENCE: 
; ===============================================================
; SYNTAX: he3ShiftAve, ns, help=help, buffer=buffer
; ===============================================================
;
; INPUTS:
;         -ns  nsave locations to average (first is reference)
;              if /buffer KeyWord set these are BUFFER slots 
;
; OPTIONAL KEYWORDS:
;
;         -help        give help on syntax
;         -buffer      use buffer arrays instead of nsaves
;                  ==> only use buffer arrays (1-2;4-8;10-15) 
;                      the others are being used. 
;
; EXAMPLE: he3ShiftAve, [5,6,7]
;
;
;-
;MODIFICATION HISTORY:
;    11 Mar 2011 - Dana S. Balser
;    07 May 2013 - (dsb) use buffer arrays (1-2;4-8) instead of nsaves
;                  N.B., buffers 3 and 9 are being used!!!
;    08aug2019 tmb - cleaned up documentation 
;                    decided to use average tintg rather than max
;
;-

pro he3ShiftAve, ns, help=help, buffer=buffer
;
On_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
;
; filter on SDFITS date
;
if Keyword_Set(help) then begin &
   get_help,'he3shiftave' & get_help,'shiftAve' & return & endif
;
is_jd_ok,ok
if ok ne 1 and ~Keyword_Set(restFreq) then begin
   print,'Spectrum does not have a valid rest frequency.'
   return
endif
;
; deal with the integration time
;
avgtintg=0.
;
for i=0,n_elements(ns)-1 do begin
   case Keyword_Set(buffer) of
      1: begin
         copy,ns[i],0
         avgtintg=avgtintg+!b[0].tintg
         end
   else: begin
         getns,ns[i]
         avgtintg=avgtintg+!b[0].tintg
      end
   endcase
endfor
avgtintg=avgtintg/n_elements(ns)
;
; Loop over all ns locations
;
for i=0,(n_elements(ns)-2) do begin
    if (i eq 0) then begin
        if Keyword_Set(buffer) then begin
            shiftAve, ns[i], ns[i+1], /buffer
        endif else begin
            shiftAve, ns[i], ns[i+1]
        endelse
    endif else begin
        if Keyword_Set(buffer) then begin
            shiftAve, ns[0], ns[i+1], /zero, /buffer
        endif else begin
            shiftAve, ns[0], ns[i+1], /zero
        endelse
    endelse
endfor
;   
; adjust tintg
!b[0].tintg=avgtintg
;
;xx
;rrlflag, dnmax=14

return
end
