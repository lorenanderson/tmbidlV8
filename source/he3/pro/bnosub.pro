pro bnosub,help=help       ;   !nfit is order of the polynomial
;+
; NAME:
;      BNOSUB
;
;   bnosub   Fit order nfit polynomial baseline to NREGION data zones.
;   ------   Does the fit automatically, so all relevant parameters must be set.
;        ==> Does NOT subtract model baseline <==
;            Intended to show baseline model atop currently !b[0].data
;
;   ========================
;   SYNTAX: bnosub,help=help
;   ========================
;
;   KEYWORDS:  help - if set gives this help
;
;-
; MODIFICATION HISTORY
; V8.1 20july2020 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2
if keyword_set(help) then begin & get_help,'bnosub' & return & endif
@CT_IN
;
copy,0,2                         ;  original data to buffer 2
;
mask,dsig,index                  ;  get index of NREGION mask channels and sigma of yaxis
;
xx=dblarr(n_elements(index))     ; data arrays for fit in double precision 
yy=dblarr(n_elements(index))
;
xx=!xx[index]                
yy=!b[0].data[index]
;
fitcoeffs=ortho_fit(xx,yy,!nfit,cfit,rms)   ;  John Lyon's fitter 
;
!b[1].data=ortho_poly(!xx,fitcoeffs)    ; John Lyon
;
; show fit
oplot,!xx,!b[1].data,thick=1.5
;
;
mask,dsig
!bfit_rms=dsig
;
if !batch eq 0 then begin
    print
    print, !nfit,dsig,format='("For NFIT =",i3,"     RMS in NREGIONs =",f7.4)'
    print
endif
;
@CT_OUT
return
end
