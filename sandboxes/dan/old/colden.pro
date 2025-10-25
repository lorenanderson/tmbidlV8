pro colden,hi=hi,h2=h2,whii=whii,cgps=cgps,bar=bar,box1=box1,box2=box2,$
           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,dr21=dr21,bigh2=bigh2,$
           av=av,near=near,stats=stats,cygsize=cygsize,vmin=vmin,vmax=vmax,$
           cygx=cygx,more=more,circ=circ,boxs16=boxs16,cygcenter=cygcenter,$
           help=help,ps=ps
;+
; NAME: COLDEN
;       
;        ======================================================
;        Syntax:colden,hi=hi,h2=h2,whii=whii,cgps=cgps,bar=bar,
;                      xmin=xmin,xmax=xmax,box1=box1,help,
;                      bigh2=bigh2,av=av,near=near,$
;                      cygsize=cygsize,help=help,ps=ps
;        ======================================================
;
;   colden  calculate and plot proton column density contour for Cygnus OB2 
;   ------   region using LAB and CfA 1.2m data, OB stars from 
;            Kiminki et al (2007) with known velocities, OB stars from 
;            Drake et al (2015), and WISE HII regions
;         
;
;
;   KEYWORDS:  hi   - plot only the column density of HI (atomic hydrogen)
;              h2   - plot only the column density of H2 (molecular
;                     hydrogen)
;              whii - plot only WISE HII regions, not stars
;              cgps - plot emission contours from CGPS
;              bar  - draw a 50pc scale bar
;              box1  - draw a box for Prof Clemens' Cyg OB2 region
;              box2  - draw a box for Prof Clemens' 42 mosaic region
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              cygx - plot the entire Cyg X complex  
;              vmin - define minimum VLSR
;              vmax - define maximum VLSR
;              dr21 - plot pointing centers for DR21
;             bigh2 - plot only the column density of H2, but with low 
;                     pixel resolution (LAB resolution)
;                av - plot extinction, Av, instead of colden  
;              near - only consider Cyg OB2 (1 deg^2 circle)
;           cygsize - set the angular size of Cyg OB2 for near
;                     (default is 1 deg)  
;             stats - print some useful information
;            boxs16 - draw the range of boxes in Schneider et
;                        al 2016
;         cygcenter - set the center of the association [gl,gb]  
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
if Keyword_Set(help) then begin & get_help,'colden' & return & endif 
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
if ~keyword_set(cygsize) then cygsize=1.
;
; Set center of association (for use later)
if ~keyword_set(cygcenter) then cygcenter=[80.224456,0.78422334]
;
; Read in LAB data
fname='/data/hi/lab/lab.fit'
lab=mrdfits(fname,0,hdr,status=status,/silent)
;
; Define LAB longitude and latitude arrays
v=findgen(891) & v0=-4.586045262155e2 & dv = 1.030571969
v=v0+v*dv
gl0=1.800e2 & dl=-5.000e-1 & labgl=findgen(721) & labgl=gl0+labgl*dl
gb0=-9.000e1 & db=5.000e-1 & labgb=findgen(361) & labgb=gb0+labgb*db
;
viminhi=0
vimaxhi=890
if keyword_set(vmin) then begin 
    viminhi=min(where(abs(v - vmin) eq min(abs(v - vmin))))
 endif
if keyword_set(vmax) then begin
    vimaxhi=min(where(abs(v - vmax) eq min(abs(v - vmax))))
endif
; Take care of longitude (x) and latitude (y) ranges
if ~keyword_set(xmin) then begin & xmin=77.000 & endif
if ~keyword_set(xmax) then begin & xmax=83.000 & endif
if ~keyword_set(ymin) then begin & ymin=-2.000 & endif
if ~keyword_set(ymax) then begin & ymax=2.000 & endif
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750 & ymin=-4.00 & ymax=5.00
endif   
gl_idx=where(labgl ge xmin and labgl le xmax) & labgl=labgl[gl_idx] & nlabgl=n_elements(labgl)
gb_idx=where(labgb ge ymin and labgb le ymax) & labgb=labgb[gb_idx] & nlabgb=n_elements(labgb)
xmn=min(gl_idx) & ymn=min(gb_idx) ; max and min values are used for indexing 
;
; Make array for contour plot
nlab=make_array(nlabgl,nlabgb)
;
; Take care of scaling for each pixel (bzero and bscale given in header)
bzero=7.000e1 & bscale=2.500e-3
;
for i=0,nlabgl-1 do begin
    for j =0,nlabgb-1 do begin
       x=lab[xmn+i,ymn+j,*]     ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       spect=spect[viminhi:vimaxhi]
       sumspect=total(spect)
       whi=sumspect*dv ; integrate
       nlab[i,j]=whi   ; set pixel value to whi
       if keyword_set(near) and $
          sqrt((labgl[i]-cygcenter[0])^2+$
               (labgb[j]-cygcenter[1])^2) gt cygsize then nlab[i,j]=0
    endfor 
