pro masstests,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
             vmin=vmin,vmax=vmax,vel=vel,novel=novel,$
             mass=mass,near=near,cygsize=cygsize,cygx=cygx,$
             circle=circle,hii=hii,help=help,ps=ps
;+
; NAME:
;      MASSTESTS
;
;   masstests  compare calculations for gas mass 
;   --------   
;
;
;
;     ==========================================================
;     Syntax: masstests,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                      vmin=vmin,vmax=vmaxvel=vel,novel=novel,$
;                      mass=mass,cygsize=cygsize,cygx=cygx,hii=hii,$
;                      stats=stats,circle=circle,help=help,ps=ps
;     ===========================================================
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;                       in Cyg X range [72.875,86.750]
;              xmax - maximum desired Galactic Longitude in degrees
;                       in Cyg X range [72.875,86.750]
;              ymin - minimum desired Galactic Latitude in degrees
;                       in Cyg X range [-4.000,5.000]
;              ymax - maximum desired Galactic Latitude in degrees
;                       in Cyg X range [-4.000,5.000]
;              vmin - minimum desired velocity in km/s; must be
;                     greater than -112 km/s
;              vmax - maximum desired velocity in km/s; must be less
;                     than 52.89 km/s
;              box  - draw a box around the Cygnus OB2 region
;              vel  - only plot WISE HII regions with known velocities
;              novel- plot OB stars without known VLSR
;              mass - calculate the mass of the displayed region
;              near - only display Cyg OB2
;           cygsize - set the angular size of the
;                       association for near (default is 1)
;              circ - draw a cygsize-sized circ (see above)  
;              cygx - plot the entire Cyg X region
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; V8.0 29 June 2016  drr
;      06 July 2016  drr added keyword vel 
;                    
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'masstests' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
if ~keyword_set(cygsize) then cygsize=1.
;
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
; Set default Cyg OB2 range
;
if ~keyword_set(xmin) then begin & xmin=77.000 & endif
if ~keyword_set(xmax) then begin & xmax=83.000 & endif
if ~keyword_set(ymin) then begin & ymin=-2.000 & endif
if ~keyword_set(ymax) then begin & ymax=2.000  & endif
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750 & ymin=-4 & ymax=5
endif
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
;
; Set velocity range. Default is entire range
vimin=0
vimax=255
if keyword_set(vmin) then begin 
    vimin=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
 endif
if keyword_set(vmax) then begin
    vimax=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
 endif
;
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & nl=n_elements(gl)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & nb=n_elements(gb)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
arr=make_array(nl,nb)
;
for i=0,nl-1 do begin
    for j =0,nb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0
                                       ;  (i.e. not on contour) 
       spect=spect[vimin:vimax] ; select desired velocity range
       sumspect=total(spect) ; integrate
       wco=sumspect*dv
       arr[i,j]=wco
       cygcenter=[80.224456,0.78422334]
       if keyword_set(near) and $
          sqrt((gl[i]-cygcenter[0])^2+$
               (gb[j]-cygcenter[1])^2) gt cygsize then arr[i,j]=0
     endfor
 endfor
;
z=where(arr lt 0.000) & arr[z] = 0 ; remove negative values
XCO=2.0e20
arr=arr*XCO
mn=min(arr) & mx=max(arr)     ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing
colors=findgen(lines)*2.45
;
xlab='Galactic Longitude [deg]'
ylab='Galactic Latitude [deg]'
;title='Harvard CfA 1.2m Integrated CO'
title=''
thick=2.5
;
;
contour,arr,gl,gb,min_value=min,levels=levels,$
        xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle,xtitle=xlab,$
        ytitle=ylab,title=title,charsize=2.5,c_thick=c_thick,charthick=thick,$
        xthick=thick,ythick=thick,/fill,/isotropic,c_colors=colors
