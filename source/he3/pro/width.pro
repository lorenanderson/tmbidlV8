pro width,fits=fits,help=help,rest=rest,info=info
;+
; NAME: WIDTH
;       
;
; ========================================================
; Syntax: width,fits=fits,help=help,info=info 
; ========================================================
;
;   width Takes current gaussian fit(s) from system variables and 
;   ----  calculates FWHM (and its error) in km/sec
;   ====> ASSUMES the fwhm system variable fit(s) are in CHANNELS
;   ====> ASSUMES the fits passed by structure via KeyWord 'fits' 
;
;   KEYWORDS: /help   gives help
;             /fits   input structure with fit parameters
;             /info   prints fit info DEFAULT is to run silently
;             /rest   calculates using the REST frequency in the record
;                     header. DEFAULT is to use the SKY frequency
;                     (this to do what the gaussian fit .pro's do...)
;
;-
; MODIFICATION HISTORY:
;
; V8.0 26jun2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'width' & return & endif 
if ~Keyword_Set(fits) then begin
   print,'ERROR: Must provide input structure with fit parameters !!!'
   return 
endif
;
;
ngauss=fits.ngauss
height=fits.height
hError=fits.errheight
width =fits.width
wError=fits.errwidth
center=fits.center
cError=fits.errcenter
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
; convert from channels to km/s
;
fwidth=df*width    & fwError=df*wError
fwhm=c*(fwidth/fo) & fwhmErr=c*(fwError/fo)
;
; Now pack the km/s linewidth into the fits structure
;
fits.width=fwhm & fits.errwidth=fwhmErr
;
; print only if forced via info keyword
;
fmt="('FWHM = ',f5.1,' +/-',f5.2,' km/s' )"
;
if KeyWord_Set(info) then begin
;
 for i=0,ngauss-1 do begin
     print,fwhm[i],fwhmErr[i],format=fmt
 endfor
endif
;
return
end
