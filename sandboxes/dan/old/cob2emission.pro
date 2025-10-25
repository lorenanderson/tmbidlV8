pro cob2emission,whii=whii,av=av,cgps=cgps,bar=bar,circle=circle,$
                 radius=radius,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
                 elden=elden,legend=legend,zoom=zoom,mass=mass,wbox=wbox,$
                 nstars=nstars,labs=labs,help=help,ps=ps
;+
; NAME: COB2EMISSION
;       
;              =======================================================
;              Syntax:cob2emission,whii=whii,av=av,cgps=cgps,bar=bar,$
;                       circle=circlexmin=xmin,xmax=xmax,ymin=ymin,$
;                        ymax=ymax,av=av,mass=mass,nstars=nstars,$
;                        labs=labs,help=help,ps=ps
;              =======================================================
;
;   cob2emission plot the center of Cyg OB2 in H2 and continuum emission  
;   ------------
;         
;
;
;   KEYWORDS:  whii - plot WISE HII regions, not stars
;                av - plot extinction, Av, instead of colden  
;              cgps - plot emission contours from CGPS
;              bar  - draw a 50pc scale bar
;            circle - draw a circle around the cavity in emission
;            nstars - print out the number of stars in the circle  
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;             elden - print the electron density, assuming sphere 
;            legend - draw a legend
;              mass - print out the calculated mass
;              wbox - draw the box used in Wright et al 2015 to define CygOB2  
;              labs - include labels on cgps contours
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 12 July 2016 drr
;      13 July 2016 drr added keywords hi, h2, and whii
;      10 July 2017 drr fixed pixel size for LAB HI; added box1 & box2
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'cob2emission' & return & endif 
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
contour,Np,plotgl,plotgb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
        yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
        charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
;
;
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
l4idx=where(l4 lt xmax and l4 gt xmin) & b4idx=where(b4 lt ymax and b4 gt ymin)
l4=l4[l4idx] & b4=b4[b4idx]
reg4=reg4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
; Plot 1420MHz continuum contours with cgps keyword
if keyword_set(cgps) then begin   
   ;c_levels=findgen(75)*13.5+5
   lo=min(reg4) & hi=max(reg4)
   ;lo=min([min(reg1),min(reg2),min(reg3),min(reg4)])
   ;hi=max([max(reg1),max(reg2),max(reg3),max(reg4)])
   n_levels=70
   if keyword_set(zoom) then n_levels=35
   c_levels=findgen(n_levels)*1.1*(hi-lo)/(n_levels-1)+.9*lo
   ;c_levels=findgen(n_levels)/(n_levels-1)*1.05*(hi-lo)/n_levels+lo
 ;  highest=alog10(hi) & lowest=alog10(lo) & n_levels=15
 ;  c_levels=10^((findgen(n_levels)+lowest)*(highest-lowest)/(n_levels))
   c_thick=c_levels/n_levels
   c_labels=fltarr(lines)
   if keyword_set(labs) then c_labels=c_labels+1
   contour,reg4,l4,b4,levels=c_levels,/overplot,c_thick=c_thick,$
           color=!red,c_labels=c_labels
   label='CGPS Radio Continuum Emission'
   ;contour,reg1,l1,b1,levels=c_levels,/overplot,color=!red
   ;contour,reg2,l2,b2,levels=c_levels,/overplot,color=!red
   ;contour,reg3,l3,b3,levels=c_levels,/overplot,color=!red
