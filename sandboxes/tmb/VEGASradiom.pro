pro VEGASradiom,tsys,tintg,df,rms,help=help
;+
; NAME:
;       VEGASradiom
;
;       ===============================================
;       Syntax: VEGASradiom,tsys,tintg,df,rms,help=help
;       ===============================================
;
; VEGASradiom   Calculate theoretical rms expected from 
; -----------   current configuration of VEGAS spectrometer
;
; Theoretical radiometer equation: ;
;
; rms := k1*tsys/sqrt(k2*teff*df);
;
; where
;
;  tsys  - system temperature in milliKelvins
;  k1    - backend sampling efficiency
;           k1 = 1.00 for VEGAS 8 bit sampling
;  k2    - autocorrelator channel weighting function         
;           k2 = 1.21 for Uniform
;  tintg - integration time from SDFITS OffOn TP pair
;  teff  - ton*toff/(ton + toff)  in seconds
;  df    - frequency resolution in Hz 
;-
; v8.1 15mar2016 tmb - rewritten for VEGAS from th_rms.pro 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
if n_params() eq 0 or keyword_set(help) then begin 
   get_help,'vegasradiom' & return & endif
;
;k1=1.0d & k2=1.21d ; VEGAS FGPA
k1=1.0d & k2=1.00d ; VEGAS FGPA
;
; teff = 0.5*t_scan for equal times ON/OFF
; tintg= 2.0*t_scan
; 
; ==>   teff = 0.25*tintg
;
      teff=0.25*tintg
      rms = k1*tsys/sqrt(k2*teff*df)
;
;
return
end
