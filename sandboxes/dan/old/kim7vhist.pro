pro kim7vhist,stats=stats,mid=mid,bin=bin,thick=thick,charthick=charthick,$
              charsize=charsize,help=help,ps=ps
;+
; NAME:
;       KIM7VHIST
;
;            ===============================================================
;            Syntax: kim7vhist,stats=stats,thick=thick,charthick=charthick,$
;                     charsize=charsize,help=help,ps=ps
;            ===============================================================
;
;   kim7vhist   Read in stars from Kiminki et al 2007 paper
;   ------   and coordinates from Wright et al 2015 paper and 
;            plot a corresponding (l,v) diagram
;
;
;   KEYWORDS:  MID   - plot Vmid (Vmid=0.5*(Vmin+Vmax))
;            STATS   - print out statistics
;              BIN   - set the bin size
;            THICK   \
;        CHARTHICK    } Normal keywords for plotting procedure
;         CHARSIZE   /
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
if keyword_set(help) then begin & get_help,'kim7vhist' & return & endif
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
;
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
;
; Convert ra,dec to gl,gb
glactc, ra, dec, 2000., glong, glat, 1
;helio2lsr,vavg,vlsr,ra=radecimal,dec=dec,g=g
vel_frame,vmid,radecimal,dec,vlsr,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;
;
; Create the histogram
;
ylab='N'
vlab=textoidl('V_{LSR} (kms^{-1})')
title='';'Velocity Distribution of Stars in Cyg OB2'
bin = 5
if ~keyword_set(bin) then begin & bin = sqrt(n_elements(vlsr)) & endif
;xrange = [min(vlsr)-1.5*bin,max(vlsr)+1.5*bin]
xrange=[-50,50]
yrange = [0,round(max([n_elements(where(vlsr gt 0 and vlsr lt bin)),$
                 n_elements(where(vlsr lt 0 and abs(vlsr) lt bin))])*1.1)]
; Make the histogram using edited hist_plot, found in dan's sandbox
if ~keyword_set(thick) then begin & thick=2 & endif
if ~keyword_set(charthick) then begin & charthick=2 & endif
if ~keyword_set(charsize) then begin & charsize=2 & endif
;nbins=8 ; 4 bins on each side of 0 looks best
nbins=2*round(118./bin)
hist_plot,vlsr,binsize=bin,nbins=nbins,xrange=xrange,yrange=yrange,xtitle=vlab,$
          ytitle=ylab,title=title,thick=thick,xthick=thick,ythick=thick,$
          charthick=charthick,charsize=charsize
;
;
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
;
if Keyword_Set(ps) then printoff
;
return
end