endif
;
;
;
;
;
; Read and plot stars from Wright et al 2015 in MT91
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
masses=data.mass
; Several stars don't have known masses
masses=masses[where(masses gt 0)]
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
oplot,glongw,glatw,psym=8,color=!yellow
;
;
;
;
;
; Determine which stars are in the circle
centerl=80.15 & centerb=1.05
dr=sqrt((glongw-centerl)^2+(glatw-centerb)^2)
if ~keyword_set(radius) then radius=12.
;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
;print,theta
incircle=where(dr lt theta/2.)
ncircle=n_elements(incircle)
insptype=sptype[incircle]
inmasses=masses[incircle]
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
;    Also, Properties of Wolf-Rayet Stars (ARAA) by Paul A. Crowther
QHQHeqHqHe=[$
           ;V
           49.87, 49.29,  24.84,   24.26,$ ;O3V
           49.68, 49.06,  24.72,   24.09,$ ;O4V
           49.59, 48.94,  24.66,   24.01,$ ;O4.5V
           49.49, 48.83,  24.59,   23.93,$ ;O5V
           49.39, 48.70,  24.52,   23.83,$ ;O5.5V
           49.29, 48.56,  24.45,   23.72,$ ;O6V
           49.18, 48.46,  24.37,   23.65,$ ;O6.5V
           49.06, 48.32,  24.28,   23.53,$ ;O7V
           48.92, 48.11,  24.17,   23.36,$ ;O7.5V
           48.75, 47.86,  24.03,   23.14,$ ;O8V
           48.61, 47.55,  23.92,   22.85,$ ;O8.5V
           48.47, 47.17,  23.80,   22.50,$ ;O9V
           48.26, 46.63,  23.62,   21.99,$ ;O9.5V
           48.02, 45.82,  23.40,   21.20,$ ;B0V
           47.71, 45.36,  23.12,   20.77,$ ;B0.5V
           ;III
           49.98, 49.42,  24.83,   24.27,$ ;O3III
           49.86, 49.23,  24.71,   24.08,$ ;O4III
           49.78, 49.11,  24.64,   23.97,$ ;O4.5III
           49.72, 49.01,  24.58,   23.88,$ ;O5III
           49.64, 48.90,  24.51,   23.77,$ ;O5.5III
           49.56, 48.81,  24.43,   23.69,$ ;O6III
           49.46, 48.64,  24.33,   23.52,$ ;O6.5III
           49.36, 48.50,  24.24,   23.38,$ ;O7III
           49.12, 48.09,  24.00,   22.98,$ ;O8III
           49.01, 47.87,  23.89,   22.75,$ ;O8.5III
           48.86, 47.47,  23.74,   22.35,$ ;O9III
           48.67, 46.81,  23.55,   21.69,$ ;O9.5III
           48.39, 46.24,  23.27,   21.12,$ ;B0III
           48.06, 45.66,  22.93,   20.54,$ ;B0.5III
           ;I
           50.10, 49.53,  24.82,   24.25,$ ;O3I
           50.02, 49.34,  24.70,   24.02,$ ;O4I
           49.98, 49.29,  24.63,   23.94,$ ;O4.5I
           49.93, 49.17,  24.56,   23.80,$ ;O5I
           49.87, 49.06,  24.48,   23.67,$ ;O5.5I
           49.82, 48.98,  24.41,   23.57,$ ;O6I
           49.75, 48.86,  24.31,   23.42,$ ;O6.5I
           49.57, 48.56,  24.08,   23.08,$ ;O7.5I
           49.50, 48.42,  23.99,   22.91,$ ;O8I
           49.37, 48.14,  23.84,   22.60,$ ;O8.5I
           49.24, 47.73,  23.68,   22.17,$ ;O9I
           49.04, 46.94,  23.44,   21.35,$ ;O9.5I
           ;Wolf-Rayet Stars
           49.40, -999,   -999,    -999, $ ;WN7
           49.40, -999,   -999.    -999, $ ;WC4
           48.90, -999,   -999,    -999, $ ;WC6

           ;Binary companions
           50.16, -999,   -999,    -999, $ ;O3If+06V
           50.20, -999,   -999,    -999, $ ;O5I+O3.5III           
           50.04, -999,   -999,    -999, $ ;O6I+O5.5III
           49.16, -999,   -999,    -999, $ ;O7V+O9V
           48.46, -999,   -999,    -999, $ ;O9.5+B0V
           49.56, -999,   -999,    -999, $ ;WN7+O7V
           49.32, -999,   -999,    -999, $ ;WC6+O8III
           49.43, -999,   -999,    -999, $ ;O6IV+O9III
           50.03, -999,   -999,    -999, $ ;O7I+O6I+O9V
           49.74, -999,   -999,    -999, $ ;O7I+O9I
           49.42, -999,   -999,    -999, $ ;O9III+O8III

           ;Later B stars
           0,        0,      0,       0]   


