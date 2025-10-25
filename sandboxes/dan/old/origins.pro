pro origins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minne=minne,minnp=minnp,bar=bar,$
            cygx=cygx,extend=extend,x=x,noco=noco,nocgps=nocgps,$
            rings=rings,runaway=runaway,stats=stats,$
            agemin=agemin,agemax=agemax,help=help,ps=ps
;+
; NAME: ORIGINS
;       
;        =========================================================
;        Syntax:origins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;            dense=dense,minne=minne,minnp=minnp,bar=bar,$
;            cygx=cygx,extend=extend,x=x,noco=noco,nocgps=nocgps,$
;            rings=rings,runaway=runaway,stats=stats,$
;            agemin=agemin,agemax=agemax, help=help,ps=ps
;        =========================================================
;
;   origins - plot where the stars with proper motions in Cyg OB2
;   -------   originate from
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              noco - don't draw contours for CO (H2) emission
;            nocgps - don't draw continuum emission contours
;             dense - plot only the stars coming from the densest ne
;                       regions in the CGPS
;             minne - minimum electron density to qualify a regions as high
;                       density. The default is 200 cm^-3. Must be used
;                       with dense keyword
;             minnp - minimum column density to qualify a regions as high
;                       density. The default is 2e20 cm^-3. Must be used
;                       with dense keyword
;              cygx - plot the region of the entire Cygnus X complex
;            extend - draw star paths that are outside of the plotted
;                     area, up to the border
;           runaway - draw runaway lines and origins in blue  
;               bar - draw a 100 pc scale bar
;                 x - draw an X to indicate origins
;            agemin - set a minimum age for the stars to be plotted 
;            agemax - set a maximum age for the stars to be plotted
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'origins' & return & endif 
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
;
; Read and plot stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91pm=data.idmt91
npm=n_elements(mt91pm)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
pmra = data.pmra & pmdec = data.pmdec
e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1
;
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
age = data.age
mass = data.mass
sptype = data.sptype
;
overlap=fltarr(npm) ; An array that will indicate stars are in both data sets
for i=0,npm-1 do begin ; Kiminki data
    num=mt91pm[i]
    for j=0,nw-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
       if mt91w[j] eq num then overlap[i]=j
;       if mt91w[j] eq num then begin
;          fmt='(i3,1x,i3,1x,a10,1x,f6.3,1x,f6.3,1x,f6.3,1x,f6.3)'
;          print,num,mt91w[j],sptype[j],age[j],mass[j],pmra[i],pmdec[i],format=fmt
;       endif
   endfor
endfor
;



mt91w=mt91w[overlap]
age=age[overlap]
mass=mass[overlap]
sptype=sptype[overlap]

;
;
;
Myr=1.0e+6
yr2sec=31557600.
pm2v=6.49445
pc2km=3.085677e13
;dist_trav=sqrt(pmra^2+pmdec^2)*age*1e6*31557600.*6.49445/3.085677e13
dist_trav=sqrt(pmra^2+pmdec^2)*age*Myr*yr2sec*pm2v/pc2km
;
;theta_subt=dist_trav/1.33e3
theta_subt=dist_trav/1.37e3
;
;print,avg(theta_subt*!radeg)
;print,stddev(theta_subt*!radeg)
;
;
;
plotmt91=mt91pm
plotgl=glongpropmo & plotgb=glatpropmo
plotpmra=pmra & plotpmdec=pmdec
deltadec=pmdec/3600.
deltadec=deltadec*1e3*age
;
; Convert to radians
dec=dec/!radeg
deltadec=deltadec/!radeg
ra=ra*15/!radeg
; Calculate new declination
newdec=dec-deltadec
; Use law of cosines identity to find deltara
;  and calculate new ra
;
deltara=fltarr(n_elements(theta_subt))
newra=fltarr(n_elements(theta_subt))
;
nans=[]
for i=0,n_elements(theta_subt)-1 do begin
   if theta_subt[i] eq 0 then begin
      deltara[i]=0
      newra[i]=ra[i]
   endif else begin
      deltara[i]=acos((cos(theta_subt[i])-sin(dec[i])*sin(newdec[i]))/$
                      (cos(dec[i])*cos(newdec[i])))
      ;if ~finite(deltara[i]) then print,theta_subt[i]*!radeg,$;cos(theta_subt[i]),$
      ;                                  sin(dec[i])*sin(newdec[i]),$
      ;                                  cos(dec[i]),cos(newdec[i]),$
      ;                                  (cos(theta_subt[i])-$
      ;                                   sin(dec[i])*sin(newdec[i]))/$
      ;                (cos(dec[i])*cos(newdec[i])),mt91pm[i]
      if ~finite(deltara[i]) then begin
         theta_short=dist_trav[i]/1.33e3
         deltara[i]=acos((cos(theta_short)-sin(dec[i])*sin(newdec[i]))/$
                         (cos(dec[i])*cos(newdec[i])))
         nans=[nans,i]
      endif
      newra[i]=ra[i]-(pmra[i]/abs(pmra[i]))*deltara[i]
   endelse
