pro necalc,stars=stars,hii=hii,log=log,$
           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
           temp=temp,em=em,radius=radius,show=show,$
           strom=strom,sclbar=sclbar,circle=circle,$
           conly=conly,stats=stats,nlevels=nlevels,$
           down=down,test=test,zoom=zoom,center=center,$
           cygcenter=cygcenter,cygx=cygx,cgps=cgps,$
           file=file,help=help,ps=ps
;+
; NAME: NECALC
;       
;        ===================================================================
;        Syntax:necalc,stars=stars,hii=hii,log=log,$
;             xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;             temp=temp,em=em,radius=radius,show=show,$
;             strom=strom,sclbar=sclbar,circle=circle,$
;             cavity=cavity,stats=stats,center=center,$
;             cygcenter=cygcenter,cgps=cgps,file=file,$
;             help=help,ps=ps
;        ===================================================================
;
;   necalc  calculate electon density in Cyg OB2
;   -------- 
;
;
;   KEYWORDS:   strom - make calculation using S*, assuming Stromgren sphere
;                  em - make calculation using EM, from CGPS data
;               conly - only make calculation inside cavity
;               stats - print out the calculated ne values 
;                show - make the normal contour plot  
;                       ->stars - plot stars on the contour
;                       ->hii - plot HII regions  
;                       ->temp - plot brightness temperature instead of column
;                         density
;                       ->log - plot using logarithmic spacing
;                       ->circle - draw the cavity circle
;                       ->cgps - with /conly, draw the contours for
;                                CGPS
;                       ->zoom - zoom in for a closer view of the cavity
;             nlevels - set number of contours
;                down - draw downhill ticks on contours
;              center - define the (gl,gb) center of the cavity.
;                          Default is (80.15,1.05)
;           cygcenter - define the (gl,gb) center as ~ (80.22,0.78),
;                          the nominal center
;                cygx - plot the region of the entire Cygnus X complex
;                file - print stars in cavity to file  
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
if Keyword_Set(help) then begin & get_help,'necalc' & return & endif 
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
if ~keyword_set(radius) then radius=12.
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
dist=1.37e+03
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
if keyword_set(show) then begin
   contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
           c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
           /isotropic,/fill,charthick=2.5
   contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors,/fill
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
;
;
if keyword_set(em) and ~keyword_set(conly) then begin
   l1idx=where(l1 lt xmax and l1 gt xmin)
   b1idx=where(b1 lt ymax and b1 gt ymin)
   l1=l1[l1idx]
   b1=b1[b1idx]
   n_e1=n_e1[min(l1idx):max(l1idx),min(b1idx):max(b1idx)]
   l2idx=where(l2 lt xmax and l2 gt xmin)
   b2idx=where(b2 lt ymax and b2 gt ymin)
   l2=l2[l2idx] & b2=b2[b2idx]
   n_e2=n_e2[min(l2idx):max(l2idx),min(b2idx):max(b2idx)]
   l3idx=where(l3 lt xmax and l3 gt xmin)
   b3idx=where(b3 lt ymax and b3 gt ymin)
   l3=l3[l3idx]
   b3=b3[b3idx]
   n_e3=n_e3[min(l3idx):max(l3idx),min(b3idx):max(b3idx)]
   l4idx=where(l4 lt xmax and l4 gt xmin)
   b4idx=where(b4 lt ymax and b4 gt ymin)
   l4=l4[l4idx]
   b4=b4[b4idx]
   n_e4=n_e4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
   l5idx=where(l5 lt xmax and l5 gt xmin)
   b5idx=where(b5 lt ymax and b5 gt ymin)
   l5=l5[l5idx]
   b5=b5[b5idx]
   n_e5=n_e5[min(l5idx):max(l5idx),min(b5idx):max(b5idx)]
   l6idx=where(l6 lt xmax and l6 gt xmin)
   b6idx=where(b6 lt ymax and b6 gt ymin)
   l6=l6[l6idx] & b6=b6[b6idx]
   n_e6=n_e6[min(l6idx):max(l6idx),min(b6idx):max(b6idx)]
   l7idx=where(l7 lt xmax and l7 gt xmin)
   b7idx=where(b7 lt ymax and b7 gt ymin)
   l7=l7[l7idx]
   b7=b7[b7idx]
   n_e7=n_e7[min(l7idx):max(l7idx),min(b7idx):max(b7idx)]
   l8idx=where(l8 lt xmax and l8 gt xmin)
   b8idx=where(b8 lt ymax and b8 gt ymin)
   l8=l8[l8idx]
   b8=b8[b8idx]
   n_e8=n_e8[min(l8idx):max(l8idx),min(b8idx):max(b8idx)]
   l9idx=where(l9 lt xmax and l9 gt xmin)
   b9idx=where(b9 lt ymax and b9 gt ymin)
   l9=l9[l9idx]
   b9=b9[b9idx]
   n_e9=n_e9[min(l9idx):max(l9idx),min(b9idx):max(b9idx)]
   l10idx=where(l10 lt xmax and l10 gt xmin)
   b10idx=where(b10 lt ymax and b10 gt ymin)
   l10=l10[l10idx]
   b10=b10[b10idx]
   n_e10=n_e10[min(l10idx):max(l10idx),min(b10idx):max(b10idx)]
   avg_n_es=[]
   if n_elements(l1idx) gt 1 and $
      n_elements(b1idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e1)]
   if n_elements(l2idx) gt 1 and $
      n_elements(b2idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e2)]
   if n_elements(l3idx) gt 1 and $
      n_elements(b3idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e3)]
   if n_elements(l4idx) gt 1 and $
      n_elements(b4idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e4)]
   if n_elements(l5idx) gt 1 and $
      n_elements(b5idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e5)]
   if n_elements(l6idx) gt 1 and $
      n_elements(b6idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e6)]
   if n_elements(l7idx) gt 1 and $
      n_elements(b7idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e7)]
   if n_elements(l8idx) gt 1 and $
      n_elements(b8idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e8)]
   if n_elements(l9idx) gt 1 and $
      n_elements(b9idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e9)]
   if n_elements(l10idx) gt 1 and $
      n_elements(b10idx) gt 1 then avg_n_es=[avg_n_es,avg(n_e10)]
   ;
   emne=avg(avg_n_es)
