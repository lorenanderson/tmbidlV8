pro n3242plot,help=help,ps=ps,file=file
;+
; NAME: N3242plot
;       
;
; ====================================================================
; Syntax: n3242plot,help=help,ps=ps,file=file
; ====================================================================
;
;   n3242plot   plots Tpk vs fwhm for NGC3242 RRLs from input data file
;   ---------   currently this data file is hardwired
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21may2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'n3242' & return & endif 
;
if Keyword_Set(ps) then printon
;
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N3242.rrl'
data=' '
;
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print,'number of data points is ',kount
;
epoch=data.epoch
trans=data.trans
dn=data.dn
tpk=data.tpk
fwhm=data.fwhm 
;
idx=where(dn eq 1  and strmid(trans,0,2) ne 'He')
tave=avg(tpk[idx]) & tsig=stddev(tpk[idx])
print
print,tave,tsig
print
;
; Plot stuff
;
xtitle='FWHM (km/sec)' 
ytitle='Tpk (mK) '
title='NGC3242 RRLs'
subtitle=''
size=2.0 & thick=2.0
clr=[!black,!red,!green,!magenta,!blue,!green,!purple]
;
syms,1,1,1 ; filled circle
;syms,2,1.5,1 ; filled triangle
;
for i=0,5 do begin 
;   filter by RRL order 
;   idx=where(dn eq i+1)
    idx=where(dn eq i+1 and strmid(trans,0,2) ne 'He')
    t=tpk[idx] & w=fwhm[idx]
;   
    case i of 
            0: plot,w,t,psym=8,xtitle=xtitle,ytitle=ytitle,title=title, $ 
                    subtitle=subtitle,charsize=size,charthick=thick,symsize=1.0, $
                    xrange=[30.,60.],/xstyle,yrange=[-5.,45.],/ystyle
         else: oplot,w,t,psym=8,color=clr[i]
    endcase
endfor

if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
If Keyword_Set(file) then free_lun,lun
;
If Keyword_Set(ps) then printoff
;
return
end
