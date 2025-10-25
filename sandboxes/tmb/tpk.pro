pro tpk,help=help,ps=ps,file=file
;+
; NAME: TPK
;       
;
; ====================================================================
; Syntax: tpk,help=help,ps=ps,file=file
; ====================================================================
;
;   tpk   plots Gaussian Tpk fits for W3 C band
;   -----  
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 26feb2016 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'tpk' & return & endif 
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
;fname='/data/gbt/vegas/xxx.dat'
;fname='/data/gbt/vegas/jan16_Toff.dat'
fname='/home/bania/GBT/VEGAS/jan16/alpha.dat'

;
data=' '
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print,'number of data points is ',kount
;
tpk=data.tpk
freq=data.freq
pol=data.pol
;
idxx=where(pol eq 'XX')
idyy=where(pol eq 'YY')
;
xtitle='Frequency (MHz)' 
ytitle='Tpk (K) '
title='AGBT15B_431_10 C Band VEGAS Tests: W3 Scan 20'
subtitle='Tpk from Gaussian fits'
size=2.0 & thick=2.0 
;
fxx=freq[idxx] & tsxx=tpk[idxx]
fyy=freq[idyy] & tsyy=tpk[idyy]
;
syms,1,1,1 ; circle
plot,fxx,tsxx,psym=8,xtitle=xtitle,ytitle=ytitle,title=title, $ 
      subtitle=subtitle,charsize=size,charthick=thick,symsize=1.0, $
      xrange=[4000,8000],/xstyle,yrange=[0.,8.],/ystyle
oplot,fxx,tsxx,linestyle=0
;
syms,2,1.5,1 ; triangle
oplot,fyy,tsyy,psym=8,color=!red
oplot,fyy,tsyy,linestyle=0,color=!red
;
; calculate stats for Tpk 
;
mxx=mean(tsxx) & sdxx=stddev(tsxx)
smxx=fstring(mxx,'(f5.2)') & ssdxx=fstring(sdxx,'(f5.2)')
myy=mean(tsyy) & sdyy=stddev(tsyy)
smyy=fstring(myy,'(f5.2)') & ssdyy=fstring(sdyy,'(f5.2)')
;
lab='VEGAS <rms> = 0.085 K'
pm=textoidl("\pm")
xlab='XX = '+smxx+' '+pm+' '+ssdxx
ylab='YY = '+smyy+' '+pm+' '+ssdyy
;
xyouts,4300,1.5,lab,charsize=size,charthick=thick,color=!magenta
xyouts,4300,1.0,xlab,charsize=size,charthick=thick
xyouts,4300,0.5,ylab,charsize=size,charthick=thick,color=!red
;
;
; compare with old C band Rx and ACS
;
fname='/data/gbt/W3/W3_ACS.dat'
;
acs=' '
read_table,fname,data=acs,/silent
;
tpk=acs.tpk/1.d+3   ; switch to K from mK
etpk=acs.etpk/1.d+3
pol=acs.pol
id =acs.id
line=acs.line
;
idxx=where(pol eq 'XX' and line eq 'h')
nx=n_elements(idxx)
;
tpkxx=tpk[idxx]
etpkxx=etpk[idxx]
polxx=pol[idxx]
idx=id[idxx]
linex=line[idxx]
;
; now find the goddamn frequencies 
;
IDacs=['IH112','IH110','IH109','IH108','IH107','IH106','IH105','IH104']
IDfreq=[4618.8,4874.2,5008.9,5148.7,5293.7,5444.3,5600.6,5762.9]
;
fxx=fltarr(nx)
for i=0,nx-1 do begin
    fxx[i]=idfreq[where(idacs eq idx[i])]
endfor
;
for i=0,nx-1 do begin & print,idx[i],linex[i],fxx[i],polxx[i],tpkxx[i],etpkxx[i] & endfor

ix=sort(fxx)
fxx=fxx[ix] & tpkxx=tpkxx[ix]
syms,1,1,1 ; circle
oplot,fxx,tpkxx,psym=8
oplot,fxx,tpkxx,linestyle=1

idyy=where(pol eq 'YY' and line eq 'h')
ny=n_elements(idyy)
;
tpkyy=tpk[idyy]
etpkyy=etpk[idyy]
polyy=pol[idyy]
;
idy=id[idyy]
liney=line[idyy]
fyy=fltarr(ny)
for i=0,ny-1 do begin
    fyy[i]=idfreq[where(idacs eq idy[i])]
endfor
;
;for i=0,nx-1 do begin & print,idx[i],linex[i],fxx[i],polxx[i],tpkxx[i],etpkxx[i] & endfor
for i=0,ny-1 do begin & print,idy[i],liney[i],fyy[i],polyy[i],tpkyy[i],etpkyy[i] & endfor

iy=sort(fyy)
fyy=fyy[iy] & tpkyy=tpkyy[iy]
syms,2,1.5,1 ; triangle
oplot,fyy,tpkyy,psym=8,color=!red
oplot,fyy,tpkyy,linestyle=1,color=!red
;
; calculate stats for Tpk 
;
mxx=mean(tpkxx) & sdxx=stddev(tpkxx)
smxx=fstring(mxx,'(f5.2)') & ssdxx=fstring(sdxx,'(f5.2)')
myy=mean(tpkyy) & sdyy=stddev(tpkyy)
smyy=fstring(myy,'(f5.2)') & ssdyy=fstring(sdyy,'(f5.2)')
;
print,mxx,sdxx
print,myy,sdyy
;
;
lab='ACS + Old C band Rx'
xlab='XX = '+smxx+' '+pm+' '+ssdxx
ylab='YY = '+smyy+' '+pm+' '+ssdyy
;
xyouts,6500,1.5,lab,charsize=size,charthick=thick,color=!magenta
xyouts,6500,1.0,xlab,charsize=size,charthick=thick
xyouts,6500,0.5,ylab,charsize=size,charthick=thick,color=!red
;
if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
return
end
