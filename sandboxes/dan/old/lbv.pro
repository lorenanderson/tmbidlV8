pro lbv,cgps=cgps,help=help,ps=ps
;+
; NAME: LBV
;       
;        ===================================================================
;        Syntax:lbv,colden=colden,stars=stars,hii=hii,log=log,$
;                      xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$  
;                      temp=temp,reverse=reverse,cl=cl,help,ps=ps
;        ===================================================================
;
;   lbv  try to find column density from CGPS continuum
;   ----- 
;
;
;   KEYWORDS:  colden - plot the column density (same as colden.pro)
;               stars - plot stars from Kiminki and Wright surveys
;                 hii - plot HII regions  
;                temp - plot brightness temperature instead of column
;                       density
;                 log - plot using logarithmic spacing
;             reverse - draw contours in reverse
;                  cl - use oclstars.pro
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
if Keyword_Set(help) then begin & get_help,'lbv' & return & endif 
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
dist=1.37e+03
if ~keyword_set(xmin) then xmin=79.200
if ~keyword_set(xmax) then xmax=79.400
if ~keyword_set(ymin) then ymin=0.400
if ~keyword_set(ymax) then ymax=0.550
xlab='Galactic Longitude' & ylab='Galactic Latitude'
;
;
if keyword_set(cgps) then begin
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


; Plot emission contours from CGPS 
;
   file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
   reg1 = mrdfits(file1,0,hdr,status=status,/silent)
;
   dl=-4.9999994e-03 & db=4.9999994e-03
   def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db 
   l1=def_l+7.675e+01 & b1=def_b + 3.000
;
; Use optical depth and emission measure relationship:
;    tau = 3.28*10^-7 * (T_e/10^4K)^-1.35 * (nu/GHz)^-2.1 * (EM/pccm^-6)
;
   T_e=1e4   ; Typical HII region electron temperature in K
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
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
   tau1=reg1/T_e
;
; Now divide tau by b. This will isolate EM 
   EM1=tau1/b
; Now use the definition of EM to solve for n_e:
;      EM=Integral(n_e^2 ds) = n_e^2 * L,  where L is the path length
;                                           through the nebula 
;
   theta=0.0092409652           ; calulated using ra and dec-- NOT gl,gb
   theta=theta/!radeg           ; angle in radians
   pxsz=dist*tan(theta)         ; width of an individual pixel in pc
;
   L=pxsz
;
   n_e1=sqrt(EM1/L)
;
   mx=max(n_e1)
   mn=min(n_e1[where(n_e1 gt 0)])
   if ~keyword_set(nlevels) then nlevels=70
   em_levels=findgen(nlevels)*(mx-mn)/nlevels+mn
;
   em_colors=findgen(nlevels)*240/nlevels
;
;
; Take care of longitude (x) and latitude (y) ranges and titles
; Plot n_e
   contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,$
           xrange=[xmax,xmin],c_colors=em_colors,$
           yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
           /isotropic,/fill,charthick=2.5
;
; Fix axes
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
;
endif
;
;
; Make a scale bar by creating a contour of levels
scl=make_array(2,n_elements(em_levels))
hst=n_elements(em_levels) - 1; highest index
for i=0,hst do begin & scl[0,i]=em_levels[i] & scl[1,i]=em_levels[i] & endfor
lab=textoidl('n_{e} [cm^{-3}]')
;if keyword_set(temp) then begin & lab=textoidl("T_{B} ")+ "[K]" & endif   
;
; Plot the scale bar
position=[.935,.15,.96,.80]
if (xmin-xmax)-(ymin-ymax) lt 0.1 then position=[.685,.15,.71,.80]
;if keyword_set(temp) then begin
;   scl=scl*636.695
;   em_levels_ne=em_levels*636.695
;endif
contour,scl,findgen(2),em_levels,/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=em_colors,levels=em_levels,xticks=1,$
        xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle,$
        yticks=4,yrange=[min(em_levels),max(em_levels)];,ytickv=ticks
;
; Write label for scale bar
xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
       /normal,orientation=270
;

if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
