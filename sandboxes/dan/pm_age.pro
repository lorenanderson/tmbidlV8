pro pm_age,vel=vel,pm=pm,agemin=agemin,agemax=agemax,xmin=xmin,xmax=xmax,$
           ymin=ymin,ymax=ymax,tline=tline,lmin=lmin,lmax=lmax,$
           bmin=bmin,bmax=bmax,vmax=vmax,vmin=vmin,dmax=dmax,dmin=dmin,$
           prmmin=prmmin,prmmax=prmmax,vplotonly=vplotonly,help=help,ps=ps
;+
; NAME:
;       PM_AGE
;
;            ==========================================================
;            Syntax: pm_age,v=v,pm=pm,agemin=agemin,agemax=agemax,
;                           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                           tline=tline
;            ==========================================================
;
;   pm_age  plot the relationship between either the 
;   ------    distance or the pm velocity (with keyword v)
;             of the OB stars in Cyg OB2 along with the
;             stars in the specified age range  
;
;
;   KEYWORDS:  VEL - plot velocity vs age
;               PM - plot proper motion vs age  
;           AGEMIN - set the minimum age for the stars to be plotted
;           AGEMAX - set the maximum age for the stars to be plotted
;             XMIN - \
;             XMAX -  \  Define the normal 
;             YMIN -  /  plotting parameters for 
;             YMAX - /   age vs distance (or velocity) plot
;             LMIN - \
;             LMAX -  \  Define the normal 
;             BMIN -  /  plotting parameters for 
;             BMAX - /   plot of stars
;             VMIN - minimum pm velocity
;             VMAX - maximum pm velocity
;             DMIN - minimum distance in pc [31.5,106.4]
;             DMAX - maximum distance in pc [31.5,106.4]
;           PRMMIN - minimum pm 
;           PRMMAX - maximum pm 
;            TLINE - draw a linear trendline on the plot
;             HELP - get syntax help
;               PS - creates .ps file 
;
;
; MODIFICATION HISTORY:
;
; V8.0  02  Aug 2016 drr  
;       04  Aug 2016 drr added keyword /mid
;
;-
;

on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'pm_age' & return & endif
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
erase
;
if ~keyword_set(vplotonly) then begin
   oldpmulti=!p.multi
   oldpos=!p.position
   olderase=!p.noerase
   ptop1=[0.10,0.52,0.45,0.92]
   ptop2=[0.60,0.52,0.90,0.92]
   pbot=[0.10,0.10,0.90,0.40]
   !p.multi=[0,2,2]
   !p.noerase=1
endif
;
if ~keyword_set(agemin) then agemin=0.00
if ~keyword_set(agemax) then agemax=10.00001
;
; Table of pm velocities, distances, ages  for stars in DANCe paper
;fname='/home/danryb/Cygnus/data/ProperMotions/pmoriginsUPDATED.dat'
fname='/home/danryb/Cygnus/data/ProperMotions/pmoriginsUPDATED2.dat'
data=' ' 
read_table, fname, data=data, /silent
mt91=data.mt91 & mt91=ulong(mt91)
pmra=data.pmra
pmdec=data.pmdec
prm=data.pm
vpmra=data.vpmra
vpmdec=data.vpmdec
vpm=data.vpm
age=data.age
distance=data.distance
angle=data.angle
gl=data.gl
gb=data.gb
gl_origin=data.gl_origin
gb_origin=data.gb_origin
;
if keyword_set(agemin) then begin
   gtage=where(age gt agemin)
   mt91=mt91[gtage]
   pmra=pmra[gtage]
   pmdec=pmdec[gtage]
   prm=prm[gtage]
   vpmra=vpmra[gtage]
   vpmdec=vpmdec[gtage]
   vpm=vpm[gtage]
   age=age[gtage]
   distance=distance[gtage]
   angle=angle[gtage]
   gl=gl[gtage]
   gb=gb[gtage]
   gl_origin=gl_origin[gtage]
   gb_origin=gb_origin[gtage]
endif
;
if keyword_set(agemax) then begin
   ltage=where(age lt agemax)
   mt91=mt91[ltage]
   pmra=pmra[ltage]
   pmdec=pmdec[ltage]
   prm=prm[ltage]
   vpmra=vpmra[ltage]
   vpmdec=vpmdec[ltage]
   vpm=vpm[ltage]
   age=age[ltage]
   distance=distance[ltage]
   angle=angle[ltage]
   gl=gl[ltage]
   gb=gb[ltage]
   gl_origin=gl_origin[ltage]
   gb_origin=gb_origin[ltage]
