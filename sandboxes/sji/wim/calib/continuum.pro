pro continuum,print=print,help=help
;+
; NAME: CONTINUUM
;       
;
; ===========================================================
; Syntax: continuum,print=print,help=help
; ===========================================================
;
;   continuum  uses !b[0] header info on ON/OFF Tsys
;   ---------  to calculate Tc continuum temp 
;              Expects STACK to contain relevant scans 
;
;              originally written for 3C286 data taken
;              for WIM G20/G45 analysis 
;
;   KEYWORDS: /help   gives help
;             /print  if set prints this info to fname 
;
;-
; MODIFICATION HISTORY:
;
; V8.1 15jul23 tmb 
;      17jul23 tmb fixed Ott flux calculation tmb read paper wrong
;      21jul23 sji changed fname to sji sandbox
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'continuum' & return & endif 
;
fname='/mnt/drang/idl/tmbidlV8/sandboxes/sji/wim/calib/Tc.dat'
;
lab1='   3C286 Continuum Temperature derived from Tsys On-Off'
lab2='Source    Trans  Pol  TsysON TsysOFF Tcont  Tcal   Freq  '
lab2=lab2+'GBTflux OttFlux Ratio'
lab3='                        K       K      K     K      GHz'
lab3=lab3+'     Jy    Jy  '
print & print,lab1 & print,lab2 & print,lab3 
fmt='(a5,2x,a8,2x,a2,3x,4(f5.1,2x),f7.5,1x,2(f5.2,1x),3x,f5.2)'
;
if Keyword_Set(print) then begin
   openw,lun,fname,/get_lun
   printf,lun,lab1 & printf,lun,lab2 & printf,lun,lab3
endif
;
for i=0,!acount-1 do begin
   fetch,!astack[i]
   src=string(!b[0].source)  & src=strtrim(src,2)
   lid=string(!b[0].line_id) & lid=strtrim(lid,2)
   pol=string(!b[0].pol_id)  & pol=strtrim(pol,2) 
   tsyson=!b[0].tsys_on
   tsysoff=!b[0].tsys_off
   tcont=tsyson-tsysoff
   tcal=!b[0].tcal
   freq=!b[0].rest_freq/1.0d+9
; Assume 2K/Jy gain at Cband
   GBTflux=tcont/2.0d
; Ott 1994 7.60 Jy @ 4.750 GHz MPIfR 100m
;     code below is incorrect interpretation of Ott, tmb sucks
;   OttFlux=7.60d*(freq/4.75d)^(-0.65d)
; correct code is
; log S[Jy] = a + b*log freq[MHz] + c*log freq[MHz]^2 
   a=0.956d & b=0.584d & c=-0.1644d
   f=freq*1000.d & logf=alog10(f) & log2f=logf^2
   logS=a+b*logf+c*log2f
   OttFlux=10^logS
;
   ratio=GBTflux/OttFlux 
;
   print,src,lid,pol,tsyson,tsysoff,tcont,tcal,freq,$
         GBTflux,OttFlux,ratio,format=fmt
   if Keyword_Set(print) then begin
      printf,lun,src,lid,pol,tsyson,tsysoff,tcont,tcal,$
             freq,GBTflux,OttFlux,ratio,format=fmt
   endif
endfor
;
if keyword_set(print) then free_lun,lun
;
return
end