endfor
;
; Convert back to degrees
dec=dec*!radeg
newdec=newdec*!radeg
ra=ra*!radeg/15.
newra=newra*!radeg/15.
; Convert to gl and gb
glactc,newra,dec,2000,plotglnewra,plotgbnewra,1
glactc,ra,newdec,2000,plotglnewdec,plotgbnewdec,1
glactc,newra,newdec,2000,glorigins,gborigins,1
;
for i=0,n_elements(nans)-1 do begin
   deltab=gborigins[i]-plotgb[i]
   deltal=glorigins[i]-plotgl[i]
   gborigins[i]=plotgb[i]+deltab*1.37/1.33
   glorigins[i]=plotgl[i]+deltal*1.37/1.33
endfor
;
;
;for i=0,n_elements(glorigins)-1 do begin
;   if theta_subt[i] gt 1e-6 then begin
;      print,$
;         (sqrt((glorigins[i]-plotgl[i])^2+$
;              (gborigins[i]-plotgb[i])^2)/$
;         theta_subt[i])/!radeg
;   endif
;endfor
;
;

;for i=0,npm-1 do begin
;   fmt='(i4,1x,f7.3,1x,f7.3,1x,f8.3,1x,f7.3,1x,f7.3,1x,f8.3,1x,f5.2,1x,f8.3,f7.3,1x,f7.3,1x,f7.3,1x,f7.3,1x,f7.3)'
;   print,plotmt91[i],plotpmra[i],plotpmdec[i],$
;         sqrt(plotpmra[i]^2+plotpmdec[i]^2),$
;         plotpmra[i]*6.49445,plotpmdec[i]*6.49445,$
;         sqrt(plotpmra[i]^2+plotpmdec[i]^2)*6.49445,$
;         age[i],$
;         dist_trav[i],theta_subt[i]*!radeg,$
;         plotgl[i],plotgb[i],$
;         glorigins[i],gborigins[i],format=fmt
;endfor

;
;
;
syms,1,0,1
;
; Set l and b ranges
;xmin=79.5 & xmax=81 & ymin=0 & ymax=1.5
if ~keyword_set(xmin) then xmin=79.0
if ~keyword_set(xmax) then xmax=82.0
if ~keyword_set(ymin) then ymin=-0.5
if ~keyword_set(ymax) then ymax=2.0
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750 & ymin=-4 & ymax=5
endif
plot,plotgl,plotgb,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
     title="",xtitle="Galactic Latitude",$
     ytitle="Galactic Longitude",charsize=2,charthick=2,psym=8,/xstyle,/ystyle
;
;
;
;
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
mn=min(Np) & mx=max(Np) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
;
colors=findgen(lines)*2.45 
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title = 'Emission in Cyg OB2'
;
if ~keyword_set(noco) then begin
   contour,Np,gl,gb,levels=levels,/overplot,/fill,c_colors=colors
