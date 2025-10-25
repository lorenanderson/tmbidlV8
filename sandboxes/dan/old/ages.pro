pro ages,hii=hii,log=log,$
           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
           temp=temp,radius=radius,show=show,$
           sclbar=sclbar,circle=circle,$
           zoom=zoom,center=center,allage=allage,$
           cygcenter=cygcenter,cygx=cygx,$
           minage=minage,maxage=maxage,help=help,ps=ps
;+
; NAME: AGES
;       
;        ===================================================================
;        Syntax:ages,hii=hii,log=log,$
;                    xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                    temp=temp,radius=radius,show=show,$
;                    sclbar=sclbar,circle=circle,$
;                    zoom=zoom,center=center,allage=allage,$
;                    cygcenter=cygcenter,cygx=cygx,$
;                    minage=minage,maxage=maxage,help=help,ps=ps
;        ===================================================================
;
;   ages   plot OB stars in Cyg OB2 according to age
;   ------
;
;
;   KEYWORDS:     hii - plot HII regions  
;                temp - plot brightness temperature instead of column
;                       density
;                 log - plot using logarithmic spacing
;              circle - draw the cavity circle
;
;             nlevels - set number of contours
;                down - draw downhill ticks on contours
;              center - define the (gl,gb) center of the cavity.
;                          Default is (80.15,1.05)
;           cygcenter - define the (gl,gb) center as ~ (80.22,0.78),
;                          the nominal center
;                cygx - plot the region of the entire Cygnus X complex
;              minage - set the minimum age for stars to be plotted
;              maxage - set the maximum age for stars to be plotted
;              allage - plot all stars, colored by age  
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 12 July 2016 drr
;      13 July 2016 drr added keywords hi, h2, and whii
;      10 July 2017 drr added keyword log   
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ages' & return & endif 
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
if ~keyword_set(minage) then minage=0.00
if ~keyword_set(maxage) then maxage=10.00
;
if ~keyword_set(radius) then radius=12.
;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
theta0=theta/2.
;
;   1. Use the relationship on pp138 of Physics of the interstellar medium
;          Mf/Ms=(Rf^3*nf)/(Rs^3)n0)=2Ti/Tn
;
;   2. Use free-free spectral luminosity relationship:
;          http://www.cv.nrao.edu/course/astr534/PDFnewfiles/FreeFreeEmission.pdf
;          (N_Ly/s^-1)=6.3*10^52*(T_e/10^4K)^-0.45*(nu/GHz)^0.1*(L_nu/10^20WHz^-1)
;   3. Use optical depth and emission measure relationship:
;          tau=3.28*10^-7*(T_e/10^4K)^-0.45*(nu/GHz)^-2.1*(EM/pccm^-6)
;
if ~keyword_set(center) then center=[80.15,1.05]
if keyword_set(cygcenter) then center=[80.224456,0.7842234] ; from Wright 2015
; Plot emission contours from CGPS 
;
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
em_levels=findgen(50)*mx/50+mn
;
if Keyword_Set(log) then begin & em_levels=10^(findgen(50)/49.*alog10(mx)) + mn & endif
em_colors=findgen(50)*5
;
;
if keyword_set(temp) then begin
   n_e1=reg1 ; reset to temperature
   n_e2=reg2 ; reset to temperature
   n_e3=reg3 ; reset to temperature
   n_e4=reg4 ; reset to temperature
   n_e5=reg5 ; reset to temperature
   n_e6=reg6 ; reset to temperature
   n_e7=reg7 ; reset to temperature
   n_e8=reg8 ; reset to temperature
   n_e9=reg9 ; reset to temperature
   n_e10=reg10 ; reset to temperature
   if keyword_set(log) then begin & em_levels=10^(findgen(40)/39.*1.602) & endif
   em_levels=findgen(40)+1 ; adjust contour levels for temps 
   em_colors=findgen(40)*6 ; adjust contour colors for temps
   em_colors=reverse(em_colors)
endif
;   
;
; Take care of longitude (x) and latitude (y) ranges and titles
if ~keyword_set(xmin) then xmin=77.000
if ~keyword_set(xmax) then xmax=83.000
if ~keyword_set(ymin) then ymin=-2.000
if ~keyword_set(ymax) then ymax=2.000
if keyword_set(zoom) then begin
   xmin=79.75 & xmax=80.5
   ymin=0.75 & ymax=1.4
endif
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750
   ymin=-4 & ymax=5
endif
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
; Plot n_e
;
;
;

contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
        c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
        /isotropic,/fill,charthick=2.5
contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors,/fill
contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors,/fill
contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors,/fill
if keyword_set(cygx) then begin
   contour,n_e5,l5,b5,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e6,l6,b6,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e7,l7,b7,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e8,l8,b8,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e9,l9,b9,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e10,l10,b10,levels=em_levels,/overplot,c_colors=em_colors,/fill
endif
;
;
;
; Fix axes
axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 8),xtitle='',xthick=2.5,/xstyle
axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 8),xtitle='',xthick=2.5,/xstyle
axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 8),ytitle='',ythick=2.5,/ystyle
axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 8),ytitle='',ythick=2.5,/ystyle
;
;
;
;
if keyword_set(circle) and keyword_set(show) then begin 
   ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
  tvcircle,theta/2.0,center[0],center[1],!green,/data,thick=8
endif
;
;
;
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
age=data.age
ra=tenv(rah,ram,ras) & dec=tenv(decd,decm,decs)
glactc,ra,dec,2000,gl,gb,1
;
if keyword_set(allage) then begin
   age1=where(age le 0.5)
   age2=where(age gt 0.5 and age le 3)
   age3=where(age gt 3 and age le 6)
   age4=where(age gt 6 and age le 9.5)
   age5=where(age gt 9.5)
   gl1=gl[age1] & gb1=gb[age1]
   gl2=gl[age2] & gb2=gb[age2]
   gl3=gl[age3] & gb3=gb[age3]
   gl4=gl[age4] & gb4=gb[age4]
   gl5=gl[age5] & gb5=gb[age5]
   syms,1,1,1
   oplot,gl1,gb1,psym=8,color=!red
   oplot,gl2,gb2,psym=8,color=!yellow
   oplot,gl2,gb2,psym=8,color=!green
   oplot,gl4,gb4,psym=8,color=!blue
   oplot,gl5,gb5,psym=8,color=!purple
endif else begin
   agerange=where(age ge minage and age le maxage)
   glage=gl[agerange] & gbage=gb[agerange]
   syms,1,1,1
   oplot,glage,gbage,psym=8,color=!yellow
   n=n_elements(agerange)
   fmt='(a9,1x,i3,1x,a23,1x,f5.2,1x,a3,1x,f5.2,a3)'
   print,"There are",n,"stars with ages between",minage,$
         "and",maxage,"Myr",format=fmt
endelse
;
; Read and plot WISE HII regions on contour if keyword is passed
if keyword_set(hii) then begin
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
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