endfor
;
;Nhi=3.18e18*nlab ; conversion from W_HI to N_HI
Nhi=1.823e18*nlab
; see astro.uni-bonn.de/~uklein/teaching/ISM/InterstellarMedium.pdf eq 3.59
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
viminco=0
vimaxco=255
if keyword_set(vmin) then begin 
    viminco=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
 endif
if keyword_set(vmax) then begin
    vimaxco=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
endif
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
if keyword_set(h2) then begin ; used if only plotting H2
ncfa=make_array(nl,nb)     ; Array for contour
for i=0,nl-1 do begin
    for j =0,nb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       spect=spect[viminco:vimaxco] ; select desired velocity range
       sumspect=total(spect)    ; integrate
       wco=sumspect*dv
       ncfa[i,j]=wco
       if keyword_set(near) and $
          sqrt((gl[i]-cygcenter[0])^2+$
               (gb[j]-cygcenter[1])^2) gt cygsize then ncfa[i,j]=0
     endfor
 endfor
endif
if ~keyword_set(h2) then begin
ncfa=make_array(nlabgl,nlabgb) ; Array for contour-- same size as LAB
nums=make_array(nlabgl,nlabgb) ; helpful array to see how ncfa fills
;for i=0,nl-1 do begin
;    for j =0,nb-1 do begin
if keyword_set(cygx) then begin & nl=nl-3 & nb=nb-3 & endif
;for i=0,nl+2 do begin ; use +2 instead of -1 here to fill each LAB pixel evenly
;    for j =0,nb+2 do begin
for i=0,nl-1 do begin
   for j=0,nb-1 do begin
      x=mini[*,i+xmn,j+ymn]     ; grab velocities
      idx=where(x eq -32768, count)    ; identify invalid values
      spect=float(x)*bscale+bzero      ; convert to km/s
      if count ne 0 then spect[idx]=0  ; set invalid values to 0 
      spect=spect[viminco:vimaxco]     ; select desired velocity range
      sumspect=total(spect)            ; integrate
      wco=sumspect*dv
      ncfa[i/4,j/4]=ncfa[i/4,j/4] + wco*.0625
      nums[i/4,j/4]=nums[i/4,j/4] + 1 ; fill nums to see which pixels fill
      if keyword_set(near) and j le nb-1 and i le nl-1 then begin
         if sqrt((labgl[i/4]-cygcenter[0])^2+$
                 (labgb[j/4]-cygcenter[1])^2) gt cygsize then ncfa[i/4,j/4]=0
      endif
   endfor
endfor
endif
;
;
xco=2.e20 ; Value accepted in Heyer & Dame A&A paper
Nh2=xco*ncfa ; N_H2 = X_CO * W_CO
z=where(Nh2 lt 0.000) & Nh2[z]=0.000
;
;
; Now sum the proton contribution from HI and H2
;
Np=Nhi+2.*Nh2 ; N_protons = N_HI + 2*N_H2
plotgl = labgl & plotgb = labgb
if keyword_set(hi) then begin & Np=Nhi & endif
if keyword_set(h2) then begin & Np=2.*Nh2 & plotgl=gl & plotgb=gb & endif
if keyword_set(bigh2) then begin & Np=2.*Nh2 & endif
avfactor=2.21e+21 ; Guver & Ozel, 2009
if keyword_set(av) then begin & Np=Np/avfactor & endif
;
Nplot=Np
   
;print,Nplot

