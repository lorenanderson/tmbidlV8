pro minilvcob2,vmin=vmin,vmax=vmax,stars=stars,hii=hii,help=help,ps=ps
;+
; NAME:
;      MINILVCOB2
;
;   minilvcob2   Makes longitude-velocity contour of CO total integrated  
;   ----------   intensity map for Cyg X 1.2m CfA mini CO data set 
;
;     ==========================================================================
;     Syntax: minilvcob2,vmin=vmin,vmax=vmax,stars=stars,hii=hii,help=help,ps=ps
;     ==========================================================================
;
;     KEYWORDS     vmin    - minimum velocity to be plotted
;                  vmax    - maximum velocity to be plotted
;                  stars   - plot OB stars from Kiminki et al. (2007)
;                  hii     - plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  help    - gives this help
;                  ps      - creates a PostScript file
;
;                  
;-
; V8.0 19 July 2016  drr  
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'minilvcob2' & return & endif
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
min=0.38
lines=30 & levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.14 & endfor
colors=fltarr(lines) & int=lines/6 & x=indgen(6)*int
colors=findgen(lines)*8.5
c_thick=findgen(lines)*.1
;
xlab='Galactic Longitude [deg]'
;ylab='VLSR [km/s]' 
vlab=textoidl('V_{LSR} [kms^{-1}]')
title='CO Emission in Cygnus OB2'
thick=2.5
;
if ~keyword_set(vmin) then begin & vmin=-50. & endif
if ~keyword_set(vmax) then begin & vmax=25. & endif
contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,levels=levels*min, $
   c_colors=colors,xrange=[xmax,xmin],yrange=[vmin,vmax],xtitle=xlab,ytitle=vlab,$
   title=title,charsize=2.0,c_thick=c_thick,charthick=thick,xthick=thick,$
   ythick=thick,xminor=5,yminor=10,ytickinterval=10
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
  rah = data.rah & ram = data.ram & ras = data.ras 
  decd = data.decd & decm = data.decm & decs = data.decs
  sptype = data.sptype
  ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
  ; Convert Vhelio to VLSR
  ; Convert Vhelio to VLS-- use helio2lsr, which needs decimal degrees 
  radecimal=15.*rah + .25*ram + (1./240.)*ras ; decimal degrees
  helio2lsr,vavg,vlsr,ra=radecimal,dec=dec,g=g
  glactc, ra, dec, 2000., glong, glat, 1
  syms,1,1,1
  oplot,glong,vlsr,psym=8,color=!yellow
endif
;
if keyword_set(hii) then begin 
  ; Read and plot WISE HII regions on map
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
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
