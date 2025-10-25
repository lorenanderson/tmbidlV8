pro fwhm,help=help,rehash=rehash,info=info,rest=rest
;+
; NAME: FWHM
;       
;
; ========================================================
; Syntax: fwhm,help=help,rehash=rehash,info=info,rest=rest
; ========================================================
;
;   fwhm  Takes current gaussian fit(s) from system variables and 
;   ----  calculates FWHM (and its error) in km/sec
;   ====> ASSUMES the fwhm system variable fit(s) are in CHANNELS
;
;   KEYWORDS: /help   gives help
;             /rehash fetches fit parameters stored in record by HISTORY.pro
;             /info   prints fit info DEFAULT is to run silently
;             /rest   calculates using the REST frequency in the record
;                     header. DEFAULT is to use the SKY frequency
;                     (this to do what the gaussian fit .pro's do...)
;
;-
; MODIFICATION HISTORY:
;
; V8.0 15may2019 tmb
;      26jun2019 tmb modified to work with doit.pro 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'fwhm' & return & endif 
;
;  Restore Gaussian fit parameters from stored by HISTORY.pro
if Keyword_Set(rehash) then rehash,/reset 
;
;  Pack fits into structure 
case Keyword_Set(info) of 
   0: gfits,fitvals,/noinfo,/nohdr
else: gfits,fitvals
endcase
;
ngauss=fitvals.ngauss
height=fitvals.height
hError=fitvals.errheight
width =fitvals.width
wError=fitvals.errwidth
center=fitvals.center
cError=fitvals.errcenter
;
; N.B. width assumed to be in channels !
;
;print,ngauss,height,hError,width,wError,center,cError
;
rfreq=!b[0].rest_freq/1.d+6   ; rest frequency in MHz
sfreq=!b[0].sky_freq/1.d+6    ; sky    "        "  "
;
bw=!b[0].bw/1.d+6               ; spectrum BW in MHz
nchan=double(!b[0].data_points)
df=bw/nchan                     ; channel freq. width in MHz
;
c=!light_c                      ; light speed in km/sec
case Keyword_Set(rest) of
   0: fo=sfreq
else: fo=rfreq 
endcase
;
fmt="('FWHM = ',f5.1,' +/-',f5.2,' km/s' )"
;
; now loop through all the fits
;
for i=0,ngauss-1 do begin
    fwidth=df*width[i] & fwError=df*wError[i]
    fwhm=c*(fwidth/fo) & fwhmErr=c*(fwError/fo)
;
print,fwhm,fwhmErr,format=fmt
;
endfor
;
return
end
