pro crms,help=help,ps=ps,file=file
;+
; NAME: CRMS
;       
;
; ====================================================================
; Syntax: crms,help=help,ps=ps,file=file
; ====================================================================
;
;   crms  examines VEGAS data for C band tests
;   ----  calculates rms 
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 02mar2016 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'crms' & return & endif 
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
; load STACK all 3C147 data
; 
clearset
clrstk
setsource,'3C147' & settype,'ON'
select
;
kount=!acount-1
;
fname='/data/gbt/vegas/jan16_rms.dat'
;
;
xtitle='Frequency (MHz)' 
ytitle='RMS (mK)'
title='AGBT15B_431_10 C Band VEGAS Tests 3C147'
size=2.0 & thick=2.0 
;
fmt1='(a5,1x,a4,1x,f6.1,1x,a2,1x,f6.1,1x,f4.1,1x,f8.1,'
fmt2='1x,f6.1)'
fmt=fmt1+fmt2
;
;
!nrset=1 & !nregion[0]=3500 & !nregion[1]=4500
;
deja_vu=0
for i=0,kount do begin
;for i=0,3 do begin
;
    rec=!astack[i]
    fetch,rec
    mask,rms
    rms=rms*1000.d
;
    id=string(!b[0].line_id)
    tsys=!b[0].tsys
    toff=!b[0].tsys_off
    tcal=!b[0].tcal
    pol=string(!b[0].pol_id)
    freq=!b[0].rest_freq/1.e+6
    bank=string(!b[0].proc_id)
    tintg=!b[0].tintg
;
    print,' RRL  Bank  Freq  Pol  Tsys  Tcal  RMS  Tintg'
    print,'             MHz        K     K     mK   sec
    print,id,bank,freq,pol,tsys,tcal,rms,tintg,format=fmt
    label='STACK slot '+fstring(i,'(i3)')+' = data record '
    label=label+fstring(rec,'(f6.0)')
;    print,label
;
    if KeyWord_Set(file) then begin
       if deja_vu eq 0 then begin
          openw,lun,fname,/get_lun
          printf,lun,title
          printf,lun,' RRL  Bank  Freq  Pol  Tsys  Tcal  RMS  Tintg'
          printf,lun,'             MHz        K     K     mK   sec'
          deja_vu=1
       endif
       printf,lun,id,bank,freq,pol,tsys,tcal,rms,tintg,format=fmt
;
    endif
;
;
endfor
;
flush:
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
return
end
