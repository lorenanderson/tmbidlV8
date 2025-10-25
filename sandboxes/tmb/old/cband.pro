pro cband,help=help,ps=ps,file=file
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
fname='/data/gbt/vegas/xxx.dat'
;
data=' '
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print,'number of data points is ',kount
;
scan=data.scn
tsys=data.toff
freq=data.freq
;
scan_list=fltarr(10)
;
old_scan=0.0d
index=0
for i=0,kount-1 do begin
    scn=scan[i] 
    if scn ne old_scan then begin
       old_scan=scn
;       print,scn
       scan_list[index]=scn
       index=index+1
    endif
 endfor
;
print,'There are '+fstring(index,'(i4)')+' OFF scans'
print,scan_list[0:index-1],format='(i4,1x)'
;
;
xtitle='Frequency (MHz)' 
ytitle='Tsys OFF (K)'
title='AGBT15B_431_10 C Band VEGAS Tests'
size=2.0 & thick=2.0 
;
;for i=0,index-1 do begin
for i=index-1,index-1 do begin
;
    scn=scan_list[i]
    idx=where(tsys le 200. and scan eq scn)
    f=freq[idx] & ts=tsys[idx] & syms,1,0.5,1
;
    plot,f,ts,psym=8, xtitle=xtitle,ytitle=ytitle,title=title, $ 
    charsize=size,charthick=thick,symsize=size 
;
    label='Scan # = '+fstring(scn,'(i3)')
    xyouts,4100,175,label,charsize=size,charthick=thick
;
hline,50 & hline,100 & hline,30 
flag,5500 & flag,6500
;
pause
;
endfor
;
if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
return
end