endif
;
if ~keyword_set(vmin) then vmin=min(vpm)
if ~keyword_set(vmax) then vmax=max(vpm)
vrange=where(vpm ge vmin and vpm le vmax)
mt91=mt91[vrange]
pmra=pmra[vrange]
pmdec=pmdec[vrange]
prm=prm[vrange]
vpmra=vpmra[vrange]
vpmdec=vpmdec[vrange]
vpm=vpm[vrange]
age=age[vrange]
distance=distance[vrange]
angle=angle[vrange]
gl=gl[vrange]
gb=gb[vrange]
gl_origin=gl_origin[vrange]
gb_origin=gb_origin[vrange]
;
if ~keyword_set(dmin) then dmin=min(distance)
if ~keyword_set(dmax) then dmax=max(distance)
drange=where(distance ge dmin and distance le dmax)
mt91=mt91[drange]
pmra=pmra[drange]
pmdec=pmdec[drange]
prm=prm[drange]
vpmra=vpmra[drange]
vpmdec=vpmdec[drange]
vpm=vpm[drange]
age=age[drange]
distance=distance[drange]
angle=angle[drange]
gl=gl[drange]
gb=gb[drange]
gl_origin=gl_origin[drange]
gb_origin=gb_origin[drange]
;
if ~keyword_set(prmmin) then prmmin=min(prm)
if ~keyword_set(prmmax) then prmmax=max(prm)
pmrange=where(prm ge prmmin and prm le prmmax)
mt91=mt91[pmrange]
pmra=pmra[pmrange]
pmdec=pmdec[pmrange]
prm=prm[pmrange]
vpmra=vpmra[pmrange]
vpmdec=vpmdec[pmrange]
vpm=vpm[pmrange]
age=age[pmrange]
distance=distance[pmrange]
angle=angle[pmrange]
gl=gl[pmrange]
gb=gb[pmrange]
gl_origin=gl_origin[pmrange]
gb_origin=gb_origin[pmrange]
;
npm=n_elements(mt91)
;
plotvar=distance
ytitle='Distance (pc)'
;
if keyword_set(vel) then begin
   plotvar=vpm
   ytitle=textoidl('V_{2D} (kms^{-1})')
endif 
if keyword_set(pm) then begin
   plotvar=prm 
   ytitle=textoidl('\mu [mas/yr]')
endif
;
syms,1,1,1
xtitle='Age (Myr)'
if ~keyword_set(xmin) then xmin=0
if ~keyword_set(xmax) then xmax=max(age)
if ~keyword_set(ymin) then ymin=0
if ~keyword_set(ymax) then ymax=max(plotvar)*1.1
;
if ~keyword_set(vplotonly) then !p.position=pbot
plotxmin=agemin;max([0,(agemin-0.25*(agemax-agemin))])
plotxmax=agemax;min([10,(agemax+0.25*(agemax-agemin))])
plot,age,plotvar,psym=8,$
     xrange=[plotxmin,plotxmax],yrange=[ymin,ymax],$
     xtitle=xtitle,ytitle=ytitle,$
     charsize=2,charthick=2,thick=2,$
     /xstyle,/ystyle
;
if keyword_set(tline) then begin
   lsrslope=poly_fit(age,plotvar,1)
   x=findgen(11)
   oplot,x,x*lsrslope[1]+lsrslope[0]

   print,lsrslope[1],lsrslope[0]