endif
;
;
;
;
; Read in and plot (as contours) CGPS continuum emission data
file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
file5= '/data/dan/CGPS_ML1_1420_MHz_I_image.fits'
file6= '/data/dan/CGPS_ML2_1420_MHz_I_image.fits'
file7= '/data/dan/CGPS_MM1_1420_MHz_I_image.fits'
file8= '/data/dan/CGPS_MM2_1420_MHz_I_image.fits'
file9= '/data/dan/CGPS_MP1_1420_MHz_I_image.fits'
file10='/data/dan/CGPS_MP2_1420_MHz_I_image.fits'
reg1 = mrdfits(file1,0,hdr,status=status,/silent)
reg2 = mrdfits(file2,0,hdr,status=status,/silent)
reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
reg5 = mrdfits(file5,0,hdr,status=status,/silent)
reg6 = mrdfits(file6,0,hdr,status=status,/silent)
reg7 = mrdfits(file7,0,hdr,status=status,/silent)
reg8 = mrdfits(file8,0,hdr,status=status,/silent)
reg9 = mrdfits(file9,0,hdr,status=status,/silent)
reg10 = mrdfits(file10,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
l1=def_l+7.675e+01 & b1=def_b + 3.000
l2=def_l+7.675e+01 & b2=def_b - 1.000
l3=def_l+8.075e+01 & b3=def_b + 3.00
l4=def_l+8.075e+01 & b4=def_b - 1.000
l5=def_l+8.875e+01 & b5=def_b - 1.000
l6=def_l+8.875e+01 & b6=def_b + 3.000
l7=def_l+8.475e+01 & b7=def_b - 1.000
l8=def_l+8.475e+01 & b8=def_b + 3.000
l9=def_l+7.275e+01 & b9=def_b - 1.000
l10=def_l+7.275e+01 & b10=def_b + 3.000
;
;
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
nan1=where(~finite(reg1)) & reg1[nan1]=0
nan2=where(~finite(reg2)) & reg2[nan2]=0
nan3=where(~finite(reg3)) & reg3[nan3]=0
nan4=where(~finite(reg4)) & reg4[nan4]=0
nan5=where(~finite(reg5)) & reg5[nan5]=0
nan6=where(~finite(reg6)) & reg6[nan6]=0
nan7=where(~finite(reg7)) & reg7[nan7]=0
nan8=where(~finite(reg8)) & reg8[nan8]=0
nan9=where(~finite(reg9)) & reg9[nan9]=0
nan10=where(~finite(reg10)) & reg10[nan10]=0
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
tau1=reg1/T_e
tau2=reg2/T_e
tau3=reg3/T_e
tau4=reg4/T_e
tau5=reg5/T_e
tau6=reg6/T_e
tau7=reg7/T_e
tau8=reg8/T_e
tau9=reg9/T_e
tau10=reg10/T_e
;
; Now divide tau by b. This will isolate EM 
EM1=tau1/b
EM2=tau2/b
EM3=tau3/b
EM4=tau4/b
EM5=tau5/b
EM6=tau6/b
EM7=tau7/b
EM8=tau8/b
EM9=tau9/b
EM10=tau10/b
;
allEM=[EM1,EM2,EM3,EM4,EM5,EM6,EM7,EM8,EM9,EM10]
;print,max(allEM)
;print,avg(allEM[where(allEM gt 0)])
;
; Now use the definition of EM to solve for n_e:
;      EM=Integral(n_e^2 ds) = n_e^2 * L,  where L is the path length
;                                           through the nebula 
;
;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
dist=1.37e+03
;theta=4.9999994e-03 ; angle of a pixel in degrees
theta=0.0092409652 ; calulated using ra and dec-- NOT gl,gb
theta=theta/!radeg ; angle in radians
pxsz=dist*tan(theta) ; width of an individual pixel in pc
;
L=pxsz
n_e1=sqrt(EM1/L)
n_e2=sqrt(EM2/L)
n_e3=sqrt(EM3/L)
n_e4=sqrt(EM4/L)
n_e5=sqrt(EM5/L)
n_e6=sqrt(EM6/L)
n_e7=sqrt(EM7/L)
n_e8=sqrt(EM8/L)
n_e9=sqrt(EM9/L)
n_e10=sqrt(EM10/L)
;
;
all=[n_e1,n_e2,n_e3,n_e4,n_e5,n_e6,n_e7,n_e8,n_e9,n_e10]
mx=max(all)
mn=min(all[where(all gt 0)])
em_levels=findgen(50)*max(all)/50+mn
;
;if Keyword_Set(log) then begin & em_levels=10^(findgen(50)/49.*3.36)+ 155.5 & endif
if Keyword_Set(log) then begin & em_levels=10^(findgen(50)/49.*alog10(mx)) + mn & endif
em_colors=findgen(50)*5
;
;
;   
;
; Take care of longitude (x) and latitude (y) ranges and titles

xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
; Plot n_e
if ~keyword_set(nocgps) then begin
   contour,n_e1,l1,b1,levels=em_levels,/overplot,c_colors=!red
   contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=!red
   contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=!red
   contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=!red
   contour,n_e5,l5,b5,levels=em_levels,/overplot,c_colors=!red
   contour,n_e6,l6,b6,levels=em_levels,/overplot,c_colors=!red
   contour,n_e7,l7,b7,levels=em_levels,/overplot,c_colors=!red
   contour,n_e8,l8,b8,levels=em_levels,/overplot,c_colors=!red
   contour,n_e9,l9,b9,levels=em_levels,/overplot,c_colors=!red
   contour,n_e10,l10,b10,levels=em_levels,/overplot,c_colors=!red
endif
;
;
; Fix axes
axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
;
;
;
;
;
scale=1
;
; Plot lines showing the velocity across the sky, vra+vdec
count=0 ; to keep track of how many stars aren't on the plot
totaldensecount=0 ; to keep track of how many stars are on the plot with dense keyword
threshhold_ne=0                                ;\ 
if keyword_set(minne) then threshhold_ne=minne ; \-> used to set minimum density
threshhold_np=0                                ;\ 
if keyword_set(minnp) then threshhold_np=minnp ; \-> used to set minimum density
;
;
;
for i=0,npm -1 do begin
   newlpt=glorigins[i]
   newbpt=gborigins[i]
   ;print,newlpt,newbpt
   vskycolor=!green
   if ((plotmt91[i] eq 573 or plotmt91[i] eq 473 or plotmt91[i] eq 457 or $
        plotmt91[i] eq 429 or plotmt91[i] eq 485 or plotmt91[i] eq 492) and $
       keyword_set(runaway)) then begin
      vskycolor=!blue
   endif
   case keyword_set(dense) of
      0: begin
         if (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax) then begin
            plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
            if keyword_set(x) then begin
               origincolor=!white
               if ((plotmt91[i] eq 573 or plotmt91[i] eq 473 or plotmt91[i] eq 457 or $
                    plotmt91[i] eq 429 or plotmt91[i] eq 485 or plotmt91[i] eq 492) and $
                   keyword_set(runaway)) then begin
                  origincolor=!blue
               endif
               oplot,[newlpt],[newbpt],psym=7,symsize=2,thick=4,color=origincolor
            endif
         endif else begin
            if keyword_set(extend) then begin
               point1=[plotgl[i],newlpt] & point2=[plotgb[i],newbpt]
               oplot,point1,point2,color=vskycolor
;               oplot,point1,point2,color=!magenta
            endif
            count=count+1
         endelse
      end
      1: begin
         cgpsdensecount=0
         codensecount=0
         near_ne_avg=0
         nearlmax=newlpt + 0.2 & nearlmin=newlpt - 0.2
         nearbmax=newbpt + 0.2 & nearbmin=newbpt -0.2
         l1idx=where(l1 lt nearlmax and l1 gt nearlmin)
         b1idx=where(b1 lt nearbmax and b1 gt nearbmin)
         l1near=l1[l1idx] & b1near=b1[b1idx]
         n_e1near=n_e1[min(l1idx):max(l1idx),min(b1idx):max(b1idx)]
         if (n_elements(l1near) gt 1 and n_elements(b1near) gt 1) then begin
         ;contour,n_e1near,l1near,b1near,levels=em_levels,/overplot,c_colors=!red
            cgpsdensecount=cgpsdensecount+1
            near_ne_avg=near_ne_avg+avg(n_e1near)
         endif
         ;
         l2idx=where(l2 lt nearlmax and l2 gt nearlmin)
         b2idx=where(b2 lt nearbmax and b2 gt nearbmin)
         l2near=l2[l2idx] & b2near=b2[b2idx]
         n_e2near=n_e2[min(l2idx):max(l2idx),min(b2idx):max(b2idx)]
         if (n_elements(l2near) gt 1 and n_elements(b2near) gt 1) then begin
         ;contour,n_e2near,l2near,b2near,levels=em_levels,/overplot,c_colors=!red
            cgpsdensecount=cgpsdensecount+1
            near_ne_avg=near_ne_avg/cgpsdensecount+avg(n_e2near)/cgpsdensecount
         endif
         ;
         l3idx=where(l3 lt nearlmax and l3 gt nearlmin)
         b3idx=where(b3 lt nearbmax and b3 gt nearbmin)
         l3near=l3[l3idx] & b3near=b3[b3idx]
         n_e3near=n_e3[min(l3idx):max(l3idx),min(b3idx):max(b3idx)]
         if (n_elements(l3near) gt 1 and n_elements(b3near) gt 1) then begin
         ;contour,n_e3near,l3near,b3near,levels=em_levels,/overplot,c_colors=!red
            cgpsdensecount=cgpsdensecount+1
            near_ne_avg=near_ne_avg/cgpsdensecount+avg(n_e3near)/cgpsdensecount
         endif
         ;
         l4idx=where(l4 lt nearlmax and l4 gt nearlmin)
         b4idx=where(b4 lt nearbmax and b4 gt nearbmin)
         l4near=l4[l4idx] & b4near=b4[b4idx]
         n_e4near=n_e4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
         if (n_elements(l4near) gt 1 and n_elements(b4near) gt 1) then begin
         ;contour,n_e4near,l4near,b4near,levels=em_levels,/overplot,c_colors=!red
            cgpsdensecount=cgpsdensecount+1
            near_ne_avg=near_ne_avg/cgpsdensecount+avg(n_e4near)/cgpsdensecount
         endif
         ;
         lidx=where(gl lt nearlmax and gl gt nearlmin)
         bidx=where(gb lt nearbmax and gb gt nearbmin)
         glnear=gl[lidx] & gbnear=gb[bidx]
         Npnear=Np[min(lidx):max(lidx),min(bidx):max(bidx)]
         if (n_elements(glnear) gt 1 and n_elements(gbnear) gt 1) then begin
            codensecount=1
            near_np_avg=avg(Npnear)
         endif
         ;  
         if (cgpsdensecount gt 0 and codensecount gt 0 and $
             (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax))$
         then begin
            if (near_ne_avg gt threshhold_ne and near_np_avg gt threshhold_np) then begin
               totaldensecount=totaldensecount+1
               plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
            endif
         endif else begin
            count=count+1
         endelse
      end
   endcase
endfor
;
if count gt 0 then begin
   fmt='(a9,1x,i3,1x,a27)'
   print,"There are",count,"stars out of the plot range",format=fmt
endif   
;
if keyword_set(dense) then begin
   fmt='(a9,1x,i3,1x,a44,1x,i4,1x,a12,1x,e8.2,1x,a5)'
   print,"There are",totaldensecount,$
         "stars originating from regions with n_e over",$
         threshhold_ne,"cm^-3 and Np over",threshhold_np,$
         "cm^-2",format=fmt
endif   
;
;
;
;
; Draw 50 pc par if keyword is passed
if keyword_set(bar) then begin
   ;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   pcs = 100                    ; size of bar in pc
   theta=atan(pcs/dist) ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,80.25,.25,theta,'100 pc',charsize=1.5,charthick=3.0,thick=3.0,color=!white
   euler,80.25,.25,racenter,deccenter,2
   deccirc=deccenter+theta
   euler,racenter,deccirc,glcirc,gbcirc,1
   ;print,sqrt((glcirc-80.25)^2+(gbcirc-.25)^2)
   ;print,theta 
endif
;
;
;
if keyword_set(rings) then begin 
   vmean=16.9603171 ; avg 2D velocity -- use vstats.pro 
   ages=findgen(5)*2+2 & agess=ages*1e6*31557600. ; convert time to seconds
   radii=vmean*agess/3.08567758149137e13          ; convert to pc
   ringcolor=!green
   ;dist=1.33e+03 & thetas=atan(radii/dist) & thetas=thetas*!radeg
   dist=1.37e+03 & thetas=atan(radii/dist) & thetas=thetas*!radeg
   for i=0,4 do begin
      tvcircle,thetas[i]/2.0,80.15,1.05,!green,/data,thick=8
;      xyouts,80.15,1.05-(thetas[i]/2.0)*1.01,"Myr",color=!black
   endfor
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