;   
;print,max(Np) & print,min(Np[where(Np gt 0)]) & print,avg(Np[where(Np gt 0)])
;
mn=min(Nplot) & mx=max(Nplot) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
if keyword_set(av) then levels=(mn-spacing)+findgen(lines)*spacing
;
colors=findgen(lines)*2.45 
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title = 'Proton Column Density in Cyg OB2'
if keyword_set(av) then begin & title = 'Extinction in Cyg OB2' & endif
if keyword_set(hi) then begin & title = title + ' (HI only)' & endif
if keyword_set(h2) then begin & title = title + ' (' + textoidl('H_{2} only)')  & endif
contour,Nplot,plotgl,plotgb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
  yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
  charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
;
if keyword_set(more) then begin
   labels=fltarr(n_elements(levels))+1
;   contour,Nplot,plotgl,plotgb,levels=levels,/overplot,/noerase,$
;           c_labels=labels,color=!red
   plotlevels=levels*10
   if keyword_set(hi) then begin
      idx=findgen(20)*5
      plotlevels=levels[idx]
   endif
   contour,Nplot,plotgl,plotgb,levels=plotlevels,/overplot,/noerase,$
           c_labels=labels,color=!red
endif
;
;
;
if keyword_set(stats) then begin
   print,avg(Nplot)
endif
;
;
; Plot emission contours from CGPS with cgps keyword
if keyword_set(cgps) then begin 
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
  c_levels=findgen(75)*13.5+5
  contour,reg2,l2,b2,levels=c_levels,/overplot,color=!white
  contour,reg2,l2,b2,levels=c_levels,/overplot,color=!white
  contour,reg3,l3,b3,levels=c_levels,/overplot,color=!white
  contour,reg4,l4,b4,levels=c_levels,/overplot,color=!white
  label='CGPS Radio Continuum Emission'
  al_legend,label,colors=!white,psym=0,/left_legend,/bottom,$
     background_color=!gray,charsize=1.5
endif
;
;
;
; Only plot stars from Kiminki et al and Wright et al if WISE isn't indicated
if ~keyword_set(whii) then begin  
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
syms,1,1,1
oplot,glong,glat,psym=8,color=!yellow
;
;
;
; Count how many stars are in box 1 (see definition of box1 below)
; Use algebra to find the slopes of the 4 lines defining the box, and
;     check that points are within these bounds
box1count = 0
for i=0,n_elements(glong)-1 do begin
   if glat[i] gt (.738294*glong[i] - 58.3361) && $
      glat[i] lt (.733932*glong[i] - 57.7690) && $
      glat[i] gt (-1.35822*glong[i] + 109.852) && $
      glat[i] lt (-1.35874*glong[i] + 110.175) then begin
      box1count = box1count + 1
      ;print,mt91[i]
   endif
endfor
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
;
overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
for i=0,nw-1 do begin ; Kiminki data
    num=mt91w[i]
    for j=0,n-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
        if mt91[j] eq num then begin & overlap[i]=1 & endif
   endfor
endfor
;
onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
oplot,glongw,glatw,psym=8,color=!red
endif 
;
;
; Add these stars to the count for box1
for i=0,n_elements(glongw)-1 do begin
   if glatw[i] gt (.738294*glongw[i] - 58.3361) && $
      glatw[i] lt (.733932*glongw[i] - 57.7690) && $
      glatw[i] gt (-1.35822*glongw[i] + 109.852) && $
      glatw[i] lt (-1.35874*glongw[i] + 110.175) then begin
      box1count = box1count + 1
   endif
endfor
;
;
;
; Read and plot WISE HII regions on contour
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
;
;
; Identify HII regions in Clemens' box2
box2cond=where(glat lt (glong*.751199 - 60.0636) and $
               glat gt (glong*.781372 - 64.0415) and $
               glat lt (glong*(-1.30529) + 108.320) and $
               glat gt (glong*(-1.30505) + 105.725))
;
;
; Draw 50 pc par if keyword is passed
if keyword_set(bar) then begin
;   dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012))
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,80.25,.25,theta,'50 pc',charsize=1.5,charthick=2.0,$
              thick=2.0,color=!white