;
;
;
;
;
;
; Now create an array that stores the indeces of the QHQHeqHqHe
;  values for each star in types
indexes=[44,29,18,45,32,4,$
         5,46,21,7,47,22,8,$
         22,9,10,38,11,11,11,25,$
         39,12,48,40,13,13,13,$
         27,40,14,14,14,14,14,$
         28,40,40,14,28,28,14,14,$
         14,28,28,14,14,14,28,40,40,$
         55,55,55,55,42,49,50,$
         51,21,52,35,53,54,$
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
;
T_e=1e4 ; Typical HII region electron temperature in K
nu=1420e6 ; 1420 MHz frequency
a=3.28e-7 ; constant in optical depth equation
; Define b to be all of the terms multiplying EM in the right hand
;    side of the equation:
b = a * (T_e/(1e4))^(-1.35) * (nu/1e9)^(-2.1)
;
; Calculate tau: 
;      Each region (reg1,reg2,reg3,reg4) is an array of values of T_b.
;      First, make sure all of the values are numbers
nan4=where(~finite(reg4)) & reg4[nan4]=0
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
tau4=reg4/T_e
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
n_e4=sqrt(EM4/L)
;
;
mx=max(n_e4)
;mn=min(all[where(n_e gt 0)])
;
;
;
;
;
if keyword_set(wbox) then begin
   centerra=ten(20,33,16) & centerdec=ten(41,18,45)
   blra=centerra-0.5*1./15. & brra=centerra+0.5*1./15.
   tlra=centerra-0.5*1./15. & trra=centerra+0.5*1./15.
   bldec=centerdec-0.5 & brdec=centerdec-0.5
   tldec=centerdec+0.5 & trdec=centerdec+0.5
   boxras=[blra,brra,trra,tlra,blra]
   boxdecs=[bldec,brdec,trdec,tldec,bldec]
   glactc,boxras,boxdecs,2000,boxgls,boxgbs,1
   for i=0,3 do begin
      plots,boxgls[i],boxgbs[i] & plots,boxgls[i+1],boxgbs[i+1],/continue,color=!magenta,thick=5
   endfor
endif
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
n_e=c1*c2*n*r
; Print, if keyword is passed
if keyword_set(elden) then begin
   fmt='(a38,2x,f6.1,1x,a5)'
   print,"The electron density in the region is",n_e,"cm^-3",format=fmt
endif
;
;
;
if keyword_set(mass) then begin
   stellarmass=total(masses)
   pc=3.085677e18 ; parsecs to cm
   r=radius*pc ; convert radius to cm
   c=4.*!pi/3. ; constant
   me=9.11e-28 ; mass of electron, in grams
   m_g=2*c*r*me*r*r*n_e ; M=ne*V use the r*me*r*r to avoid too many decimal places for IDL
   msun=1.99e33 & m_msun=m_g/msun
   fmt='(a44,2x,e10.4,1x,a2)'
   print,"The proton + electron mass of the region is ",m_g,"g",format=fmt
   fmt='(a44,2x,f4.1,1x,a5)'
   print,"The proton + electron mass of the region is ",m_msun,"M_Sun",format=fmt
   fmt='(a34,2x,f6.1,1x,a5)'
   print,"The stellar mass of the region is ",stellarmass,"M_Sun",format=fmt
endif 
;
;
;
;
;
; Read and plot WISE HII regions on contour
if keyword_set(whii) then begin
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
if keyword_set(circle) then begin 
  ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
  dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
  tvcircle,theta/2.0,80.15,1.05,!green,/data,thick=8
  fmt='(a9,1x,i3,1x,a19)'
  print,"There are",ncircle,"stars in the circle",format=fmt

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
if keyword_set(legend) then begin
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
;; Make a scale bar by creating a contour of levels and plotting it
;; atop the existing contour
;scl=make_array(2,lines)
;; Find the highest index, hst, in levels in the displayed contour (since there is a
;; buffer of a few levels between the max value and the max of levels)
;hst=max(where(abs(levels-mx) eq min(abs(levels-mx))))
;; Start at index 1 because levels starts 1 level below the min value on the contour
;if keyword_set(av) then begin
;   for i=0,lines-1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
;   endif
;if ~keyword_set(av) then begin
;   for i=1,hst+1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
;endif
;lab=textoidl('N_{p} [cm^{-2}]')
;if keyword_set(av) then lab=textoidl('A_{V}')
;;
;; Plot the scale bar
;; First adjust the position of the bar based on the x and y ranges
;p1=.935
;if abs(abs(xmax-xmin)-abs(ymax-ymin)) lt 1e-3 then begin & p1=.7 & endif
;if abs(abs(abs(xmax-xmin)/abs(ymax-ymin))-(4./3.)) lt 1e-3 then begin
;   p1=.865
;endif
;if abs(abs(abs(xmax-xmin)/abs(ymax-ymin))-(2./3.)) lt 1e-3 then begin
;   p1=.525
;endif
;;
;position = [p1,.15,p1+.025,.79]
;contour,scl,findgen(2),levels,/noerase,title='',xtitle='',ytitle='',$
;        position=position,c_colors=colors,levels=levels,xticks=1,$
;        xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle,$
;        yticks=4,yrange=[mn,mx],ytickv=ticks
;;
;;
;; Write label for scale bar
;xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
;       /normal,orientation=270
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