;   print,avg(plotvar)
;   print,avg(age)
;   print,n_elements(where(age le 0))
;   print,plotvar[(where(age le 0))]
;   print,n_elements(where(age ge 10))
;   print,plotvar[(where(age ge 10))]
endif
;
if ~keyword_set(vplotonly) then begin
   !p.position=ptop1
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
   def_l=(findgen(1024)-513)*dl
   def_b=(findgen(1024)-513)*db ; to simplify typing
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
   nan2=where(~finite(reg2)) & reg2[nan2]=0
   nan3=where(~finite(reg3)) & reg3[nan3]=0
   nan4=where(~finite(reg4)) & reg4[nan4]=0
   nan5=where(~finite(reg5)) & reg5[nan5]=0
   nan6=where(~finite(reg6)) & reg6[nan6]=0
   nan7=where(~finite(reg7)) & reg7[nan7]=0
   nan8=where(~finite(reg8)) & reg8[nan8]=0
   nan9=where(~finite(reg9)) & reg9[nan9]=0
   nan10=where(~finite(reg10)) & reg10[nan10]=0
   ; Then, using the optically thin limit (e.g. T_b=T_e*tau), tau=T_b/T_e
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
   ;      EM=Integral(n_e^2 ds) = n_e^2 * L,  
   ;      where L is the path length through the nebula 
   ;
   ;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   ;theta=4.9999994e-03 ; angle of a pixel in degrees
   theta=0.0092409652           ; calulated using ra and dec-- NOT gl,gb
   theta=theta/!radeg           ; angle in radians
   pxsz=dist*tan(theta)         ; width of an individual pixel in pc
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
   all=[n_e1,n_e2,n_e3,n_e4,n_e5,n_e6,n_e7,n_e8,n_e9,n_e10]
   mx=max(all)
   mn=min(all[where(all gt 0)])
   em_levels=findgen(50)*mx/50+mn
   ;
   if Keyword_Set(log) then begin & $
      em_levels=10^(findgen(50)/49.*alog10(mx)) + mn & endif
   em_colors=findgen(50)*5
   ;
   ; Take care of longitude (x) and latitude (y) ranges and titles
   if ~keyword_set(lmin) then lmin=79.5 ;79.675
   if ~keyword_set(lmax) then lmax=81   ;80.675
   if ~keyword_set(bmin) then bmin=1e-13 ;0.25
   if ~keyword_set(bmax) then bmax=1.5   ;1.25
   xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
   ;
   contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,xrange=[lmax,lmin], $
           c_colors=em_colors,yrange=[bmin,bmax],xtitle=xlab,ytitle=ylab,$
           charsize=1.5,/isotropic,/fill,charthick=2.5
   contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e5,l5,b5,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e6,l6,b6,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e7,l7,b7,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e8,l8,b8,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e9,l9,b9,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e10,l10,b10,levels=em_levels,/overplot,c_colors=em_colors,/fill
   ;
   ; Fix axes
   axis,xaxis=0,xrange=[lmax,lmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[lmax,lmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[bmax,bmin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[bmax,bmin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   ;
   fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
   read_table, fname, data=data, /silent
   mt91all=data.mt91
   nall=n_elements(mt91all)
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   age=data.age
   ra=tenv(rah,ram,ras) & dec=tenv(decd,decm,decs)
   glactc,ra,dec,2000,glall,gball,1
   ;
   overlap=fltarr(nall)
   for i=0,nall-1 do begin
      for j=0,npm-1 do begin
         if mt91all[i] eq mt91[j] then overlap[i]=1
      endfor
   endfor
   ;
   notoverlap=where(overlap ne 1)
   mt91all=mt91all[notoverlap]
   glall=glall[notoverlap]
   gball=gball[notoverlap]
   age=age[notoverlap]
   ;
   agerange=where(age gt agemin and age lt agemax)
   mt91all=mt91all[agerange]
   glall=glall[agerange]
   gball=gball[agerange]
   age=age[agerange]
   ;
   syms,1,1,1
   if n_elements(glall) ge 1 then oplot,[glall],[gball],psym=8,color=!red
   oplot,gl,gb,psym=8,color=!yellow
   ;
   !p.position=ptop2
   lvals=[gl_origin,gl,glall]
   lmax=min([max(lvals),92])
   lmin=min(lvals)
   bvals=[gb_origin,gb,gball]
   bmax=min([max(bvals),10])
   bmin=min(bvals)
   ;
   range=max([lmax-lmin,bmax-bmin])
   diff=(range/2.0)*1.15
   lmid=avg([lmin,lmax])
   bmid=avg([bmin,bmax])
   bmin=bmid-diff
   bmax=bmid+diff
   lmin=lmid-diff
   lmax=lmid+diff
   ;
   contour,n_e1,l1,b1,levels=em_levels,/xstyle,/ystyle,xrange=[lmax,lmin], $
           c_colors=em_colors,yrange=[bmin,bmax],xtitle=xlab,ytitle=ylab,$
           charsize=1.5,/isotropic,/fill,charthick=2.5
   contour,n_e2,l2,b2,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e3,l3,b3,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e4,l4,b4,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e5,l5,b5,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e6,l6,b6,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e7,l7,b7,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e8,l8,b8,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e9,l9,b9,levels=em_levels,/overplot,c_colors=em_colors,/fill
   contour,n_e10,l10,b10,levels=em_levels,/overplot,c_colors=em_colors,/fill
   ;
   axis,xaxis=0,xrange=[lmax,lmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[lmax,lmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[bmax,bmin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[bmax,bmin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   ;
   for i=0,npm-1 do begin
      newlpt=gl_origin[i]
      newbpt=gb_origin[i]
      vskycolor=!green
      point1=[gl[i],newlpt] & point2=[gb[i],newbpt]
      oplot,point1,point2,color=vskycolor
      origincolor=!white
      oplot,[newlpt],[newbpt],psym=7,symsize=2,thick=4,color=origincolor
   endfor
   ;
   if n_elements(glall) ge 1 then oplot,[glall],[gball],psym=8,color=!red
   oplot,gl,gb,psym=8,color=!yellow
   ;
   !p.multi=oldpmulti
   !p.position=oldpos
   !p.noerase=olderase
endif
;
if Keyword_Set(ps) then printoff
;
return
end