endif
;
;
;
; Draw a box around Prof. Clemens'Cyg OB2 region
if keyword_set(box1) then begin
   nrows = 4 ; set number of rows
   ras=make_array(3,nrows) & decs=make_array(2,nrows) ; create arrays for
                                                  ;storing ra/dec coordinates
   gls=fltarr(nrows) & gbs=fltarr(nrows) ; create arrays for
                                         ;storing gl/gb coordinates
   ; Enter coodrinates
   ras[0,0] = 20 & ras[1,0] = 31 & ras[2,0] = 52
   ras[0,1] = 20 & ras[1,1] = 31 & ras[2,1] = 52
   ras[0,2] = 20 & ras[1,2] = 32 & ras[2,2] = 48
   ras[0,3] = 20 & ras[1,3] = 32 & ras[2,3] = 48
   decs[0,0] = 41 & decs[1,0] = 22.5
   decs[0,1] = 41 & decs[1,1] = 32.5
   decs[0,2] = 41 & decs[1,2] = 32.5
   decs[0,3] = 41 & decs[1,3] = 22.5
   ; Set the box parameters
   box1clr=!green & box1thk=7
   ; Convert ra,dec to gl,gb and store in gls,gbs
   for i=0,nrows - 1 do begin
      glactc,ten(ras[0,i],ras[1,i],ras[2,i]),ten(decs[0,i],decs[1,i]),2000,gl,gb,1
      gls[i] = gl & gbs[i] = gb 
   endfor
   ; Draw the box
   for i=0,nrows - 2 do begin
      plots,gls[i],gbs[i] & plots,gls[i+1],gbs[i+1],/continue,thick=box1thk,color=box1clr
   endfor
   plots,gls[nrows-1],gbs[nrows-1] & plots,gls[0],gbs[0],/continue,thick=box1thk,color=box1clr
   ;print,"There are ", box1count, " stars in the region"
   ; There are 33 stars in the region
endif
;
;
;
; Draw a box around Prof. Clemens' 42 mosaic region
if keyword_set(box2) then begin
   nrows = 8 ; set number of rows
   ras=make_array(3,nrows) & decs=make_array(2,nrows) ; create arrays for
                                ;                       storing ra/dec coords
   gls=fltarr(nrows) & gbs=fltarr(nrows) ; create arrays for storing gl/gb
                                         ;  coordinates
   ; Enter coodrinates
   ras[0,0] = 20 & ras[1,0] = 35 & ras[2,0] = 45
   ras[0,1] = 20 & ras[1,1] = 35 & ras[2,1] = 45
   ras[0,2] = 20 & ras[1,2] = 35 & ras[2,2] = 45
   ras[0,3] = 20 & ras[1,3] = 39 & ras[2,3] = 0
   ras[0,4] = 20 & ras[1,4] = 42 & ras[2,4] = 15
   ras[0,5] = 20 & ras[1,5] = 42 & ras[2,5] = 15
   ras[0,6] = 20 & ras[1,6] = 42 & ras[2,6] = 15
   ras[0,7] = 20 & ras[1,7] = 39 & ras[2,7] = 0
   decs[0,0] = 41 & decs[1,0] = 28
   decs[0,1] = 42 & decs[1,1] = 15
   decs[0,2] = 43 & decs[1,2] = 2
   decs[0,3] = 43 & decs[1,3] = 2
   decs[0,4] = 43 & decs[1,4] = 2
   decs[0,5] = 42 & decs[1,5] = 15
   decs[0,6] = 41 & decs[1,6] = 28
   decs[0,7] = 41 & decs[1,7] = 28
   ; Set parameters for box
   box2clr=!magenta & box2thk=7
   ; Convert ra,dec to gl,gb and store them in gls,gbs
   for i=0,nrows - 1 do begin
      glactc,ten(ras[0,i],ras[1,i],ras[2,i]),ten(decs[0,i],decs[1,i]),2000,$
             gl,gb,1
      gls[i] = gl & gbs[i] = gb
   endfor
   ;
   ; Draw the box
   ; Use equations, derived from gls and gbs values, to plot lines
   lrange1=findgen(2)*1.25275 + 80.626553 & b1=.751166*lrange1-60.0609
   lrange2=findgen(2)*.722397 + 81.879311 & b2=-1.30530*lrange2 + 108.321
   lrange3=findgen(2)*1.23451 + 81.367197 & b3=.781365*lrange3 - 64.0409
   lrange4=findgen(2)*.740639 + 80.626553 & b4=-1.30498*lrange4 + 105.719
   oplot,lrange1,b1,thick=box2thk,color=box2clr
   oplot,lrange2,b2,thick=box2thk,color=box2clr
   oplot,lrange3,b3,thick=box2thk,color=box2clr
   oplot,lrange4,b4,thick=box2thk,color=box2clr
