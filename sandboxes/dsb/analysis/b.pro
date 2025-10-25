;+
; NAME:
;      B
;
;   b.pro   fit polynomial baseline of order nfit to data in nregion zones 
;   ------  does the fit automatically, thus all relevant parameters must be set
;           neither a baseline model nor the resulting baseline subtracted spectrum
;           is plotted
;
;               INPUT: disp              diplay baseline fit
;
;               EXAMPLES: b, /disp       (fit baseline and display)
;
;
;  V5.0 July 2007
;      27 Dec 11 (dsb) put rms in global
;      28 Dec 11 (dsb) add display options
;-
pro b, disp=disp       ;   !nfit is order of the polynomial
;
on_error,2
compile_opt idl2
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
;fitcoeffs=poly_fit(xx,yy,!nfit,/double,status=stat,sigma=fsig)   ; IDL fitter

;
!b[1].data=ortho_poly(!xx,fitcoeffs)    ; John Lyon
;!b[1].data=poly(!xx,fitcoeffs)         ; IDL 

; show fit
if keyword_set(disp) then begin
    oplot,!xx,!b[1].data,thick=3,color=!cyan
    ans=' '
    read,ans
endif
;
; subtract the baseline model
!b[0].data[0:!nchan-1] = !b[0].data[0:!nchan-1] - !b[1].data[0:!nchan-1]   

; display
if keyword_set(disp) then begin
    show
endif

; print rms if not in batch mode
mask,dsig
if !batch eq 0 then print,'RMS in NREGIONs = ', dsig

; put rms in global
!bfit_rms=dsig

;
@CT_OUT
return
end
