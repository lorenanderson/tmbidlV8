pro tcal,help=help,ps=ps,file=file
;+
; NAME: CBAND
;       
;
; ====================================================================
; Syntax: cband,help=help,ps=ps,file=file
; ====================================================================
;
;   vegas  examines VEGAS data for C band tests
;   -----  uses STACK
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 04feb2016 tmb based on vegas.pro 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'cband' & return & endif 
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
;fname='/data/gbt/vegas/xxx.dat'
fname='/data/gbt/vegas/jan16_Toff.dat'
;fname='/home/bania/GBT/VEGAS/jan16/alpha.dat'

;
data=' '
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print,'number of data points is ',kount
;
tsys=data.tcal
freq=data.freq
pol=data.pol
;
idxx=where(pol eq 'XX')
idyy=where(pol eq 'YY')
;
xtitle='Frequency (MHz)' 
ytitle='Tcal (K) '
title='AGBT15B_431_10 C Band VEGAS Tests: W3 Scan 20'
;subtitle='Tsys for (ON-OFF)/OFF'
;subtitle='Tsys for PS OFF'
subtitle=' '
size=2.0 & thick=2.0 
;
fxx=freq[idxx] & tsxx=tsys[idxx]
fyy=freq[idyy] & tsyy=tsys[idyy]
;
syms,1,1,1 ; circle
plot,fxx,tsxx,psym=8,xtitle=xtitle,ytitle=ytitle,title=title, $ 
      subtitle=subtitle,charsize=size,charthick=thick,symsize=1.0, $
      xrange=[4000,8000],/xstyle,yrange=[2,12],/ystyle
oplot,fxx,tsxx,linestyle=0
;
syms,2,1.5,1 ; triangle
oplot,fyy,tsyy,psym=8,color=!red
oplot,fyy,tsyy,linestyle=5,color=!red
;
xyouts,4300,4,'XX',charsize=size,charthick=thick
xyouts,4300,3,'YY',charsize=size,charthick=thick,color=!red

;
hline,20 
;
;
if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
return
end
