pro kim7lv,stats=stats,mid=mid,help=help,ps=ps
;+
; NAME:
;       KIM7LV
;
;            ==========================================
;            Syntax: kim7lv,stats=stats,help=help,ps=ps
;            ==========================================
;
;   kim7lv   Read in stars from Kiminki et al 2007 paper
;   ------   and coordinates from Wright et al 2015 paper and 
;            plot a corresponding (l,v) diagram
;
;
;   KEYWORDS:  MID   - plot Vmid (Vmid=0.5*(Vmin+Vmax))
;            STATS   - print out statistics
;             HELP   - get syntax help
;               PS   - creates .ps file 
;
;
; MODIFICATION HISTORY:
;
; V8.0  02  Aug 2016 drr  
;       04  Aug 2016 drr added keyword /mid
;
;-
;

on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'kim7lv' & return & endif
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
; Table of velocities for stars in Kiminki paper, with positions 
;   as listed in Wright et al 2015
fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91=data.mt91 & mt91=ulong(mt91)
vavg=data.vavg
error=data.e_vavg
low=vavg-error
high=vavg+error
vmid=data.vmid
rah = data.rah
ram = data.ram
ras = data.ras
decd = data.decd
decm = data.decm
decs = data.decs
sptype = data.sptype
n=n_elements(mt91)
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
radecimal=15.*rah + .25*ram + (1./240.)*ras
;
glactc, ra, dec, 2000., glong, glat, 1
;helio2lsr,vavg,vlsr,ra=radecimal,dec=dec,g=g
vel_frame,vavg,radecimal,dec,vlsr,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;
syms,1,1,1
ylab='Galactic Longitude'
vlab=textoidl('V_{LSR}')
title='L-V Diagram of Cygnus OB2 Stars'
; Plot the stars
xrange=[min(lo_vlsr)-1,max(hi_vlsr)+1] ; to include full error bars on plot
yrange=[min(glong)-0.01,max(glong)+0.01]
plot,vlsr,glong,psym=8,/xstyle,/ystyle,xtitle=vlab,$
     ytitle=ylab,charsize=2.5,charthick=2,xrange=xrange,yrange=yrange
oplot,vlsr,glong,psym=8,color=!red
;
for i=0,n-1 do begin
    plots,lo_vlsr[i],glong[i] & plots,hi_vlsr[i],glong[i],/continue,thick=1
endfor
;
if keyword_set(stats) then begin
   errors=fltarr(n_elements(lo_vlsr)+n_elements(hi_vlsr))
   errors[0:n_elements(lo_vlsr)-1]=abs(vlsr-lo_vlsr)
   errors[n_elements(lo_vlsr):n_elements(errors)-1]=abs(vlsr-hi_vlsr)
   sorterr=errors[sort(errors)]
   fmt='(a18,2x,f11.7,1x,a5)'
   print,'Mean VLSR:',avg(vlsr),'km/s',format=fmt
   print,'Median VLSR:',vlsr[n_elements(vlsr)/2],'km/s',format=fmt
   print,'St Dev VLSR:',stddev(vlsr),'km/s',format=fmt
   print,'Max VLSR:',max(vlsr),'km/s',format=fmt
   print,'Min VLSR:',min(vlsr),'km/s',format=fmt
   print,'Mean VLSR Error:',avg(errors),'km/s',format=fmt
   print,'Median VLSR Error:',sorterr[n_elements(errors)/2],'km/s',format=fmt
   print,'St Dev VLSR Error:',stddev(errors),'km/s',format=fmt
   print,'Max VLSR Error:',max(errors),'km/s',format=fmt
   print,'Min VLSR Error:',min(errors),'km/s',format=fmt
endif
;
; See Kiminki et al. (2007) Section 4 for information on the radial
;    velocity calculations, and discussion of Vavg vs Vmid
;
if keyword_set(mid) then begin 
   ; Convert Vhelio-mid to Vlsr-mid and plot
   vel_frame,vmid,radecimal,dec,vlsrmid,inframe='HELIO',outframe='LSR'
   syms,1,1,1
   oplot,vlsrmid,glong,psym=8,color=!red
endif
;
if Keyword_Set(ps) then printoff
;
return
end