endif
;
;
;
if keyword_set(em) and keyword_set(conly) then begin
   ; Take a detour to find the density in the circled region
   circxmin=center[0]-theta0 & circxmax=center[0]+theta0
   circymin=center[1]-theta0 & circymax=center[1]+theta0
   l1circidx=where(l1 lt circxmax and l1 gt circxmin)
   b1circidx=where(b1 lt circymax and b1 gt circymin)
   l2circidx=where(l2 lt circxmax and l2 gt circxmin)
   b2circidx=where(b2 lt circymax and b2 gt circymin)
   l3circidx=where(l3 lt circxmax and l3 gt circxmin)
   b3circidx=where(b3 lt circymax and b3 gt circymin)
   l4circidx=where(l4 lt circxmax and l4 gt circxmin)
   b4circidx=where(b4 lt circymax and b4 gt circymin)
   l7circidx=where(l7 lt circxmax and l7 gt circxmin)
   b7circidx=where(b7 lt circymax and b7 gt circymin)
   l8circidx=where(l8 lt circxmax and l8 gt circxmin)
   b8circidx=where(b8 lt circymax and b8 gt circymin)
   ;
   n_e1circ=n_e1[min(l1circidx):max(l1circidx),min(b1circidx):max(b1circidx)]
   l1circ=l1[l1circidx] & b1circ=b1[b1circidx]
   n_e2circ=n_e2[min(l2circidx):max(l2circidx),min(b2circidx):max(b2circidx)]
   l2circ=l2[l2circidx] & b2circ=b2[b2circidx]
   n_e3circ=n_e3[min(l3circidx):max(l3circidx),min(b3circidx):max(b3circidx)]
   l3circ=l3[l3circidx] & b3circ=b3[b3circidx]
   n_e4circ=n_e4[min(l4circidx):max(l4circidx),min(b4circidx):max(b4circidx)]
   l4circ=l4[l4circidx] & b4circ=b4[b4circidx]
   n_e7circ=n_e7[min(l7circidx):max(l7circidx),min(b7circidx):max(b7circidx)]
   l7circ=l7[l7circidx] & b7circ=b7[b7circidx]
   n_e8circ=n_e8[min(l8circidx):max(l8circidx),min(b8circidx):max(b8circidx)]
   l8circ=l8[l8circidx] & b8circ=b8[b8circidx]
   ;
   l1idx=where(l1 lt xmax and l1 gt xmin) & b1idx=where(b1 lt ymax and b1 gt ymin)
   l1=l1[l1idx] & b1=b1[b1idx]
   n_e1=n_e1[min(l1idx):max(l1idx),min(b1idx):max(b1idx)]
   ;
   l2idx=where(l2 lt xmax and l2 gt xmin) & b2idx=where(b2 lt ymax and b2 gt ymin)
   l2=l2[l2idx] & b2=b2[b2idx]
   n_e2=n_e2[min(l2idx):max(l2idx),min(b2idx):max(b2idx)]
   ;
   l3idx=where(l3 lt xmax and l3 gt xmin) & b3idx=where(b3 lt ymax and b3 gt ymin)
   l3=l3[l3idx] & b3=b3[b3idx]
   n_e3=n_e3[min(l3idx):max(l3idx),min(b3idx):max(b3idx)]
   ;
   l4idx=where(l4 lt xmax and l4 gt xmin) & b4idx=where(b4 lt ymax and b4 gt ymin)
   l4=l4[l4idx] & b4=b4[b4idx]
   n_e4=n_e4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
   ;
   l7idx=where(l7 lt xmax and l7 gt xmin) & b7idx=where(b7 lt ymax and b7 gt ymin)
   l7=l7[l7idx] & b7=b7[b7idx]
   n_e7=n_e7[min(l7idx):max(l7idx),min(b7idx):max(b7idx)]
   ;
   l8idx=where(l8 lt xmax and l8 gt xmin) & b8idx=where(b8 lt ymax and b8 gt ymin)
   l8=l8[l8idx] & b8=b8[b8idx]
   n_e8=n_e8[min(l8idx):max(l8idx),min(b8idx):max(b8idx)]
   ;
   lo=min([min(n_e1),min(n_e2),min(n_e3),min(n_e4),min(n_e7),min(n_e8)])
   hi=max([max(n_e1),max(n_e2),max(n_e3),max(n_e4),max(n_e7),max(n_e8)])
   ;
   if keyword_set(nlevels) then n_levels=nlevels
   if ~keyword_set(nlevels) then n_levels=70
   if keyword_set(zoom) then n_levels=35
   c_levels=findgen(n_levels)*1.1*(hi-lo)/(n_levels-1)+.9*lo
   c_thick=c_levels/n_levels
   ;
   ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   tvcircle,theta/2.0,center[0],center[1],!green,/data,thick=8
   ;
   circ1=make_array(n_elements(l1circ),n_elements(b1circ))
   for p=0,n_elements(l1circ)-1 do begin
      for r=0,n_elements(b1circ)-1 do begin
         if sqrt((l1circ[p]-center[0])^2 + (b1circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ1[p,r]=n_e1circ[p,r]
         endif
      endfor
   endfor
   ;
   circ2=make_array(n_elements(l2circ),n_elements(b2circ))
   for p=0,n_elements(l2circ)-1 do begin
      for r=0,n_elements(b2circ)-1 do begin
         if sqrt((l2circ[p]-center[0])^2 + (b2circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ2[p,r]=n_e2circ[p,r]
         endif
      endfor
   endfor
   ;
   circ3=make_array(n_elements(l3circ),n_elements(b3circ))
   for p=0,n_elements(l3circ)-1 do begin
      for r=0,n_elements(b3circ)-1 do begin
         if sqrt((l3circ[p]-center[0])^2 + (b3circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ3[p,r]=n_e3circ[p,r]
         endif
      endfor
   endfor
   ;   
   circ4=make_array(n_elements(l4circ),n_elements(b4circ))
   for p=0,n_elements(l4circ)-1 do begin
      for r=0,n_elements(b4circ)-1 do begin
         if sqrt((l4circ[p]-center[0])^2 + (b4circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ4[p,r]=n_e4circ[p,r]
         endif
      endfor
   endfor
   ;   
   circ7=make_array(n_elements(l7circ),n_elements(b7circ))
   for p=0,n_elements(l7circ)-1 do begin
      for r=0,n_elements(b7circ)-1 do begin
         if sqrt((l7circ[p]-center[0])^2 + (b7circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ7[p,r]=n_e7circ[p,r]
         endif
      endfor
   endfor
   ;   
   circ8=make_array(n_elements(l8circ),n_elements(b8circ))
   for p=0,n_elements(l8circ)-1 do begin
      for r=0,n_elements(b8circ)-1 do begin
         if sqrt((l8circ[p]-center[0])^2 + (b8circ[r]-center[1])^2) lt theta/2.0 $
         then begin
            circ8[p,r]=n_e8circ[p,r]
         endif
      endfor
   endfor
;   emne=avg(y[where(y gt 0)])
   emne=[]
   down=keyword_set(down)
   labels=0
   ;
   if n_elements(l1circidx) gt 1 and n_elements(b1circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ1,l1circ,b1circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ1[where(circ1 gt 0)])]
   endif
   ;
   if n_elements(l2circidx) gt 1 and n_elements(b2circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ2,l2circ,b2circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ2[where(circ2 gt 0)])]
   endif
   ;
   if n_elements(l3circidx) gt 1 and n_elements(b3circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ3,l3circ,b3circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ3[where(circ3 gt 0)])]
   endif
   ;
   if n_elements(l4circidx) gt 1 and n_elements(b4circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ4,l4circ,b4circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ4[where(circ4 gt 0)])]
   endif
   ;
   if n_elements(l7circidx) gt 1 and n_elements(b7circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ7,l7circ,b7circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ7[where(circ7 gt 0)])]
   endif
   ;
   if n_elements(l8circidx) gt 1 and n_elements(b8circidx) gt 1 then begin
      if keyword_set(show) and keyword_set(cgps) then contour,$
         circ8,l8circ,b8circ,levels=c_levels,/overplot,$
         c_labels=fltarr(100)+labels,c_thick=2,downhill=down,$
         color=!red
      emne=[emne,avg(circ8[where(circ8 gt 0)])]         
   endif
   emne=avg(emne)
endif
;
;
;
;
; Fix axes
if keyword_set(show) then begin
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',$
        xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',$
        xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',$
        ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',$
        ythick=2.5,/ystyle
endif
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
;
; Make a scale bar by creating a contour of levels
if keyword_set(sclbar) and keyword_set(show) then begin
   scl=make_array(2,n_elements(em_levels))
   hst=n_elements(em_levels) - 1 ; highest index
   for i=0,hst do begin & scl[0,i]=em_levels[i] & scl[1,i]=em_levels[i] & endfor
   lab=textoidl('n_{e} [cm^{-3}]')
   if keyword_set(temp) then begin & lab=textoidl("T_{B} ")+ "[K]" & endif   
   ;
   ; Plot the scale bar
   position=[.935,.15,.96,.80]
   contour,scl,findgen(2),em_levels,/noerase,title='',xtitle='',ytitle='',$
           position=position,c_colors=em_colors,levels=em_levels,xticks=1,$
           xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle,$
           yticks=4,yrange=[min(em_levels),max(em_levels)] ;,ytickv=ticks
   ;
   ; Write label for scale bar
   xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
          /normal,orientation=270
   ;
endif
;
;
;
;
if keyword_set(strom) then begin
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
   ;if keyword_set(stars) then oplot,glongw,glatw,psym=8,color=!yellow
   ;
   ;
   ;
   ; Determine which stars are in the circle
   centerl=center[0] & centerb=center[1]
   dr=sqrt((glongw-centerl)^2+(glatw-centerb)^2)
   if ~keyword_set(radius) then radius=12.
   ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg
   incircle=where(dr lt theta/2.)
   ncircle=n_elements(incircle)
   inmt91w=mt91w[incircle]
   insptype=sptype[incircle]
   insptype=strtrim(insptype,2)
   inmasses=masses[incircle]
   if keyword_set(file) then begin
      fname='/home/danryb/Cygnus/data/ne/StarsInCavity.dat'
      openw,unit,fname,/get_lun
      fmt='(i3,3x,a5,3x,f7.3)'
      printf,unit,"MT91","SpType","Mass",format='(a4,2x,a6,2x,a4)'
      printf,unit,"ID","Type","M_Sun",format='(a2,2x,a4,4x,a5)'
      for i=0,ncircle-1 do begin
         printf,unit,inmt91w[i],insptype[i],inmasses[i],format=fmt
      endfor
      free_lun,unit
   endif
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
   ;    See Ionizing Photon Emission Rates from O- and
   ;    Early B-Type Stars and Clusters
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
   ; IDL can't handle numbers this big, so factor out 10^47 and use log
   ;    properties to calculate the rest
   addpower=bigQHtotal-47 & addpower=10^addpower
   totalQh=47+alog10(total(addpower)) ; log(total number of ionizing photons/s)
   ; Calculate the electron density assuming a Stromgren sphere
   ;   with S*=total ionizing flux in the region
   c1=(3./(4.*!pi))^(1./2.)     ; (3/4pi)^1/2
   n=10.^(totalQh/2.)           ; S*^1/2
   r=(radius*3.085677e18)^(-3./2.) ; R^-3/2
   c2=(1e-13)^(-1./2.)             ; alpha^-1/2
   stromne=c1*c2*n*r
endif
;
;
;
;
;
if Keyword_Set(stars) then begin
   fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
   read_table, fname, data=data, /silent
   mt91w=data.mt91
   nw=n_elements(mt91w)
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   ;
   ra= tenv(rah, ram, ras)
   dec=tenv(decd,decm,decs)
   glactc,ra,dec,2000,glongw,glatw,1
   syms,1,1,1
   oplot,glongw,glatw,psym=8,color=!yellow
   ;
   ;
   ; Read in and plot Cyg OB2 stars in 2007 Kiminki et al paper, with positions 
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
   count=0
   overlap=fltarr(n)            ; An array that will indicate stars are in both data sets
   for i=0,n-1 do begin         ; Kiminki data
      num=mt91[i]
      for j=0,nw-1 do begin     ; Wright data
                                ; For values which are in both data sets, set overlap to 1
      if mt91w[j] eq num then begin & overlap[i]=1 & endif
      endfor
   endfor
   ;
   onlyk=where(overlap ne 1)    ; Identify stars that aren't in the Kiminki data set
   rah=rah[onlyk] & ram=ram[onlyk] & ras=ras[onlyk]
   decd=decd[onlyk] & decm=decm[onlyk] & decs=decs[onlyk] 
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glactc, ra, dec, 2000., glongw, glatw, 1
   syms,1,1,1
   oplot,glongw,glatw,psym=8,color=!red
   ;
endif
;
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
;
if keyword_set(stats) and keyword_set(stats) then begin
   avgphrase="The average emission measure"
   emphrase="using the emission measure calculation is"
   stromphrase="assuming a Stromgren sphere is"
   cm3="cm^-3"
   emfmt='(a28,1x,a41,1x,i5,1x,a5)'
   stromfmt='(a28,1x,a30,1x,i5,1x,a5)'
   starfmt='(a9,1x,i3,1x,a15,1x,f6.2,1x,a9)'
   passed=0
   if keyword_set(em)    then passed=passed+1
   if keyword_set(strom) then passed=passed+2
   case passed of
      0: begin
         print,"Use keyword em    to get the emission measure values"
         print,"Use keyword Strom to get the Stromgren sphere values"
         end
      1: begin
         print,avgphrase,emphrase,emne,cm3,format=emfmt
         print,"Use keyword Strom to get the Stromgren sphere values"
         end
      2: begin
         print,avgphrase,emphrase,stromne,cm3,format=stromfmt
         print,"There are",ncircle,"stars in the",radius,"pc cavity",$
               format=starfmt
         print,"Use keyword em to get the emission measure values"
         end
      3: begin
         print,avgphrase,emphrase,emne,cm3,format=emfmt
         print,avgphrase,stromphrase,stromne,cm3,format=emfmt
         print,"There are",ncircle,"stars in the",radius,"pc cavity",$
               format=starfmt
      end
   endcase
endif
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