;
; Make the mass calculations and print out the comparison
; First follow Schneider (2006)
ms=arr*6.6e-24
;d=1.33e3
d=1.37e+03
a=abs(dl*db)*n_elements(where(ms gt 0))
print,a
ms=ms*abs(dl*db)*d^2
ms=total(ms)
print,ms
; Now follow Wright (2016)
u=2*1.008 ; atomic mass of hydrogen
mh=1.6727e-27 ; mass of hydrogen atom in kg
;nh=2.61945e+21 ; average H2 column density over 1 deg region
;nh=1.85835e+21 ; average H2 column density over 1 deg region
nh=7.93200e+21 ; average column density over 1 deg region
pc2cm=3.085677e+18 ; convert pc to cm
r=cygsize/!radeg*d*pc2cm ; radius in cm of plotted region
msun=2.00e30
mw=u*mh*nh*!pi*r*r/msun
; Print out the results
fmt0='(a15,1x,f6.2,1x,a22)'
fmt1='(i8,1x,a26)'
fmt2='(a39,1x,f5.2)'
print,"The mass of the",r/pc2cm,"pc plotted region is:",format=fmt0
print,ms,"using Schneider's method",format=fmt1
print,mw,"using Wright's method",format=fmt1
print,"The ratio of the calculations (S:W) is ",ms/mw,format=fmt2
;
if ~keyword_set(vmin) then begin & vmin=-113 & endif
if ~keyword_set(vmax) then begin & vmax= 53  & endif
lower=strtrim(string(round(vmin)),1) & upper=strtrim(string(round(vmax)),1)
unit=textoidl('kms^{-1}')
leq=textoidl(' \leq V_{LSR} \leq  ')
color=!black
if keyword_set(ps) then color=!gray
al_legend,lower+unit+leq+upper+unit+'   ',$
    /left_legend,/bottom,background_color=color,charsize=1.5
;
syms,1,1,1
v=textoidl('V_{LSR}')
known='Stars with known '+v
unknown='Stars without known '+v
wise='HII Regions'
clrs=[!yellow,!blue]
psyms=[8,8]
names=[known,wise]
if keyword_set(novel) then begin 
   psyms=[8,8,8] 
   names=[known,unknown,wise] 
   clrs=[!yellow,!red,!blue]
endif
if ~keyword_set(hii) then begin
   psyms=[8]
   names=[known]
   clrs=[!yellow]
endif
;
al_legend,names,colors=clrs,psym=psyms,$
          /right_legend,/bottom,background_color=color,charsize=1.5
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
glactc, ra, dec, 2000., glong, glat, 1
;
if keyword_set(vel) then begin
   vel=where(vavg ge vmin and vavg le vmax)
   glong=glong[vel] & glat=glat[vel] & vavg=vavg[vel] 
endif
;
syms,1,1,1
oplot,glong,glat,psym=8,color=!yellow
;  
if keyword_set(novel) then begin
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
;
overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
for i=0,nw-1 do begin ; Kiminki data
    num=mt91w[i]
    for j=0,n-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
        if mt91[j] eq num then begin & overlap[i]=1 & endif
   endfor
endfor
;
onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
oplot,glongw,glatw,psym=8,color=!red
endif
;
; Read and plot WISE HII regions on contour
if keyword_set(hii) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
   if keyword_set(vel) then begin
      vel=where(vlsr ge vmin and vlsr le vmax)
      glong=glong[vel] & glat=glat[vel] & vlsr=vlsr[vel] 
   endif
   ;
   syms,1,1,1
   oplot, glong, glat, psym=8, color=!blue
   ;
   if keyword_set(box) then begin
      xmin=79.5000 & xmax=81.000 & ymin=0.000 & ymax=1.500
      plots,xmin,ymin & plots,xmin,ymax,/continue,thick=2.5
      plots,xmin,ymax & plots,xmax,ymax,/continue,thick=2.5
      plots,xmax,ymax & plots,xmax,ymin,/continue,thick=2.5
      plots,xmax,ymin & plots,xmin,ymin,/continue,thick=2.5
   endif
endif
;
theta=cygsize
racenter=tenv(20,33,16)
deccenter=tenv(41,18,45)
glactc,racenter,deccenter,2000,glcenter,gbcenter,1
if keyword_set(circle) then $
   tvcircle,theta,glcenter,gbcenter,!green,/data,thick=1
;
; Make a scale bar by creating a contour of levels and plotting it
; atop the existing contour
scl=make_array(2,lines)
; Find the highest index, hst, in levels in the displayed contour (since there is a
; buffer of a few levels between the max value and the max of levels)
hst=max(where(abs(levels-mx) eq min(abs(levels-mx))))
; Start at index 1 because levles starts 1 level below the min value on the contour
for i=1,hst+1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
ylab=textoidl('W_{CO} [Kkms^{-1}]')
position=[.91,.15,.95,.80]
if xmax-xmin eq ymax-ymin then position=[.68,.15,.72,.80]
; Plot the scale bar
contour,scl,findgen(2),levels,/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),charsize=1.5,/fill,xminor=1,yminor=1,/ystyle
;
; Write label for scale bar
xyouts,position[0]+.055,position[1]+.325,ylab,align=0.5,charsize=2.5,charthick=2,$
       /normal,orientation=270
;
if Keyword_Set(ps) then printoff
;
!x.crange=oldxcrange
;
return
end
