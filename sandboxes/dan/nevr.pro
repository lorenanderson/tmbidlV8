pro nevr,contour=contour,whii=whii,av=av,cgps=cgps,bar=bar,circle=circle,$
                 radius=radius,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
                 elden=elden,legend=legend,zoom=zoom,help=help,ps=ps
;+
; NAME: NEVR
;       
;       ================================================================
;       Syntax:nevr,contour=contour,whii=whii,av=av,cgps=cgps,bar=bar,$
;                   circle=circle,radius=radius,xmin=xmin,xmax=xmax,$
;                   ymin=ymin,ymax=ymax,$
;                   elden=elden,legend=legend,zoom=zoom,help=help,ps=ps
;       ================================================================
;
;   nevr Create a plot of electron density vs radius for HII regions,
;   ----    including Cyg OB2, assuming that the central cavity is an
;           HII region with radius 12pc (this radius may be changed with
;           the radius keyword)
;         
;
;
;   KEYWORDS: contour - draw the contour, same as cob2emission.pro 
;                     | (The indented keywords only apply if the 
;                     |   contour keyword is passed)
;                     `--> whii - plot WISE HII regions, not stars
;                          av - plot extinction, Av, instead of colden  
;                          cgps - plot emission contours from CGPS
;                          bar  - draw a 50pc scale bar
;                          circle - draw a circle around the cavity in emission
;                          xmin - define minimum Galactic longitude (deg)
;                          xmax - define maximum Galactic longitude (deg)
;                          ymin - define minimum Galactic latitude (deg)
;                          ymax - define maximum Galactic latitude (deg)
;                          legend - draw a legend
;              radius - define the radius of the sphere
;               elden - print the electron density, assuming sphere 
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 31 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'nevr' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff
;
; Set x and y ranges
if ~keyword_set(xmin) then begin & xmin=79.000 & endif
if ~keyword_set(xmax) then begin & xmax=81.000 & endif
if ~keyword_set(ymin) then begin & ymin=0.000 & endif
if ~keyword_set(ymax) then begin & ymax=1.500 & endif
;
if keyword_set(zoom) then begin & xmin=79.75 & xmax=80.5 & ymin=0.75 & ymax=1.375 & endif
;
; Read in CfA 1.2m data
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
v0  = -1.128982E+02 & dv =  6.501820E-01 & vlsr=findgen(256) & vlsr=vlsr*dv + v0
gl0 = 8.700000E+01  & dl = -1.250000E-01 & gl=findgen(121) & gl=gl*dl + gl0
gb0 = -4.000000     & db = +1.250000E-01 & gb=findgen(73) & gb=gb*db + gb0
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
; Take care of longitude (x) and latitude (y) ranges
gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx] & nl=n_elements(gl)
gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx] & nb=n_elements(gb)
xmn=min(gl_idx) & ymn=min(gb_idx)
;
;
;
ncfa=make_array(nl,nb)     ; Array for contour
for i=0,nl-1 do begin
    for j =0,nb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       sumspect=total(spect) ; integrate
       wco=sumspect*dv
       ncfa[i,j]=wco
     endfor
endfor
;
xco=2.e20 ; Value accepted in Heyer & Dame A&A paper
z=where(ncfa lt 0.000) & ncfa[z]=0.000
Nh2=xco*ncfa ; N_H2 = X_CO * W_CO
Np=2.*Nh2    ; N_protons = N_HI + 2*N_H2
;
plotgl=gl & plotgb=gb
;
avfactor=2.21e+21 ; Guver & Ozel, 2009
if keyword_set(av) then begin & Np=Np/avfactor & endif
;
;
mn=min(Np) & mx=max(Np) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
if keyword_set(av) then levels=(mn-spacing)+findgen(lines)*spacing
;
colors=findgen(lines)*2.45 
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title = 'Emission in Cyg OB2'
;
if keyword_set(contour) then begin
   contour,Np,plotgl,plotgb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
           yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
           charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
endif
;
;
; Used for circle keyword later, to define the enclosed region
if ~keyword_set(radius) then radius=12.
;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg/2.
dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg/2.
centercoord=[80.15,1.05]
;
;
;
; Read in 1420MHz emission data
file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
reg1 = mrdfits(file1,0,hdr,status=status,/silent)
reg2 = mrdfits(file2,0,hdr,status=status,/silent)
reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
l1=def_l+7.675e+01 & b1=def_b + 3.000
l2=def_l+7.675e+01 & b2=def_b - 1.000
l3=def_l+8.075e+01 & b3=def_b + 3.00
l4=def_l+8.075e+01 & b4=def_b - 1.000
;                               
l1idx=where(l1 lt xmax and l1 gt xmin) & b1idx=where(b1 lt ymax and b1 gt ymin)
l1=l1[l1idx] & b1=b1[b1idx]
reg1=reg1[min(l1idx):max(l1idx),min(b1idx):max(b1idx)]
l2idx=where(l2 lt xmax and l2 gt xmin) & b2idx=where(b2 lt ymax and b2 gt ymin)
l2=l2[l2idx] & b2=b2[b2idx]
reg2=reg2[min(l2idx):max(l2idx),min(b2idx):max(b2idx)]
l3idx=where(l3 lt xmax and l3 gt xmin) & b3idx=where(b3 lt ymax and b3 gt ymin)
l3=l3[l3idx] & b3=b3[b3idx]
reg3=reg3[min(l3idx):max(l3idx),min(b3idx):max(b3idx)]
;
; Take a detour to find the density in the circled region
calc1xmin=centercoord[0]-theta & calc1xmax=centercoord[0]+theta
calc1ymin=centercoord[1]-theta & calc1ymax=centercoord[1]+theta
calc2xmin=centercoord[0]-theta*.755511 & calc2xmax=centercoord[0]+theta*.755511
calc2ymin=centercoord[1]-theta*.755511 & calc2ymax=centercoord[1]+theta*.755511
l4calc1idx=where(l4 lt calc1xmax and l4 gt calc1xmin)
b4calc1idx=where(b4 lt calc1ymax and b4 gt calc1ymin)
l4calc2idx=where(l4 lt calc2xmax and l4 gt calc2xmin)
b4calc2idx=where(b4 lt calc2ymax and b4 gt calc2ymin)
reg4calc1=reg4[min(l4calc1idx):max(l4calc1idx),min(b4calc1idx):max(b4calc1idx)]
reg4calc2=reg4[min(l4calc2idx):max(l4calc2idx),min(b4calc2idx):max(b4calc2idx)]
l4calc1=l4[l4calc1idx] & b4calc1=b4[b4calc1idx]
l4calc2=l4[l4calc2idx] & b4calc2=b4[b4calc2idx]
;contour,reg4calc1,l4calc1,b4calc1,levels=findgen(20),/overplot,c_thick=2,color=!yellow
;contour,reg4calc2,l4calc2,b4calc2,levels=findgen(20),/overplot,c_thick=2,color=!blue
avgnecirc=avg(reg4calc1+reg4calc2)/2
;
l4idx=where(l4 lt xmax and l4 gt xmin) & b4idx=where(b4 lt ymax and b4 gt ymin)
l4=l4[l4idx] & b4=b4[b4idx]
reg4=reg4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
; Plot 1420MHz continuum contours with cgps keyword
if keyword_set(cgps) and keyword_set(contour) then begin   
  ;c_levels=findgen(75)*13.5+5
  lo=min(reg4) & hi=max(reg4)
  n_levels=70
  if keyword_set(zoom) then n_levels=35
  c_levels=findgen(n_levels)*1.1*(hi-lo)/(n_levels-1)+.9*lo
  c_thick=c_levels/n_levels
  ; Region 4 covers the whole region!
  ;    contour,reg1,l1,b1,levels=c_levels,/overplot,color=!white
  ;    contour,reg2,l2,b2,levels=c_levels,/overplot,color=!white
  ;    contour,reg3,l3,b3,levels=c_levels,/overplot,color=!white
  contour,reg4,l4,b4,levels=c_levels,/overplot,c_thick=c_thick,color=!red
  contour,reg4calc1,l4calc1,b4calc1,levels=findgen(20),/overplot,$
          c_labels=fltarr(100)+1,c_thick=2,color=!yellow
  contour,reg4calc2,l4calc2,b4calc2,levels=findgen(20),/overplot,$
          c_labels=fltarr(100)+1,c_thick=2,color=!blue
  label='CGPS Radio Continuum Emission'
endif
;
;
;
;
;
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
if keyword_set(contour) then oplot,glongw,glatw,psym=8,color=!yellow
;
;
;
;
;
; Determine which stars are in the circle
centerl=80.15 & centerb=1.05
dr=sqrt((glongw-centerl)^2+(glatw-centerb)^2)
;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
;print,theta
incircle=where(dr lt theta/2.)
ncircle=n_elements(incircle)
insptype=sptype[incircle]
insptype=strtrim(insptype,2)
;
types=['O3If+O6V','O3If','O5III','O5I+O3.5III','O5If+B0V','O5.5V',$		 
       'O6V','O6I+O5.5III','O6.5III','O7V','O7V+O9V','O7III','O7.5V',$	
       'O7.5III','O8V','O8.5V','O8.5I','O9V+B6V','O9V','O9V+B9V','O9III',$
       'O9I','O9.5V','O9.5V+B0V','O9.5I','B0V','B0V+B3V','B0V+B2V',$		 
       'B0III','B0Iab','B0.5V','B0.5V+B2.5V','B0.5V+B1.5V','B1V','B1V+B2V',$
       'B1III','B1I','B1Ib','B1.5V','B1.5III','B1.5III+B1V','B2Ve','B2V',$
       'B2V+B3V','B2III','B2II','B2.5V','B3V','B3IV','B3III','B3I','B3.5Ia+',$		
       'B4V','B4III','B5V','B5IV','WC4','WN7o/CE+O7V((f))','WC6+O8III',$
       'O6IV+O9III','O6.5III','O7I+O6I+O9V','O7I','O7I+O9I','O8III+O8III',$	
       'O8II','O9.5V','B0.2V','B0Ia','B0Ib+B0III','B0Ib','B0.5III','B0.7Ib']
;
;
; Create array that, for each spectral type, contains QH, QHe, qH, qHe
;    See Ionizing Photon Emission Rates from O- and Early B-Type Stars and Clusters
;    by Sternberg, Hoffman, & Pauldrach
QHQHeqHqHe=[$
            ;V
            49.87, 49.29,  24.84,   24.26,$;O3V
            49.68, 49.06,  24.72,   24.09,$;O4V
            49.59, 48.94,  24.66,   24.01,$;O4.5V
            49.49, 48.83,  24.59,   23.93,$;O5V
            49.39, 48.70,  24.52,   23.83,$;O5.5V
            49.29, 48.56,  24.45,   23.72,$;O6V
            49.18, 48.46,  24.37,   23.65,$;O6.5V
            49.06, 48.32,  24.28,   23.53,$;O7V
            48.92, 48.11,  24.17,   23.36,$;O7.5V
            48.75, 47.86,  24.03,   23.14,$;O8V
            48.61, 47.55,  23.92,   22.85,$;O8.5V
            48.47, 47.17,  23.80,   22.50,$;O9V
            48.26, 46.63,  23.62,   21.99,$;O9.5V
            48.02, 45.82,  23.40,   21.20,$;B0V
            47.71, 45.36,  23.12,   20.77,$;B0.5V
            ;III
            49.98, 49.42,  24.83,   24.27,$;O3III
            49.86, 49.23,  24.71,   24.08,$;O4III
            49.78, 49.11,  24.64,   23.97,$;O4.5III
            49.72, 49.01,  24.58,   23.88,$;O5III
            49.64, 48.90,  24.51,   23.77,$;O5.5III
            49.56, 48.81,  24.43,   23.69,$;O6III
            49.46, 48.64,  24.33,   23.52,$;O6.5III
            49.36, 48.50,  24.24,   23.38,$;O7III
            49.12, 48.09,  24.00,   22.98,$;O8III
            49.01, 47.87,  23.89,   22.75,$;O8.5III
            48.86, 47.47,  23.74,   22.35,$;O9III
            48.67, 46.81,  23.55,   21.69,$;O9.5III
            48.39, 46.24,  23.27,   21.12,$;B0III
            48.06, 45.66,  22.93,   20.54,$;B0.5III
            ;I
            50.10, 49.53,  24.82,   24.25,$;O3I
            50.02, 49.34,  24.70,   24.02,$;O4I
            49.98, 49.29,  24.63,   23.94,$;O4.5I
            49.93, 49.17,  24.56,   23.80,$;O5I
            49.87, 49.06,  24.48,   23.67,$;O5.5I
            49.82, 48.98,  24.41,   23.57,$;O6I
            49.75, 48.86,  24.31,   23.42,$;O6.5I
            49.57, 48.56,  24.08,   23.08,$;O7.5I
            49.50, 48.42,  23.99,   22.91,$;O8I
            49.37, 48.14,  23.84,   22.60,$;O8.5I
            49.24, 47.73,  23.68,   22.17,$;O9I
            49.04, 46.94,  23.44,   21.35] ;O9.5I
;
;
;
;
;
;
; Now create an array that stores the indeces of the QHQHeqHqHe
;  values for each star in types
indexes=[29,29,18,32,32,4,$
         5,34,21,7,7,22,8,$
         22,9,10,38,11,11,11,25,$
         39,12,12,40,13,13,13,$
         27,40,14,14,14,14,14,$
         28,40,40,14,28,28,14,14,$
         14,28,28,14,14,14,28,40,40,$
         14,28,14,14,0,0,0,$
         20,21,35,35,35,23,$
         37,12,14,40,40,40,40,28,40]
;
;
bigQHtotal=[] & bigQHetotal=[]
littleqHtotal=[] & littleqHetotal=[]
for i=0,ncircle-1 do begin
   x=where(types eq insptype[i])
   index=indexes[x] & index=4*index
   bigQHtotal=[bigQHtotal,QHQHeqHqHe[index]]
   bigQHetotal=[bigQHetotal,QHQHeqHqHe[index+1]]
   littleQHtotal=[littleQHtotal,QHQHeqHqHe[index+2]]
   littleQHetotal=[littleQHetotal,QHQHeqHqHe[index+3]]
;   print,insptype[i],bigQHtotal[n_elements(bigQHtotal)-1]
endfor
;
;
;
;
;
; IDL can't handle numbers this big, so factor out 10^47 and use log
;    properties to calculate the rest
;print,bigQHtotal
addpower=bigQHtotal-47 & addpower=10^addpower
totalQh=47+alog10(total(addpower)) ; log(total number of ionizing photons/s)
;
;
;
;
;
; Calculate ne, same as cgps.pro
; Use optical depth and emission measure relationship:
;    tau = 3.28*10^-7 * (T_e/10^4K)^-1.35 * (nu/GHz)^-2.1 * (EM/pccm^-6)
; The variable avgnecirc, defined above, has the average ne of the
;    sphere (in 2d, a circle) in question
T_e=1e4 ; Typical HII region electron temperature in K
nu=1420e6 ; 1420 MHz frequency
a=3.28e-7 ; constant in optical depth equation
; Define b to be all of the terms multiplying EM in the right hand
;    side of the equation:
b = a * (T_e/(1e4))^(-1.35) * (nu/1e9)^(-2.1)
;
; Calculate tau: 
;      Each region (reg1,reg2,reg3,reg4) is an array of values of T_b.
;      Using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
tau4=avgnecirc/T_e
;
; Now divide tau by b. This will isolate EM 
EM4=tau4/b
;
; Now use the definition of EM to solve for n_e:
;      EM=Integral(n_e^2 ds) = n_e^2 * L,  where L is the path length
;                                           through the nebula 
;
;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
dist=1.37e+03
theta=4.9999994e-03             ; angle of a pixel in degrees
;theta=0.0092409652 ; calulated using ra and dec-- NOT gl,gb
theta=theta/!radeg ; angle in radians
pxsz=dist*tan(theta) ; width of an individual pixel in pc
;
L=pxsz
necont=sqrt(EM4/L) ; value of ne using continuum emission calculation


;
;
;
;
;
; Calculate the electron density assuming a Stromgren sphere
;   with S*=total ionizing flux in the region
c1=(3./(4.*!pi))^(1./2.) ; (3/4pi)^1/2
n=10.^(totalQh/2.) ; S*^1/2
r=(radius*3.085677e18)^(-3./2.) ; R^-3/2
c2=(1e-13)^(-1./2.) ; alpha^-1/2
nehii=c1*c2*n*r ; electron density assuming HII region
; Print the value if keyword is passed
if keyword_set(elden) then begin
   fmt1='(a38,2x,f6.1,1x,a5,1x,a27)'
   fmt2='(a38,2x,f6.1,1x,a5,1x,a37)'
   print,"The electron density in the region is",nehii,"cm^-3",$
         "assuming a Stromgren sphere",format=fmt1
   print,"The electron density in the region is",necont,"cm^-3",$
         "with the emission measure calculation",format=fmt2
endif
;
;
;
;
;
; Read and plot WISE HII regions on contour
if keyword_set(whii) and keyword_set(contour) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   syms, 1, 1, 1
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
   oplot, glong, glat, psym=8, color=!blue
endif
;
;
;
;
;
if keyword_set(circle) and keyword_set(contour) then begin
   ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   tvcircle,theta/2.0,centercoord[0],centercoord[1],!green,/data,thick=8
endif
;
;
;
;
;
; Draw 50 pc par if keyword is passed
if keyword_set(bar) then begin
;   dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012))
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,80.25,.25,theta,'50 pc',charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
;
;
;
;
;
if keyword_set(legend) and keyword_set(contour) then begin
   color=!black
   if keyword_set(ps) then color=!gray
   syms,1,1,1
   v=textoidl('V_{LSR}')
   known='Stars with known '+v
   unknown='Stars without known '+v
   wise='WISE HII Regions'
   al_legend,[known,unknown,wise],colors=[!yellow,!red,!blue,!white],psym=[8,8,8],$
             /left_legend,/bottom,background_color=color,charsize=1.5
endif
;
;
;
;
;
if ~keyword_set(contour) then begin
   fname='/home/danryb/Cygnus/data/nevr.dat' & data=' ' 
   read_table, fname, data=data, /silent
   radii=data.diameter/2
   n_es=data.n_e*1e3
   nregions=n_elements(radii)
   ;
   syms,1,1,1
   ytitle="ne [cm^-3]" & xtitle="Radius [pc]" & title="ne vs radius"
   charsize=2. & charthick=2.
   xmax=max([radii,radius])*1.2
   xmin=min([radii,radius])*.85
   ymax=max([n_es,nehii,necont])*1.2
   ymin=min([n_es,nehii,necont])*.85
   plot,radii,n_es,xrange=[xmin,xmax],yrange=[ymin,ymax],/xlog,/ylog,$
        title=title,xtitle=xtitle,ytitle=ytitle,charsize=charsize,charthick=charthick,$
        psym=8,/xstyle,/ystyle
   ;
   ; Plot a 10^-3/2, the slope of the line this should be expected to follow
   radii=radii[sort(radii)]
   line=radii^(-3./2.)*150
   oplot,radii,line
   ; Label the line
   proplab=textoidl("\propto 10^{-2/3}")
   ; Find a good place to put the label for the log axes
   exprange=alog10(ymax)-alog10(ymin) & explab=exprange*.04+alog10(ymin) & explab=10^explab 
   ; Slap on the label
   xyouts,1.1,explab,proplab,charsize=1.75   
   ;
   oplot,[radius],[nehii],psym=8,color=!red ; value of ne assuming HII region
   oplot,[radius],[necont],psym=8,color=!blue ; value of ne using continuum emission calculation
   ;
   color = !black
   if keyword_set(ps) then color=!gray
   mh_hii="HII regions 2003 survey"
   nehiilab="Cyg OB2, assuming HII region"
   necontlab="Cyg OB2, continuum emission"
   colors=[!white,!red,!blue]
   if keyword_set(ps) then colors=[!black,!red,!blue]
   al_legend,[mh_hii,nehiilab,necontlab],colors=colors,psym=[8,8,8],$
             /left_legend,/bottom,background_color=color,charsize=1.5
endif
;
;
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
