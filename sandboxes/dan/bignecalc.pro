pro bignecalc,size=size,center=center,$
           pathlength=pathlength,cygcenter=cygcenter,$
           vary=vary,file=file,temp=temp,show=show,$
           help=help,ps=ps
;+
; NAME: BIGNECALC
;       
;        ===================================================================
;        Syntax:bignecalc,size=size,strom=strom,center=center,$
;                        pathlength=pathlength,cygcenter=cygcenter,$
;                        vary=vary,file=file,help=help,ps=ps
;        ===================================================================
;
;   bignecalc  calculate electon density in Cyg X
;   -------- 
;
;
;   KEYWORDS:   strom - make calculation using S*, assuming Stromgren sphere
;                  em - make calculation using EM, from CGPS data
;                size - the diameter of the HII region  
;           cygcenter - define the (gl,gb) center as ~ (80.22,0.78),
;                          the nominal center
;          pathlength - set the path length, in pc
;                file - print stars in cavity to file
;                vary - make a plot of ne for various path lengths  
;                help - gives this help
;                  ps - make a PostScript file (only for vary keyword)
;
;-
; MODIFICATION HISTORY:
;
; V8.0 22 May 2018 drr
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'bignecalc' & return & endif 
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
if ~keyword_set(size) then size=160.
dist=1.37e+03 & theta=atan(size/dist) & theta0=theta*!radeg
;
;
if ~keyword_set(center) then center=[80.15,1.05]
if keyword_set(cygcenter) then center=[80.224456,0.7842234] ; from Wright 2015
; Plot emission contours from CGPS 
;
file1  = '/data/dan/CGPS/all/CGPS_ML1_1420_MHz_I_image.fits'
file2  = '/data/dan/CGPS/all/CGPS_ML2_1420_MHz_I_image.fits'
file3  = '/data/dan/CGPS/all/CGPS_MM1_1420_MHz_I_image.fits'
file4  = '/data/dan/CGPS/all/CGPS_MM2_1420_MHz_I_image.fits'
file5  = '/data/dan/CGPS/all/CGPS_MN1_1420_MHz_I_image.fits'
file6  = '/data/dan/CGPS/all/CGPS_MN2_1420_MHz_I_image.fits'
file7  = '/data/dan/CGPS/all/CGPS_MO1_1420_MHz_I_image.fits'
file8  = '/data/dan/CGPS/all/CGPS_MO2_1420_MHz_I_image.fits'
file9  = '/data/dan/CGPS/all/CGPS_MP1_1420_MHz_I_image.fits'
file10 = '/data/dan/CGPS/all/CGPS_MP2_1420_MHz_I_image.fits'
reg1   = mrdfits(file1,0,hdr,status=status,/silent)
reg2   = mrdfits(file2,0,hdr,status=status,/silent)
reg3   = mrdfits(file3,0,hdr,status=status,/silent)
reg4   = mrdfits(file4,0,hdr,status=status,/silent)
reg5   = mrdfits(file5,0,hdr,status=status,/silent)
reg6   = mrdfits(file6,0,hdr,status=status,/silent)
reg7   = mrdfits(file7,0,hdr,status=status,/silent)
reg8   = mrdfits(file8,0,hdr,status=status,/silent)
reg9   = mrdfits(file9,0,hdr,status=status,/silent)
reg10  = mrdfits(file10,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db 
l1=def_l+8.875e+01
b1=def_b - 1.000
l2=def_l+8.875e+01
b2=def_b + 3.000
l3=def_l+8.475e+01
b3=def_b - 1.00
l4=def_l+8.475e+01
b4=def_b + 3.000
l5=def_l+8.075e+01
b5=def_b - 1.000
l6=def_l+8.075e+01
b6=def_b + 3.000
l7=def_l+7.675e+01
b7=def_b - 1.00
l8=def_l+7.675e+01
b8=def_b + 3.000
l9=def_l+7.275e+01
b9=def_b - 1.000
l10=def_l+7.275e+01
b10=def_b + 3.000


if keyword_set(show) then begin
   levels=findgen(40)
   colors=levels*6
   
   contour,reg1,l1,b1,xrange=[70,90],yrange=[-4,5],/xstyle,/ystyle,$
           levels=levels,c_colors=colors,/isotropic
   contour,reg2,l2,b2,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg3,l3,b3,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg4,l4,b4,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg5,l5,b5,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg6,l6,b6,/overplot,/fill,$
        levels=levels,c_colors=colors
   contour,reg7,l7,b7,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg8,l8,b8,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg9,l9,b9,/overplot,/fill,$
           levels=levels,c_colors=colors
   contour,reg10,l10,b10,/overplot,/fill,$
           levels=levels,c_colors=colors

endif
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
nan1=where(~finite(reg1))   & reg1[nan1]=0
nan2=where(~finite(reg2))   & reg2[nan2]=0
nan3=where(~finite(reg3))   & reg3[nan3]=0
nan4=where(~finite(reg4))   & reg4[nan4]=0
nan5=where(~finite(reg5))   & reg5[nan5]=0
nan6=where(~finite(reg6))   & reg6[nan6]=0
nan7=where(~finite(reg7))   & reg7[nan7]=0
nan8=where(~finite(reg8))   & reg8[nan8]=0
nan9=where(~finite(reg9))   & reg9[nan9]=0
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
;
allEM=[EM1[where(EM1 gt 0)],EM2[where(EM2 gt 0)],$
       EM3[where(EM3 gt 0)],EM4[where(EM4 gt 0)],$
       EM5[where(EM5 gt 0)],EM6[where(EM6 gt 0)],$
       EM7[where(EM7 gt 0)],EM8[where(EM8 gt 0)],$
       EM9[where(EM9 gt 0)],EM10[where(EM10 gt 0)]]
;
; Now use the definition of EM to solve for n_e:
;      EM=Integral(n_e^2 ds) = n_e^2 * L,  where L is the path length
;                                           through the nebula 
;
dist=1.37e+03
deltadist=0.055e+03
theta=db
theta=theta/!radeg              ; angle in radians
pxsz=dist*tan(theta) ; width of an individual pixel in pc
deltapxsz=deltadist*tan(theta)
;
; Unless otherwise specified, set the pathlenght equal
;     to the pixel size
L=pxsz
if keyword_set(pathlength) then L = pathlength
deltaL=deltapxsz
if keyword_set(pathlength) then deltaL = pathlength*deltadist/dist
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
; Ignore everything above if only considering Tb
if keyword_set(temp) then begin
n_e1=reg1
n_e2=reg2
n_e3=reg3
n_e4=reg4
n_e5=reg5
n_e6=reg6
n_e7=reg7
n_e8=reg8
n_e9=reg9
n_e10=reg10
endif
;

; Calculate the error
delta_n_e1=0.5*sqrt(EM1)*L^(-1.5)*deltaL
delta_n_e2=0.5*sqrt(EM2)*L^(-1.5)*deltaL
delta_n_e3=0.5*sqrt(EM3)*L^(-1.5)*deltaL
delta_n_e4=0.5*sqrt(EM4)*L^(-1.5)*deltaL
delta_n_e5=0.5*sqrt(EM5)*L^(-1.5)*deltaL
delta_n_e6=0.5*sqrt(EM6)*L^(-1.5)*deltaL
delta_n_e7=0.5*sqrt(EM7)*L^(-1.5)*deltaL
delta_n_e8=0.5*sqrt(EM8)*L^(-1.5)*deltaL
delta_n_e9=0.5*sqrt(EM9)*L^(-1.5)*deltaL
delta_n_e10=0.5*sqrt(EM10)*L^(-1.5)*deltaL
;
delta_n_e1[where(~finite(delta_n_e1))]=0
delta_n_e2[where(~finite(delta_n_e2))]=0
delta_n_e3[where(~finite(delta_n_e3))]=0
delta_n_e4[where(~finite(delta_n_e4))]=0
delta_n_e5[where(~finite(delta_n_e5))]=0
delta_n_e6[where(~finite(delta_n_e6))]=0
delta_n_e7[where(~finite(delta_n_e7))]=0
delta_n_e8[where(~finite(delta_n_e8))]=0
delta_n_e9[where(~finite(delta_n_e9))]=0
delta_n_e10[where(~finite(delta_n_e10))]=0


;
;
all=[n_e1[where(n_e1 gt 0)],n_e2[where(n_e2 gt 0)],$
     n_e3[where(n_e3 gt 0)],n_e4[where(n_e4 gt 0)],$
     n_e5[where(n_e5 gt 0)],n_e6[where(n_e6 gt 0)],$
     n_e7[where(n_e7 gt 0)],n_e8[where(n_e8 gt 0)],$
     n_e9[where(n_e9 gt 0)],n_e10[where(n_e10 gt 0)]]
;
;
mx=max(all)
mn=min(all[where(all gt 0)])
;
allerrors=[delta_n_e1,delta_n_e2,delta_n_e3,delta_n_e4,delta_n_e5,$
           delta_n_e6,delta_n_e7,delta_n_e8,delta_n_e9,delta_n_e10]
mxerror=max(allerrors)
mn=min(allerrors[where(allerrors gt 0)])
;
;
; Find the density only within the circled region
;   (the next 300 lines or so...)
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
l5circidx=where(l5 lt circxmax and l5 gt circxmin)
b5circidx=where(b5 lt circymax and b5 gt circymin)
l6circidx=where(l6 lt circxmax and l6 gt circxmin)
b6circidx=where(b6 lt circymax and b6 gt circymin)
l7circidx=where(l7 lt circxmax and l7 gt circxmin)
b7circidx=where(b7 lt circymax and b7 gt circymin)
l8circidx=where(l8 lt circxmax and l8 gt circxmin)
b8circidx=where(b8 lt circymax and b8 gt circymin)
l9circidx=where(l9 lt circxmax and l9 gt circxmin)
b9circidx=where(b9 lt circymax and b9 gt circymin)
l10circidx=where(l10 lt circxmax and l10 gt circxmin)
b10circidx=where(b10 lt circymax and b10 gt circymin)
;
n_e1circ=n_e1[min(l1circidx):max(l1circidx),min(b1circidx):max(b1circidx)]
l1circ=l1[l1circidx] & b1circ=b1[b1circidx]
n_e2circ=n_e2[min(l2circidx):max(l2circidx),min(b2circidx):max(b2circidx)]
l2circ=l2[l2circidx] & b2circ=b2[b2circidx]
n_e3circ=n_e3[min(l3circidx):max(l3circidx),min(b3circidx):max(b3circidx)]
l3circ=l3[l3circidx] & b3circ=b3[b3circidx]
n_e4circ=n_e4[min(l4circidx):max(l4circidx),min(b4circidx):max(b4circidx)]
l4circ=l4[l4circidx] & b4circ=b4[b4circidx]
n_e5circ=n_e5[min(l5circidx):max(l5circidx),min(b5circidx):max(b5circidx)]
l5circ=l5[l5circidx] & b5circ=b5[b5circidx]
n_e6circ=n_e6[min(l6circidx):max(l6circidx),min(b6circidx):max(b6circidx)]
l6circ=l6[l6circidx] & b6circ=b6[b6circidx]
n_e7circ=n_e7[min(l7circidx):max(l7circidx),min(b7circidx):max(b7circidx)]
l7circ=l7[l7circidx] & b7circ=b7[b7circidx]
n_e8circ=n_e8[min(l8circidx):max(l8circidx),min(b8circidx):max(b8circidx)]
l8circ=l8[l8circidx] & b8circ=b8[b8circidx]
n_e9circ=n_e9[min(l9circidx):max(l9circidx),min(b9circidx):max(b9circidx)]
l9circ=l9[l9circidx] & b9circ=b9[b9circidx]
n_e10circ=n_e10[min(l10circidx):max(l10circidx),min(b10circidx):max(b10circidx)]
l10circ=l10[l10circidx] & b10circ=b10[b10circidx]
;
;
dn_e1circ=delta_n_e1[min(l1circidx):max(l1circidx),$
                     min(b1circidx):max(b1circidx)]
dn_e2circ=delta_n_e2[min(l2circidx):max(l2circidx),$
                     min(b2circidx):max(b2circidx)]
dn_e3circ=delta_n_e3[min(l3circidx):max(l3circidx),$
                     min(b3circidx):max(b3circidx)]
dn_e4circ=delta_n_e4[min(l4circidx):max(l4circidx),$
                     min(b4circidx):max(b4circidx)]
dn_e5circ=delta_n_e5[min(l5circidx):max(l5circidx),$
                     min(b5circidx):max(b5circidx)]
dn_e6circ=delta_n_e6[min(l6circidx):max(l6circidx),$
                     min(b6circidx):max(b6circidx)]
dn_e7circ=delta_n_e7[min(l7circidx):max(l7circidx),$
                     min(b7circidx):max(b7circidx)]
dn_e8circ=delta_n_e8[min(l8circidx):max(l8circidx),$
                     min(b8circidx):max(b8circidx)]
dn_e9circ=delta_n_e9[min(l9circidx):max(l9circidx),$
                     min(b9circidx):max(b9circidx)]
dn_e10circ=delta_n_e10[min(l10circidx):max(l10circidx),$
                     min(b10circidx):max(b10circidx)]
;
;
lo=min([min(n_e1),min(n_e2),min(n_e3),min(n_e4),min(n_e5),$
        min(n_e6),min(n_e7),min(n_e8),min(n_e9),min(n_e10)])
hi=max([max(n_e1),max(n_e2),max(n_e3),max(n_e4),max(n_e5),$
        max(n_e6),max(n_e7),max(n_e8),max(n_e9),max(n_e10)])
;
dist=1.37e+03 & theta=atan(size/dist) & theta=theta*!radeg
;
circ1=make_array(n_elements(l1circ),n_elements(b1circ))
circ1errors=make_array(n_elements(l1circ),n_elements(b1circ))
for p=0,n_elements(l1circ)-1 do begin
   for r=0,n_elements(b1circ)-1 do begin
      if sqrt((l1circ[p]-center[0])^2 + (b1circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ1[p,r]=n_e1circ[p,r]
         circ1errors[p,r]=dn_e1circ[p,r]
      endif
   endfor
endfor
;
circ2=make_array(n_elements(l2circ),n_elements(b2circ))
circ2errors=make_array(n_elements(l2circ),n_elements(b2circ))
for p=0,n_elements(l2circ)-1 do begin
   for r=0,n_elements(b2circ)-1 do begin
      if sqrt((l2circ[p]-center[0])^2 + (b2circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ2[p,r]=n_e2circ[p,r]
         circ2errors[p,r]=dn_e2circ[p,r]
      endif
   endfor
endfor
;
circ3=make_array(n_elements(l3circ),n_elements(b3circ))
circ3errors=make_array(n_elements(l3circ),n_elements(b3circ))
for p=0,n_elements(l3circ)-1 do begin
   for r=0,n_elements(b3circ)-1 do begin
      if sqrt((l3circ[p]-center[0])^2 + (b3circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ3[p,r]=n_e3circ[p,r]
         circ3errors[p,r]=dn_e3circ[p,r]
      endif
   endfor
endfor
;
circ4=make_array(n_elements(l4circ),n_elements(b4circ))
circ4errors=make_array(n_elements(l4circ),n_elements(b4circ))
for p=0,n_elements(l4circ)-1 do begin
   for r=0,n_elements(b4circ)-1 do begin
      if sqrt((l4circ[p]-center[0])^2 + (b4circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ4[p,r]=n_e4circ[p,r]
         circ4errors=dn_e4circ[p,r]
      endif
   endfor
endfor

circ5=make_array(n_elements(l5circ),n_elements(b5circ))
circ5errors=make_array(n_elements(l5circ),n_elements(b5circ))
for p=0,n_elements(l5circ)-1 do begin
   for r=0,n_elements(b5circ)-1 do begin
      if sqrt((l5circ[p]-center[0])^2 + (b5circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ5[p,r]=n_e5circ[p,r]
         circ5errors[p,r]=dn_e5circ[p,r]
      endif
   endfor
endfor
;
circ6=make_array(n_elements(l6circ),n_elements(b6circ))
circ6errors=make_array(n_elements(l6circ),n_elements(b6circ))
for p=0,n_elements(l6circ)-1 do begin
   for r=0,n_elements(b6circ)-1 do begin
      if sqrt((l6circ[p]-center[0])^2 + (b6circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ6[p,r]=n_e6circ[p,r]
         circ6errors[p,r]=dn_e6circ[p,r]
      endif
   endfor
endfor
;
circ7=make_array(n_elements(l7circ),n_elements(b7circ))
circ7errors=make_array(n_elements(l7circ),n_elements(b7circ))
for p=0,n_elements(l7circ)-1 do begin
   for r=0,n_elements(b7circ)-1 do begin
      if sqrt((l7circ[p]-center[0])^2 + (b7circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ7[p,r]=n_e7circ[p,r]
         circ7errors[p,r]=dn_e7circ[p,r]
      endif
   endfor
endfor
;
circ8=make_array(n_elements(l8circ),n_elements(b8circ))
circ8errors=make_array(n_elements(l8circ),n_elements(b8circ))
for p=0,n_elements(l8circ)-1 do begin
   for r=0,n_elements(b8circ)-1 do begin
      if sqrt((l8circ[p]-center[0])^2 + (b8circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ8[p,r]=n_e8circ[p,r]
         circ8errors=dn_e8circ[p,r]
      endif
   endfor
endfor
;
circ9=make_array(n_elements(l9circ),n_elements(b9circ))
circ9errors=make_array(n_elements(l9circ),n_elements(b9circ))
for p=0,n_elements(l9circ)-1 do begin
   for r=0,n_elements(b9circ)-1 do begin
      if sqrt((l9circ[p]-center[0])^2 + (b9circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ9[p,r]=n_e9circ[p,r]
         circ9errors[p,r]=dn_e9circ[p,r]
      endif
   endfor
endfor
;
circ10=make_array(n_elements(l10circ),n_elements(b10circ))
circ10errors=make_array(n_elements(l10circ),n_elements(b10circ))
for p=0,n_elements(l10circ)-1 do begin
   for r=0,n_elements(b10circ)-1 do begin
      if sqrt((l10circ[p]-center[0])^2 + (b10circ[r]-center[1])^2) $
         lt theta/2.0 then begin
         circ10[p,r]=n_e10circ[p,r]
         circ10errors=dn_e10circ[p,r]
      endif
   endfor
endfor


;
;
emne=[]
demne=[]
;
if n_elements(l1circidx) gt 1 and n_elements(b1circidx) gt 1 then begin
   emne=[emne,avg(circ1[where(circ1 gt 0)])]
   demne=[demne,avg(circ1errors[where(circ1 gt 0)])]
   if keyword_set(show) then $
      contour,circ1,l1circ,b1circ,c_colors=!red,/overplot
endif
;
if n_elements(l2circidx) gt 1 and n_elements(b2circidx) gt 1 then begin
   emne=[emne,avg(circ2[where(circ2 gt 0)])]
   demne=[demne,avg(circ2errors[where(circ2 gt 0)])]
   if keyword_set(show) then $
      contour,circ2,l2circ,b2circ,c_colors=!red,/overplot
endif
;
if n_elements(l3circidx) gt 1 and n_elements(b3circidx) gt 1 then begin
   emne=[emne,avg(circ3[where(circ3 gt 0)])]
   demne=[demne,avg(circ3errors[where(circ3 gt 0)])]
   if keyword_set(show) then $
      contour,circ3,l3circ,b3circ,c_colors=!red,/overplot
endif
;
if n_elements(l4circidx) gt 1 and n_elements(b4circidx) gt 1 then begin
   emne=[emne,avg(circ4[where(circ4 gt 0)])]
   demne=[demne,avg(circ4errors[where(circ4 gt 0)])]
   if keyword_set(show) then $
      contour,circ4,l4circ,b4circ,c_colors=!red,/overplot
endif
;
if n_elements(l5circidx) gt 1 and n_elements(b5circidx) gt 1 then begin
   emne=[emne,avg(circ5[where(circ5 gt 0)])]
   demne=[demne,avg(circ5errors[where(circ5 gt 0)])]
   if keyword_set(show) then $
      contour,circ5,l5circ,b5circ,c_colors=!red,/overplot
endif
;
if n_elements(l6circidx) gt 1 and n_elements(b6circidx) gt 1 then begin
   emne=[emne,avg(circ6[where(circ6 gt 0)])]
   demne=[demne,avg(circ6errors[where(circ6 gt 0)])]
   if keyword_set(show) then $
      contour,circ6,l6circ,b6circ,c_colors=!red,/overplot
endif
;
if n_elements(l7circidx) gt 1 and n_elements(b7circidx) gt 1 then begin
   emne=[emne,avg(circ7[where(circ7 gt 0)])]
   demne=[demne,avg(circ7errors[where(circ7 gt 0)])]
   if keyword_set(show) then $
      contour,circ7,l7circ,b7circ,c_colors=!red,/overplot
endif
;
if n_elements(l8circidx) gt 1 and n_elements(b8circidx) gt 1 then begin
   emne=[emne,avg(circ8[where(circ8 gt 0)])]
   demne=[demne,avg(circ8errors[where(circ8 gt 0)])]
   if keyword_set(show) then $
      contour,circ8,l8circ,b8circ,c_colors=!red,/overplot
endif
;
if n_elements(l9circidx) gt 1 and n_elements(b9circidx) gt 1 then begin
   emne=[emne,avg(circ9[where(circ9 gt 0)])]
   demne=[demne,avg(circ9errors[where(circ9 gt 0)])]
   if keyword_set(show) then $
      contour,circ9,l9circ,b9circ,c_colors=!red,/overplot
endif
;
if n_elements(l10circidx) gt 1 and n_elements(b10circidx) gt 1 then begin
   emne=[emne,avg(circ10[where(circ10 gt 0)])]
   demne=[demne,avg(circ10errors[where(circ10 gt 0)])]
   if keyword_set(show) then $
      contour,circ10,l10circ,b10circ,c_colors=!red,/overplot
endif
;
;
emne  = avg(emne[where(finite(emne))])
demne = avg(demne[where(finite(demne))])
upperemne = emne[where(finite(emne))] + demne[where(finite(demne))]
loweremne = emne[where(finite(emne))] - demne[where(finite(demne))]
;
;
;
;
;
; Print out everything
;
print,'Path length =',L,format='(a13,1x,f7.3)'
;
fmt='(a18,2x,f6.2,2x,a1,4x,f6.2,4x,1a,4x,f6.2)'
print,'    Method       |    ne    |  lower bound | upper bound '
print,'========================================================='
print,'Emission Measure |',emne,'|',$
      loweremne,'|',upperemne,format=fmt
print,'                 |          |              |              '
;
;
if keyword_set(vary) then begin
   Ls     = findgen(1000)*0.1+0.1
   plotne = emne * sqrt(L/Ls)
;
   xtitle = "Path Length (pc)"
   ytitle = textoidl('n_e (cm^{-3})')

   Ls=alog10(Ls)
   xtickv=[-1,0,1,2]
   xtickname=[textoidl('10^{-1}'),textoidl('10^{0}'),$
              textoidl('10^{1}'),textoidl('10^{2}')]
   
   plot,Ls,plotne,xtitle=xtitle,ytitle=ytitle,thick=2.0,$
        charthick=2.5,charsize=2.5,$
        xtickname=xtickname,xtickv=xtickv
   labelcolor=!white
   if keyword_set(ps) then labelcolor=!black

;   radius = size/2
;   xval   = alog10(radius)
;   yval   = emne * sqrt(L/radius)
;   oplot,fltarr(2)+xval,findgen(2)*yval,linestyle=2,thick=2.
;   oplot,[-1,xval],fltarr(2)+yval,linestyle=2,thick=2.
;   
;   arrow,1.75,40,xval,yval,/data,thick=2.0
;   fullsize=strtrim(round(radius),2)
;   label='L = '+fullsize+' pc'
;   xyouts,1.6,43,label,charsize=2.0,charthick=2.5
;
;   xval=alog10(L)
;   yval=emne
;   oplot,fltarr(2)+xval,findgen(2)*yval,linestyle=2,thick=2.
;   oplot,[-1,xval],fltarr(2)+yval,linestyle=2,thick=2.
;   arrow,-.45,170,-.916,emne,/data,thick=2.0
;   pixsize=strtrim(round(100*L),2)
;   label='L = 0.'+pixsize+' pc'
;   xyouts,-.4,167,label,charsize=2.0,charthick=2.5
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
