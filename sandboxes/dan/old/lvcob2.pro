pro lvcob2,legend=legend,stars=stars,hii=hii,err=err,mid=mid,help=help,ps=ps
;+
; NAME:
;      LVCOB2
;
;   lvcob2   Makes longitude-velocity contour of CO total integrated  
;   ----------   intensity map for Cyg X 1.2m CfA mini CO data set 
;
;     ================================================================================
;     Syntax: lvcob2,stars=stars,hii=hii,err=err,mid=mid,legend=legend,help=help,ps=ps
;     ================================================================================
;
;     KEYWORDS     legend  - plot a legend 
;                  stars   - plot OB stars from Kiminki et al. (2007) 
;                            using Vavg
;                  hii     - plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  err     - plot error bars for stellar velocities (Vavg)
;                            if stars are plotted 
;                  mid     - overplot Vmid if stars (Vavg) are plotted
;                            if stars are plotted 
;                  help    - gives this help
;                  ps      - creates a PostScript file
;
;                  
;-
; V8.0 26 July 2016  drr  
;      27 July 2016  drr added keywords /legend, /stars, and /hii     
;      01  Aug 2016  drr changed helio2lsr to vel_frame for vhelio-->vlsr 
;      04  Aug 2016  drr added keyword /mid         
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'lvcob2' & return & endif
;
oldxcrange=!x.crange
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
gb0=-9.000e1 & db=5.000e-1 & gb=findgen(361) & gb=gb0+gb*db
vlsr0=-4.586045262155e2 & d_vlsr=1.030571969000 & vlsr=findgen(891) 
vlsr=vlsr0+vlsr*d_vlsr
;
; Set CygOB2 range
xmin=77.000 & xmax=83.000 
ymin=-2.000 & ymax=2.000
;
; Take care of scaling for each pixel (bzero and bscale given in header)
b0=7.000e1 & bscale=2.500e-3
;
; Take care of longitude and latitude range
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & xmn=min(gl_idx)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & ymn=min(gb_idx)
xrange=n_elements(gl)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
arr=make_array(xrange,891)
;
for i=0,xrange-1 do begin
     for j=0,890 do begin
       x=lab[xmn+i,*,j]
       x=x[gb_idx]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+b0
       if count ne 0 then spect[idx]=0 
       sumspect=total(spect)
       intco=sumspect*db
       arr[i,j]=intco
     endfor
endfor
;
lines=30. & levels=fltarr(lines)+1
levels=findgen(lines)*((max(arr)-min(arr))/lines) ; line spacing 1/30th of range
colors=findgen(lines)*8
c_thick=findgen(lines)*.15 ; increase line thickness with intensity
;
xlab='Galactic Longitude [deg]'
vlab=textoidl('V_{LSR} [kms^{-1}]')
title=''
thick=2.5
;
if ~keyword_set(vmin) then begin & vmin=-50 & endif
if ~keyword_set(vmax) then begin & vmax=20 & endif
if (keyword_set(err) or keyword_set(mid)) and keyword_set(stars) then begin 
   vmax=47.
endif
;
contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,levels=levels,c_thick=c_thick, $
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
vlsr=fltarr(256) & gl=fltarr(121) & gb=fltarr(73)
for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;
; define galactic longitude
;
for j=0,120 do begin 
    gl[j]=gl0+float(j)*dl 
    for k=0,72 do begin
       gb[k]=gb0+float(k)*db       
     endfor ; k loop
endfor     ; j loop 
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
; Define ranges
xmin=77.000 & xmax=83.000 & ymin=-2.000 & ymax=2.000
;
; Take care of longitude and latitude ranges
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & xmn=min(gl_idx)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & ymn=min(gb_idx)
xrange=n_elements(gl)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
arr=make_array(xrange,256)
;
for i=0,xrange-1 do begin
     for j=0,255 do begin
       x=mini[j,i,*]
       x=x[gb_idx]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+bzero
       if count ne 0 then spect[idx]=0; don't plot NaNs    
       sumspect=total(spect)
       intco=sumspect*db
       arr[i,j]=intco
     endfor
endfor
;
lines=30. & levels=fltarr(lines)+1 
levels=findgen(lines)*((max(arr)-min(arr))/lines) ; line spacing 1/30th of range
colors=fltarr(lines) & int=lines/6 & x=indgen(6)*int
colors=findgen(lines)*8.5
c_thick=findgen(lines)*.1
; Contour of CO over existing HI contour 
contour,arr,gl,vlsr,min_value=0.00,levels=levels,/noerase,/overplot,$
       c_thick=c_thick,c_colors=!red
;
if keyword_set(stars) then begin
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
  vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
  vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;  helio2lsr,vavg,vlsr1,ra=radecimal,dec=dec,g=g
;  print,'average difference between helio2lsr and vel_frame:',avg(abs(vlsr1-vlsr))
;  The average difference between VLSRs from helio2lsr and vel_frame
;     procedures is 0.25454416 km/s
  glactc, ra, dec, 2000., glong, glat, 1
  if ~keyword_set(mid) then begin
    syms,1,1,1
    oplot,glong,vlsr,psym=8,color=!yellow
  endif
  if keyword_set(err) and ~keyword_set(mid) then begin 
    color=!yellow
    for i=0,n_elements(vlsr)-1 do begin
        plots,glong[i],lo_vlsr[i] & plots,glong[i],hi_vlsr[i],/continue,$
                                      color=color,thick=1
    endfor
  endif
  if keyword_set(mid) then begin 
     ; Convert Vhelio-mid to Vlsr-mid and plot
     vel_frame,vmid,radecimal,dec,vlsrmid,inframe='HELIO',outframe='LSR'
     syms,1,1,1
     oplot,glong,vlsrmid,psym=8,color=!green
  endif
  ; Note: 2 stars are out of the velocity range on the plot (with 
  ;       VLSRs of 28.906752 km/s and 31.287423 km/s)
endif
;
if keyword_set(hii) then begin 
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
  syms,1,1,1
  oplot, glong, vlsr, psym=8, color=!blue
endif
;
; If legend keyword is set, add a legend labeling CO and HI, and stars and
;    HII regions if desired (i.e. /stars and /hii keywords are passed
if keyword_set(legend) then begin
   syms,1,1,1
   names=['HI','CO'] & psym=[0,0] & colors=[!gray,!red] & thick=[12,1]
   if keyword_set(stars) then begin 
      names=[[names],'OB stars'] & psym=[[psym],8] & colors=[[colors],!yellow]
      thick=[[thick],1]
   endif
   if keyword_set(hii) then begin 
      names=[[names],'HII Regions'] & psym=[[psym],8] & colors=[[colors],!blue]
      thick=[[thick],1]
   endif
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
