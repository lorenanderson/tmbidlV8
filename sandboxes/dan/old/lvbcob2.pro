pro lvbcob2,gb,legend=legend,trim=trim,help=help,ps=ps
;+
; NAME:
;      LVBCOB2
;
;   lvbcob2   Makes longitude-velocity contour map of CO total integrated  
;   ----------   intensity, HI total integrated intensity, OB stars, and 
;                HII region recomibnation emission for Cyg OB2 at a given
;                Galactic latitude gb [deg]
;
;     ==================================
;     Syntax: lvbcob2,gb,help=help,ps=ps
;     ==================================
;
;     PARAMETERS   gb      - Galactic latitude in degrees
;
;     KEYWORDS     legend  - plot a legend
;                  trim    - only use data for GL=[79,81.5] and GB=[0,1.5]
;                  help    - gives this help
;                  ps      - creates a PostScript file
;
;                  
;-
; V8.0 30 Sep 2016  drr  
;        
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'lvbcob2' & return & endif
;
oldxcrange=!x.crange
;
npar=n_params()
gberr="Please enter a single value for Galactic latitude between "+$
      "-4 degrees and 5 degrees"
case npar of
          1: if gb lt -4. or gb gt 5. then begin & print, gberr & return & endif
          else: print, gberr
endcase
if keyword_set(help) or npar ne 1 then begin & get_help,'lvbcob2' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
infile ='/data/hi/lab/lab.fit'
lab=mrdfits(infile,0,hdr,status=status,/silent)
;
; Define longitude, latitude, and velocity arrays
gl0=1.800e2 & dl=-5.000e-1 & gl=findgen(721) & gl=gl0+gl*dl
gb0=-9.000e1 & db=5.000e-1 & glat=findgen(361) & glat=gb0+glat*db
vlsr0=-4.586045262155e2 & d_vlsr=1.030571969000 & vlsr=findgen(891) 
vlsr=vlsr0+vlsr*d_vlsr
;
; Set CygOB2 range
xmin=77.000 & xmax=83.000 
ymin=-2.000 & ymax=2.000
if keyword_set(trim) then begin 
   xmin=79.000 & xmax=81.500 & ymin=0.000 & ymax=1.500
endif
;
; Take care of scaling for each pixel (bzero and bscale given in header)
b0=7.000e1 & bscale=2.500e-3
;
; Take care of longitude and latitude range
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & xmn=min(gl_idx)
gb_idx=where(glat ge ymin and glat le ymax) & glat=glat[gb_idx] & ymn=min(gb_idx)
xrange=n_elements(gl)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
arr=make_array(xrange,891)
;
;bdiff=abs(glat-gb)
;ib=where(bdiff eq min(bdiff))
diff=glat-gb
mindiff=min(abs(diff))
ib=where(abs(diff) eq mindiff)
;
for i=0,xrange-1 do begin
     for j=0,890 do begin
       x=lab[xmn+i,ymn+ib,j]
       x=x[gb_idx]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+b0
       if count ne 0 then spect[idx]=0 
       sumspect=total(spect)
       inthi=sumspect*db
       arr[i,j]=inthi
     endfor
endfor
;
lines=40. & levels=fltarr(lines)+1
levels=findgen(lines)*((max(arr)-min(arr))/lines) ; line spacing 1/30th of range
colors=findgen(lines)*6
c_thick=findgen(lines)*.15 ; increase line thickness with intensity
;
xlab='Galactic Longitude [deg]'
vlab=textoidl('V_{LSR} [kms^{-1}]')
btxt=strtrim(string(gb,format='(f5.2)'),1)
;fmt='(f5.2)'
;btxt=strtrim(string(gb),1,format=fmt)
title='l-v Diagram of Cyg OB2 at b='+btxt
thick=2.5
;
if ~keyword_set(vmin) then begin & vmin=-50 & endif
if ~keyword_set(vmax) then begin & vmax=20 & endif
if (keyword_set(err) or keyword_set(mid)) and keyword_set(stars) then begin 
   vmax=47.
endif
;
;contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,levels=levels,c_thick=c_thick, $
;   c_colors=colors,xrange=[xmax,xmin],yrange=[vmin,vmax],xtitle=xlab,ytitle=vlab,$
;   title=title,charsize=2.0,charthick=thick,xthick=thick,$
;   ythick=thick,xminor=5,/fill
contour,arr,gl,vlsr,/xstyle,/ystyle,levels=levels,c_thick=c_thick, $
   c_colors=colors,xrange=[xmax,xmin],yrange=[vmin,vmax],xtitle=xlab,ytitle=vlab,$
   title=title,charsize=2.0,charthick=thick,xthick=thick,$
   ythick=thick,xminor=5,/fill

