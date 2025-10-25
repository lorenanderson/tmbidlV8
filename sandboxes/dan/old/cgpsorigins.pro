pro cgpsorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minne=minne,help=help,ps=ps
;+
; NAME: CGPSORIGINS
;       
;        =========================================================
;        Syntax:cgpsorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       help=help,ps=ps
;        =========================================================
;
;   cgpsorigins - plot where the stars with proper motions in Cyg OB2
;   -------   originate from
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;             dense - plot only the stars coming from the densest ne
;                       regions in the CGPS
;             minne - minimum electron density to qualify a regions as high
;                       density. The default is 200 cm^-3. Must be used
;                       with dense keyword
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
if Keyword_Set(help) then begin & get_help,'cgpsorigins' & return & endif 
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
   endfor
endfor
;
age=age[overlap]
mass=mass[overlap]
sptype=sptype[overlap]
;
;
;
;
;
propmo_count = 0 ; keep track of how many stars with proper motion data
;
plotgl=fltarr(npm) & plotgb=fltarr(npm)
plotpmra=fltarr(npm) & plotpmdec=fltarr(npm)
plotglnewra=fltarr(npm) & plotgbnewra=fltarr(npm)
plotglnewdec=fltarr(npm) & plotgbnewdec=fltarr(npm)
plotvrad=fltarr(npm)
plotmt91=fltarr(npm)
;
for i=0,npm-1 do begin
         idx=min(where(plotpmdec eq 0));min(where(plotvrad eq 0))
         plotmt91[idx]=mt91pm[i]
         plotgl[idx]=glongpropmo[i] & plotgb[idx]=glatpropmo[i]
         plotpmra[idx]=pmra[i] & plotpmdec[idx]=pmdec[i]
         vscale=1
         newra=ra[i]*15 + vscale*pmra[i]/3600. & newdec=dec[i] + vscale*pmdec[i]/3600.
         euler,newra,dec[i],newglra,newgbra,1
         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
         euler,ra[i]*15,newdec,newgldec,newgbdec,1
         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
endfor
;
;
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
plot,plotgl,plotgb,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
     title="Velocities in Cyg OB2",xtitle="Galactic Latitude",$
     ytitle="Galactic Longitude",charsize=2,charthick=2,psym=8,/xstyle,/ystyle
;
;
;
;
; Read in and plot (as contours) CGPS continuum emission data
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
;      Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
tau1=reg1/T_e
tau2=reg2/T_e
tau3=reg3/T_e
tau4=reg4/T_e
;
; Now divide tau by b. This will isolate EM 
EM1=tau1/b
EM2=tau2/b
EM3=tau3/b
EM4=tau4/b
;
allEM=[EM1,EM2,EM3,EM4]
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
;
;
all=[n_e1,n_e2,n_e3,n_e4]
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
contour,n_e1,l1,b1,levels=em_levels,/overplot,c_colors=em_colors
contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors
contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors
contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors
alln_e=[n_e1,n_e2,n_e3,n_e4] & alll=[l1,l2,l3,l4] & allb=[b1,b2,b3,b4]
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
scale=1e3
scale=scale*age
;
; Plot lines showing the velocity across the sky, vra+vdec
count=0 ; to keep track of how many stars aren't on the plot
totaldensecount=0 ; to keep track of how many stars are on the plot with dense keyword
threshhold_ne=200                              ;\ 
if keyword_set(minne) then threshhold_ne=minne ; \-> used to set minimum density 
for i=0,npm -1 do begin
      newlpt=plotgl[i] - (plotglnewdec[i]-plotgl[i])*scale[i] - (plotglnewra[i]-plotgl[i])*scale[i]
      newbpt=plotgb[i] - (plotgbnewdec[i]-plotgb[i])*scale[i] - (plotgbnewra[i]-plotgb[i])*scale[i]
      vskycolor=!green
      case keyword_set(dense) of
         0: begin
            if (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax) then begin
            plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
            endif else begin
               count=count+1
            endelse
            end
         1: begin
            densecount=0
            near_ne_avg=0
            nearlmax=newlpt + 0.2 & nearlmin=newlpt - 0.2
            nearbmax=newbpt + 0.2 & nearbmin=newbpt -0.2
            l1idx=where(l1 lt nearlmax and l1 gt nearlmin)
            b1idx=where(b1 lt nearbmax and b1 gt nearbmin)
            l1near=l1[l1idx] & b1near=b1[b1idx]
            n_e1near=n_e1[min(l1idx):max(l1idx),min(b1idx):max(b1idx)]
            if (n_elements(l1near) gt 1 and n_elements(b1near) gt 1) then begin
               ;contour,n_e1near,l1near,b1near,levels=em_levels,/overplot,c_colors=!red
               densecount=densecount+1
               near_ne_avg=near_ne_avg+avg(n_e1near)
            endif
            ;
            l2idx=where(l2 lt nearlmax and l2 gt nearlmin)
            b2idx=where(b2 lt nearbmax and b2 gt nearbmin)
            l2near=l2[l2idx] & b2near=b2[b2idx]
            n_e2near=n_e2[min(l2idx):max(l2idx),min(b2idx):max(b2idx)]
            if (n_elements(l2near) gt 1 and n_elements(b2near) gt 1) then begin
               ;contour,n_e2near,l2near,b2near,levels=em_levels,/overplot,c_colors=!red
               densecount=densecount+1
               near_ne_avg=near_ne_avg/densecount+avg(n_e2near)/densecount
            endif
            ;
            l3idx=where(l3 lt nearlmax and l3 gt nearlmin)
            b3idx=where(b3 lt nearbmax and b3 gt nearbmin)
            l3near=l3[l3idx] & b3near=b3[b3idx]
            n_e3near=n_e3[min(l3idx):max(l3idx),min(b3idx):max(b3idx)]
            if (n_elements(l3near) gt 1 and n_elements(b3near) gt 1) then begin
               ;contour,n_e3near,l3near,b3near,levels=em_levels,/overplot,c_colors=!red
               densecount=densecount+1
               near_ne_avg=near_ne_avg/densecount+avg(n_e3near)/densecount
            endif
            ;
            l4idx=where(l4 lt nearlmax and l4 gt nearlmin)
            b4idx=where(b4 lt nearbmax and b4 gt nearbmin)
            l4near=l4[l4idx] & b4near=b4[b4idx]
            n_e4near=n_e4[min(l4idx):max(l4idx),min(b4idx):max(b4idx)]
            if (n_elements(l4near) gt 1 and n_elements(b4near) gt 1) then begin
               ;contour,n_e4near,l4near,b4near,levels=em_levels,/overplot,c_colors=!red
               densecount=densecount+1
               near_ne_avg=near_ne_avg/densecount+avg(n_e4near)/densecount
            endif
            if (densecount gt 0 and $
                (newlpt gt xmin and newlpt lt xmax and newbpt gt ymin and newbpt lt ymax))$
            then begin
               ;totaldensecount=totaldensecount+1
               if near_ne_avg gt threshhold_ne then begin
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
   fmt='(a9,1x,i3,1x,a44,1x,i4,1x,a5)'
   print,"There are",totaldensecount,$
         "stars originating from regions with n_e over",$
         threshhold_ne,"cm^-3",format=fmt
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