endif
;
;
;
; If keyword is passed, then plot the DR21 pointing centers
if keyword_set(dr21) then begin
   ; Read in table of locations
   fname='/home/danryb/Cygnus/data/DR21CygX.dat' & data=' ' 
   read_table, fname, data=data, /silent
   field=data.field
   rah=data.rah
   ram=data.ram
   ras=data.ras
   decd=data.decd
   decm=data.decm
   decs=data.decs
   note=data.note
   ; Convert ra,dec to gl,gb
   dr21ra = tenv(rah, ram, ras) & dr21dec = tenv(decd, decm, decs)
   glactc, dr21ra, dr21dec, 2000., dr21gl, dr21gb, 1
   ;
   ; Remove duplicate coordinates. Store the 42 points in dr21gls,dr21gbs
   dr21gls=fltarr(42)+1 & dr21gbs=fltarr(42)
   ; Also store the field names and notes
   fields=strarr(42) & notes=strarr(42)
   for i=0,n_elements(dr21gl) - 1 do begin
      diff=abs(dr21gls-dr21gl[i])
      if where(diff lt .0001) eq -1 then begin
         lowest=min(where(dr21gls eq 1))
         dr21gls[lowest]=dr21gl[i]
         dr21gbs[lowest]=dr21gb[i]
         fields[lowest]=field[i]
         notes[lowest]=note[i]
      endif
   endfor
   ; Plot the 42 points as pluses
   syms,5,3,0
   oplot,dr21gls,dr21gbs,psym=8,color=!green
   ; Identify and replot the most interesting points
   ;minl=81.74 & maxl=82 & minb=0.6 & maxb=0.9 ; for DR21-23, DR21-24,$
   ;   and DR21-32
   minl=81.40 & maxl=81.5 & minb=0.70 & maxb=0.75 ; for DR21-41
   ;minl=81.88 & maxl=81.94 & minb=0.13 & maxb=0.20 ; for DR21-2
   idx=where(dr21gls gt minl and dr21gls lt maxl)
   narrowdr21gl=dr21gls[idx] & narrowdr21gb=dr21gbs[idx]
   narrowfields=fields[idx] & narrownotes=notes[idx]
   idx=where(narrowdr21gb gt minb and narrowdr21gb lt maxb)
   narrowdr21gl=narrowdr21gl[idx] & narrowdr21gb=narrowdr21gb[idx]
   narrowfields=narrowfields[idx] & narrownotes=narrownotes[idx]
   oplot,[narrowdr21gl],[narrowdr21gb],psym=8,color=!magenta