;
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
v0  = -1.128982E+02 & dv =  6.501820E-01 
gl0 = 8.700000E+01  & dl = -1.250000E-01
gb0 = -4.000000     & db = +1.250000E-01
vlsr=fltarr(256) & gl=fltarr(121) & glat=fltarr(73)
for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;
; define galactic longitude
;
for j=0,120 do begin 
    gl[j]=gl0+float(j)*dl 
    for k=0,72 do begin
       glat[k]=gb0+float(k)*db       
     endfor ; k loop
endfor     ; j loop 
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
;; Define ranges
;xmin=77.000 & xmax=83.000 & ymin=-2.000 & ymax=2.000
;;
;; Take care of longitude and latitude ranges
;gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & xmn=min(gl_idx)
;gb_idx=where(glat ge ymin and glat le ymax) & glat=glat[gb_idx] & ymn=min(gb_idx)
;xrange=n_elements(gl)
;print,xrange
;xmn=min(gl_idx) & ymn=min(gb_idx)
;;
;xrange=121
;arr=make_array(xrange,256)
;;;
;;bdiff=abs(glat-gb)
;;ib=where(bdiff eq min(bdiff))
;;
;for i=0,xrange-1 do begin
;     for j=0,255 do begin
;       x=mini[j,i,ib]
;       x=x[gb_idx]
;       idx=where(x eq -32768, count)
;       spect=float(x)*bscale+bzero
;       if count ne 0 then spect[idx]=0; don't plot NaNs    
;       sumspect=total(spect)
;       intco=sumspect*db
;       arr[i,j]=intco
;     endfor
;endfor
;;
;lines=30. & levels=fltarr(lines)+1 
;levels=findgen(lines)*((max(arr)-min(arr))/lines) ; line spacing 1/30th of range
;c_thick=findgen(lines)*.1
;; Contour of CO over existing HI contour 
;contour,arr,gl,vlsr,min_value=0.00,levels=levels,/noerase,/overplot,$
;       c_thick=c_thick,c_colors=!red
;;
arr=make_array(121,256)
;
bdiff=abs(glat-gb)
ib=where(bdiff eq min(bdiff))
;
for i=0,120 do begin
     for j=0,255 do begin
       x=mini[j,i,ib]
       spect=float(x)*bscale+bzero
       if x eq -32768 then spect=0;!values.f_nan
       intco=spect*db
       arr[i,j]=intco
   endfor
  endfor
;
min=0.1
lines=15
levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.33 & endfor
;
;if keyword_set(ps) then begin & colors=[!black] & endif
c_thick=1
;
contour,arr,gl,vlsr,levels=levels*min,c_colors=!red,$
      c_thick=c_thick,/overplot,/noerase
;
; Table of velocities for stars in Kiminki paper, with positions 
;   as listed in Wright et al 2015
fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91=data.mt91
n=n_elements(mt91)
vavg=data.vavg 
error=data.e_vavg
low=vavg-error
high=vavg+error
vmid=data.vmid
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
; Convert Vhelio to VLSR-- helio2lsr and vel_frame need RA decimal degrees 
radecimal=15.*rah + .25*ram + (1./240.)*ras ; decimal degrees
vel_frame,vavg,radecimal,dec,vlsr,inframe='HELIO',outframe='LSR'
glactc, ra, dec, 2000., glong, glat, 1
syms,1,1,1
;
bdiff=abs(glat-gb)
if min(bdiff) lt 0.125 then begin
   ib=where(bdiff lt 0.125)
   glong=glong[ib] & vlsr=vlsr[ib]
;   print,glong
   oplot,glong,vlsr,psym=8,color=!yellow
endif

; Read and plot HII regions on map
fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
read_table, fname, data=data, /silent
glong=data.glong
glat=data.glat
vlsr=data.vlsr
cyg=where(glong gt 77. and glong lt 83. and glat gt -2. and glat lt 2.)
glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
sane=where(vlsr gt -900) 
glong=glong[sane] & glat=glat[sane] & vlsr=vlsr[sane] 
;
bdiff=abs(glat-gb)
if min(bdiff) lt 0.125 then begin
   ib=where(bdiff lt 0.125)
   glong=glong[ib] & vlsr=vlsr[ib]
   syms,1,1,1
   oplot,glong,vlsr,psym=8,color=!blue
endif
;
; If legend keyword is set, add a legend labeling CO and HI, and stars and
;    HII regions if desired (i.e. /stars and /hii keywords are passed
if keyword_set(legend) then begin
   syms,1,1,1
   names=['HI','CO','OB stars','HII Regions'] 
   psym=[0,0,8,8] 
   colors=[!gray,!red,!yellow,!blue] 
   thick=[12,1,1,1]
   al_legend,names,psym=psym,textcolors=[255],colors=colors,/bottom,$
     background_color=!black,thick=thick,charsize=1.5,charthick=1.5
endif
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
