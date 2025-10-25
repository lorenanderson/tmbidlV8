pro ctest,help=help,ps=ps,file=file
;+
; NAME: CTEST
;       
;
; ====================================================================
; Syntax: ctest,help=help,ps=ps,file=file
; ====================================================================
;
;   ctest  examines VEGAS data for C band tests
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
; V8.0 23feb2016 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ctest' & return & endif 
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
; load STACK with the alpha lines for C band tuning
; Ldata_14B_431_10.tmbidl
a1=[1152,1153,1158,1159,1162,1163,1166,1167,1172,1173,1176,1177]
a2=[1182,1183,1188,1189,1192,1193,1196,1197,1204,1205,1210,1211]
a3=[1214,1215,1220,1221,1224,1225,1232,1233,1238,1239,1246,1247]
a4=[1252,1253,1260,1261,1268,1269,1272,1273,1278,1279]
;
x=[a1,a2,a3,a4]
;
clrstk
addem,x
;
kount=!acount-1
;
tnom=4.05 ; nominal Tpk for this average of all alpha
          ; lines in scn 20 

;
;setx,2800,4800
setx,2600,4600
sety,-0.5,5
!nfit=3
;nreg=[3057,3342,3682,3915,4360,4940]
;nreg=[3000,3267,3630,3887,4372,5000]
;nreg=[2800,3150,3550,3830,4385,4800]
;nreg=[2600,3030,3440,3800,4365,4600]
;nreg=[2600,2968,3364,3800,4365,4600]
;nreg=[2600,2904,3305,3776,4384,4600]
nreg=[2600,2800,3240,3800,4360,4600]
nrset,3,nreg
nron
!ngauss=1
;!bgauss=3891 & !egauss=4368
;!bgauss=3885 & !egauss=4332
!bgauss=3835 & !egauss=4347
;
;fname='/data/gbt/vegas/jan16.dat'
fname='/data/gbt/vegas/jan16_Toff.dat'
;
;
xtitle='Frequency (MHz)' 
ytitle='Tpk (mK)'
title='AGBT15B_431_10 C Band VEGAS Tests'
size=2.0 & thick=2.0 
;
fmt1='(a5,1x,a4,1x,f6.1,1x,a2,1x,f6.1,1x,f4.1,1x,f5.3,'
fmt2='1x,f5.2,1x,f6.1)'
fmt=fmt1+fmt2
;
;
deja_vu=0
;for i=0,kount do begin
for i=38,43 do begin
;
    rec=!astack[i]
    fetch,rec
    smo,3
    bbb,!nfit,/no
    mask,rms
    rrlflag 
    zline
    g
    gfits,info,/noinfo,/nohdr
    tpk=info.height
    diff=(tpk-tnom)/tnom
    diff=diff*100.
;
;    hline,tpk,color=!red
;    hline,tnom ; flag <Tpk>
;
    id=string(!b[0].line_id)
    tsys=!b[0].tsys
    toff=!b[0].tsys_off
    tcal=!b[0].tcal
    pol=string(!b[0].pol_id)
    freq=!b[0].rest_freq/1.e+6
    bank=string(!b[0].proc_id)
;
    print,' RRL  Bank  Freq  Pol  Tsys  Tcal  RMS   Tpk  Toff'
    print,id,bank,freq,pol,tsys,tcal,rms,tpk,toff,format=fmt
    label='STACK slot '+fstring(i,'(i3)')+' = data record '
    label=label+fstring(rec,'(f6.0)')
    print,label
;
    if KeyWord_Set(file) then begin
       if deja_vu eq 0 then begin
          openw,lun,fname,/get_lun
          printf,lun,title
          printf,lun,' RRL  Bank  Freq   Pol  Tsys  Tcal  RMS   Tpk  Toff'    
          printf,lun,'             MHz          K     K    K     K     K'
          deja_vu=1
       endif
       printf,lun,id,bank,freq,pol,tsys,tcal,rms,tpk,toff,format=fmt
;
    endif
;
pause
;
endfor
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
return
end