;   print,narrowfields
;   print,narrownotes
;   xyouts,81.828728,0.55,"DR21-24",charsize=1.5,charthick=2,$
;     color=!black,alignment=0.5
;   xyouts,81.7,0.8,"DR21-32",charsize=1.5,charthick=2,color=!black
;   xyouts,82.05,0.72,"DR21-23",charsize=1.5,charthick=2,color=!black,$
;      alignment=1.0
;   xyouts,81.3106,.692546,"DR21-41",charsize=1.5,charthick=2,color=!black
;   xyouts,82.0279,0.134782,"DR21-2",charsize=1.5,charthick=2,color=!black,$
;      alignment=1.0
endif
;
;; Draw the box defining Figure 4 in Wright's paper
;glwright=[80.122090,79.491475,80.300141,80.921086,80.122090]
;gbwright=[0.064576656,0.91633321,1.5048538,0.66593871,0.064576656]
;for i=0,n_elements(glwright)-2 do begin
;   plots,glwright[i],gbwright[i] & plots,glwright[i+1],gbwright[i+1],/continue
;endfor
;
if keyword_set(boxs16) then begin
   ; Do boxes 3-1 and 3-2
   ra3low=tenv(20,32,0)
   dec3low=tenv(41,20,0)
   dec3high=tenv(41,50,0)
   ra3high=tenv(20,38,0)
   ra3mid=tenv(20,35.5,0)
   dec3midlow=tenv(41,20,0)
   dec3midhigh=tenv(41,50,0)
   ; Convert to gl,gb
   glactc,ra3low,dec3low,2000,gl3_1,gb3_1,1
   glactc,ra3low,dec3high,2000,gl3_2,gb3_2,1
   glactc,ra3high,dec3high,2000,gl3_3,gb3_3,1
   glactc,ra3high,dec3low,2000,gl3_4,gb3_4,1
   glactc,ra3mid,dec3midlow,2000,gl3_mid1,gb3_mid1,1
   glactc,ra3mid,dec3midhigh,2000,gl3_mid2,gb3_mid2,1
   ; Draw the big box
   plots,gl3_1,gb3_1 & plots,gl3_2,gb3_2,/continue,thick=3,color=!white
   plots,gl3_2,gb3_2 & plots,gl3_3,gb3_3,/continue,thick=3,color=!white
   plots,gl3_3,gb3_3 & plots,gl3_4,gb3_4,/continue,thick=3,color=!white
   plots,gl3_4,gb3_4 & plots,gl3_1,gb3_1,/continue,thick=3,color=!white
   ; Draw the line separting 3-1 and 3-2
   plots,gl3_mid1,gb3_mid1 & plots,gl3_mid2,gb3_mid2,/continue,thick=3,$
                                   color=!white
   
   dec2low=tenv(40,45,0)
   dec2high=tenv(41,16.5,0)
   ra2low=tenv(20,33,0)
   ra2high=tenv(20,36,0)

   glactc,ra2low,dec2low,2000,gl2_1,gb2_1,1
   glactc,ra2low,dec2high,2000,gl2_2,gb2_2,1
   glactc,ra2high,dec2high,2000,gl2_3,gb2_3,1
   glactc,ra2high,dec2low,2000,gl2_4,gb2_4,1   
   
   plots,gl2_1,gb2_1 & plots,gl2_2,gb2_2,/continue,thick=3,color=!white
   plots,gl2_2,gb2_2 & plots,gl2_3,gb2_3,/continue,thick=3,color=!white
   plots,gl2_3,gb2_3 & plots,gl2_4,gb2_4,/continue,thick=3,color=!white
   plots,gl2_4,gb2_4 & plots,gl2_1,gb2_1,/continue,thick=3,color=!white

   box31lab="Box 3-1"
   box32lab="Box 3-2"
   box22lab="Box 2-2"
   xyouts,81.05,0.6,box31lab,orientation=52.5,charsize=1.5,charthick=2,$
          color=!white
   xyouts,80.65,1.13,box32lab,orientation=52.5,charsize=1.5,charthick=2,$
          color=!white
   xyouts,79.82,0.28,box22lab,orientation=52.5,charsize=1.5,charthick=2,$
          color=!white
endif   

if keyword_set(circ) then $
   tvcircle,cygsize,cygcenter[0],cygcenter[1],!green,/data,thick=8




; Make a legend
color=!black
if keyword_set(ps) then color=!gray
syms,1,1,1
v=textoidl('V_{LSR}')
known='Stars with known '+v
unknown='Stars without known '+v
wise='WISE HII Regions'
al_legend,[known,unknown,wise],colors=[!yellow,!red,!blue,!white],psym=[8,8,8],$
    /left_legend,/bottom,background_color=color,charsize=1.5
;
;
; Make a scale bar by creating a contour of levels and plotting it
; atop the existing contour
scl=make_array(2,lines)
; Find the highest index, hst, in levels in the displayed contour
;   (since there is a  buffer of a few levels between the max value
;   and the max of levels)
hst=max(where(abs(levels-mx) eq min(abs(levels-mx))))
; Start at index 1 because levels starts 1 level below the min value
;   on the contour
if keyword_set(av) then begin
   for i=0,lines-1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
   endif
if ~keyword_set(av) then begin
   for i=1,hst+1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
endif
lab=textoidl('N_{p} [cm^{-2}]')
if keyword_set(av) then lab=textoidl('A_{V}')
;
; Plot the scale bar
; First adjust the position of the bar based on the x and y ranges
p1=.935
if abs(abs(xmax-xmin)-abs(ymax-ymin)) lt 1e-3 then begin & p1=.7 & endif
if abs(abs(abs(xmax-xmin)/abs(ymax-ymin))-(4./3.)) lt 1e-3 then begin
   p1=.865
endif
if abs(abs(abs(xmax-xmin)/abs(ymax-ymin))-(2./3.)) lt 1e-3 then begin
   p1=.525
endif
;
position = [p1,.15,p1+.025,.79]
contour,scl,findgen(2),levels,/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,$
        /ystyle,yticks=4,yrange=[mn,mx],ytickv=ticks
;
;
; Write label for scale bar
xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
       /normal,orientation=270
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
