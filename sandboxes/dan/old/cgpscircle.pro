pro cgpscircle,colden=colden,stars=stars,hii=hii,log=log,$
         xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
         temp=temp,help=help,ps=ps
;+
; NAME: CGPSCIRCLE
;       
;        ===================================================================
;        Syntax:cgpscircle,colden=colden,stars=stars,hii=hii,log=log,$
;                      xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$  
;                      temp=temp,help,ps=ps
;        ===================================================================
;
;   cgpscircle  try to find column density from CGPS continuum
;   ----- 
;
;
;   KEYWORDS:  colden - plot the column density (same as colden.pro)
;               stars - plot stars from Kiminki and Wright surveys
;                 hii - plot HII regions  
;                temp - plot brightness temperature instead of column
;                       density
;                 log - plot using logarithmic spacing 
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
if Keyword_Set(help) then begin & get_help,'cgpscircle' & return & endif 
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
;file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
;file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
;file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
;reg1 = mrdfits(file1,0,hdr,status=status,/silent)
;reg2 = mrdfits(file2,0,hdr,status=status,/silent)
;reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
;l1=def_l+7.675e+01 & b1=def_b + 3.000
;l2=def_l+7.675e+01 & b2=def_b - 1.000
;l3=def_l+8.075e+01 & b3=def_b + 3.00
l4=def_l+8.075e+01 & b4=def_b - 1.000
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
;nan1=where(~finite(reg1)) & reg1[nan1]=0
;nan2=where(~finite(reg2)) & reg2[nan2]=0
;nan3=where(~finite(reg3)) & reg3[nan3]=0
nan4=where(~finite(reg4)) & reg4[nan4]=0
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
;tau1=reg1/T_e
;tau2=reg2/T_e
;tau3=reg3/T_e
tau4=reg4/T_e
;
; Now divide tau by b. This will isolate EM 
;EM1=tau1/b
;EM2=tau2/b
;EM3=tau3/b
EM4=tau4/b

allEM=EM4;[EM1,EM2,EM3,EM4]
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
;n_e1=sqrt(EM1/L)
;n_e2=sqrt(EM2/L)
;n_e3=sqrt(EM3/L)
n_e4=sqrt(EM4/L)
;
;
all=n_e4;[n_e1,n_e2,n_e3,n_e4]
mx=max(all)
mn=min(all[where(all gt 0)])
;em_levels=findgen(50)*44+150
em_levels=findgen(50)*max(all)/50+mn
;
;if Keyword_Set(log) then begin & em_levels=10^(findgen(50)/49.*3.36)+ 155.5 & endif
if Keyword_Set(log) then begin & em_levels=10^(findgen(50)/49.*alog10(mx)) + mn & endif
em_colors=findgen(50)*5
;
;
if keyword_set(temp) then begin
   n_e1=reg1 ; reset to temperature
   n_e2=reg2 ; reset to temperature
   n_e3=reg3 ; reset to temperature
   n_e4=reg4 ; reset to temperature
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
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
; Plot n_e
;contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
;  c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
;  /isotropic,/fill,charthick=2.5
;contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors,/fill
;contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors,/fill
;contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors,/fill

;circleidx=where(sqrt((l4-80.0)^2+(b4-0.1)^2) lt 1)
;circleidx=where(abs(b4) lt 1 and l4 lt 81 and l4 gt 79)
;print,n_elements(b4)
;print,n_elements(circleidx)
;print,circleidx
;x=make_array(n_elements(l4),n_elements(b4),2)
;for i=0,n_elements(l4)-1 do begin
;   x[i,*,0]=l4[i]
;endfor   
;for i=0,n_elements(b4)-1 do begin
;   x[i,*,1]=b4[i]
;endfor   



;y=make_array(n_elements(l4),n_elements(b4))
;for i=0,n_elements(l4)-1 do begin
;   for j=0,n_elements(b4)-1 do begin
;      ;if i lt 100 and j lt 100 then print,x[i,j,0],x[i,j,1]
;      if ((x[i,j,0]-80)^2 + (x[i,j,1])^2) lt 1 then begin
;         if x[i,j,1] lt -1 then begin
;            print,x[i,j,0]-80,x[i,j,1]
;            print,(x[i,j,0]-80)^2 + (x[i,j,1])^2
;         endif
;      y[i,j]=n_e4[i,j]
;      endif
;   endfor
;endfor



;n_e4[circleidx,circleidx]=0
;print,n_elements(n_e4)
;print,n_e4



;contour,y,l4,b4,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
;  c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
;  /isotropic,/fill,charthick=2.5



