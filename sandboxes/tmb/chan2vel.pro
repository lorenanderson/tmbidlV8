pro chan2vel,help=help
;+
; NAME: CHAN2VEL
;       
;
; ============================
; Syntax: chan2vel,help=help
; ============================
;
;   chan2vel  Uses CHAN Gaussian fits stored in spectrum HISTORY
;   --------  (e.g. CENTER/WIDT and their ERRORs) and uses
;             spectrum header values to convert to velocity
;
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 08mar2023 tmb for WIM project fitting gaussians in
;                    velo space does not properly return
;                    fit errors. all are zero...
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'chan2vel' & return & endif 
;
   label='Src    Vlsr   ErV     Tpk   ErT    FWHM  ErW '
   label1='       km/s           mK          km/s   '
fmt='(a3,1x,F7.2,1x,f5.2,1x,F7.2,1x,f5.2,1x,F7.2,1x,f5.2)'

;
;  fetch Gaussian fit parameters from HISTORY
   gfits,fits
   nfits=fits.ngauss            ;  # Gaussian fits 
   dx=abs(!b[0].delta_x)        ;  Hz per channel
   cen=!b[0].ref_ch             ;  reference (center) channel
   c=!light_c                   ;  c in km/sec
   freq=!b[0].rest_freq         ;  header rest freq in Hz
   k=dx*c/freq                  ;  convert chan to velocity
   src=string(!b[0].source)     ;
   src=strtrim(src,2)
;
print & print,label & print,label1 & print 
   for i=0,nfits-1 do begin
      vlsr=abs(fits.center[i]-cen)*k
      svlsr=fits.errcenter[i]*k
      tpk=fits.height[i]   & stpk=fits.errheight[i]
      fwhm=fits.width[i]*k & sfwhm=fits.errwidth[i]*k
;
      print,src,vlsr,svlsr,tpk,stpk,fwhm,sfwhm,format=fmt   
   endfor
;
return
end
