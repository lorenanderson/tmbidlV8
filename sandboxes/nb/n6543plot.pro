pro n6543plot,help=help,ps=ps,file=file
;+
; NAME: N6543plot
;       
;
; ====================================================================
; Syntax: n6543plot,help=help,ps=ps,file=file
; ====================================================================
;
;   n6543plot   plots Tpk vs fwhm for NGC6543 RRLs from input data file
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 13feb2019 nb
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'n6543' & return & endif 
;
if Keyword_Set(ps) then printon
;
;
;
fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N6543.dat'
;fname='/home/bazarsen/N6543.dat'
data=' '
;
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print,'number of data points is ',kount
;
src=data.sourceh
trans=data.trans
dn=data.dn
tpk=data.tpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
rms=data.rms
tintg=data.tintg
epoch=data.epoch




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
title='NGC6543 RRLs'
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