;y=make_array(n_elements(l4),n_elements(b4))
;for i=0,n_elements(l4)-1 do begin
;   for j=0,n_elements(b4)-1 do begin
;      ;if i lt 100 and j lt 100 then print,x[i,j,0],x[i,j,1]
;      if ((x[i,j,0]-80)^2 + (x[i,j,1])^2) lt 1 then begin
;         if x[i,j,1] lt -1 then begin
;            print,x[i,j,0]-80,x[i,j,1]
;            print,(x[i,j,0]-80)^2 + (x[i,j,1])^2
;         endif
;         y[i,j]=n_e4[i,j]
;         syms,1,1,1
;         oplot,[x[i,j,0]],[x[i,j,1]],psym=8,color=!blue
;      endif
;   endfor
;endfor


l4idx=where(l4 lt 81 and l4 gt 79) & b4idx=where(b4 lt 1.5 and b4 gt -0.5)
l4=l4[l4idx] & b4=b4[b4idx]
n_e4=n_e4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]

print,avg(n_e4)



contour,n_e4,l4,b4,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
  c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
  /isotropic,/fill,charthick=2.5
;
;labels=findgen(n_elements(n_e4))+1
;contour,n_e4,l4,b4,c_labels=labels,levels=em_levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
;  c_colors=em_colors,yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,charsize=2.5,$
;  /isotropic,charthick=2.5
;
; Fix axes
axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle


if Keyword_Set(stars) then begin
;; Read in and plot Cyg OB2 stars in 2007 Kiminki et al paper, with positions 
;;   as listed in Wright et al 2015
;fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
;read_table, fname, data=data, /silent
;mt91=data.mt91
;n=n_elements(mt91)
;vavg=data.vavg 
;rah = data.rah & ram = data.ram & ras = data.ras 
;decd = data.decd & decm = data.decm & decs = data.decs
;sptype = data.sptype
;ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
;glactc, ra, dec, 2000., glong, glat, 1
;;
;syms,1,1,1
;oplot,glong,glat,psym=8,color=!yellow
;;
;; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
;fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
;read_table, fname, data=data, /silent
;mt91w=data.mt91
;nw=n_elements(mt91w)
;rah = data.rah & ram = data.ram & ras = data.ras
;decd = data.decd & decm = data.decm & decs = data.decs
;sptype = data.sptype
;;
;overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
;for i=0,nw-1 do begin ; Kiminki data
;    num=mt91w[i]
;    for j=0,n-1 do begin ; Wright data
;        ; For values which are in both data sets, set overlap to 1
;        if mt91[j] eq num then begin & overlap[i]=1 & endif
;   endfor
;endfor
;;
;onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
;rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
;decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
;ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
;glactc, ra, dec, 2000., glongw, glatw, 1
;syms,1,1,1
;oplot,glongw,glatw,psym=8,color=!yellow
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
;
b=where(strmatch(sptype,'*B*')) ; Identify B stars
rah=rah[b] & ram=ram[b] & ras=ras[b]
decd=decd[b] & decm=decm[b] & decs=decs[b] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
oplot,glongw,glatw,psym=8,color=!yellow
;
o=where(strmatch(sptype,'*O*') and ~strmatch(sptype,'*B*')) ; Identify O stars (eliminate possible Bs)
rah=rah[o] & ram=ram[o] & ras=ras[o]
decd=decd[o] & decm=decm[o] & decs=decs[o] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
oplot,glongw,glatw,psym=8,color=!green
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
overlap=fltarr(n) ; An array that will indicate stars are in both data sets
for i=0,n-1 do begin ; Kiminki data
    num=mt91[i]
    for j=0,nw-1 do begin ; Wright data
       ; For values which are in both data sets, set overlap to 1
       if mt91w[j] eq num then begin & overlap[i]=1 & endif
    endfor
endfor
;
onlyk=where(overlap ne 1)       ; Identify stars that aren't in the Kiminki data set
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

;print,min(N_e1[where(N_e1 ne 0)]) & print,max(N_e1)
;print,min(N_e2[where(N_e2 ne 0)]) & print,max(N_e2)
;print,min(N_e3[where(N_e3 ne 0)]) & print,max(N_e3)
;print,min(N_e4[where(N_e4 ne 0)]) & print,max(N_e4)
;print,avg(N_e1[where(N_e1 ne 0)])
;print,avg(N_e2[where(N_e2 ne 0)])
;print,avg(N_e3[where(N_e3 ne 0)])
;print,avg(N_e4[where(N_e4 ne 0)])

;sumN_e1=total(N_e1)
;sumN_e2=total(N_e2)
;sumN_e3=total(N_e3)
;sumN_e4=total(N_e4)
;print,sumN_e1
;print,sumN_e2
;print,sumN_e3
;print,sumN_e4

; Make a scale bar by creating a contour of levels
scl=make_array(2,n_elements(em_levels))
hst=n_elements(em_levels) - 1; highest index
for i=0,hst do begin & scl[0,i]=em_levels[i] & scl[1,i]=em_levels[i] & endfor
lab=textoidl('n_{e} [cm^{-3}]')
if keyword_set(temp) then begin & lab=textoidl("T_{B} ")+ "[K]" & endif   
;
; Plot the scale bar
position=[.935,.15,.96,.80]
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
