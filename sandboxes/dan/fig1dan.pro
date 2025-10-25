pro fig1dan,hii=hii,stars=stars,co=co,cgps=cgps,bar=bar,$
            xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            zoom=zoom,vhiimax=vhiimax,vhiimin=vhiimin,$
            two=two,three=three,four=four,five=five,$
            six=six,seven=seven,eight=eight,cygx=cygx,$
            poster=poster,ov=ov,xray=xray,$
            allx=allx,title=title,xticks=xticks,help=help,ps=ps
;+
; NAME: FIG1DAN
;       
;     ========================================================
;     Syntax: fig1dan,hii=hii,stars=stars,co=co,cgps=cgps,bar=bar,$
;                     xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                     zoom=zoom,vhiimax=vhiimax,vhiimin=vhiimin,$
;                     two=two,three=three,four=four,five=five,$
;                     six=six,seven=seven,eight=eight,cygx=cygx,$
;                     poster=poster,ov=ov,xray=xray,$
;                     allx=allx,title=title,help=help,xticks=xticks,ps=ps
;     ========================================================
;
;   fig1dan    Make a pretty map of Cyg OB2/CygX for Figure 1 of the
;   -------       paper
;
;   KEYWORDS:   hii - plot WISE HII regions
;              cgps - plot stars from Wright et al. (2015)
;              cgps - plot emission contours from CGPS
;                co - plot emission contours from CfA telescope
;               bar - draw a 50pc scale bar
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              zoom - 2x1.5p dentered on (80,075)
;               two -\
;             three - \
;              four -  \
;              five -   } draw a square region centered on 
;               six -  /   (80,0) whose sides are given 
;             seven - /    by the keyword (two=2x2,three=3x3,...) 
;             eight -/  
;              cygx - plot the Cyg X region defined in Leung & Thaddeus
;           vhiimax - set the maximum hii region velocity to be plotted
;           vhiimin - set the minimum hii region velocity to be
;                     plotted
;            poster - annotations for AAS 231 poster
;                ov - draw a box for the poster  
;              xray - show the probable SNes
;              allx - show all of the stong X-ray sources in Cyg X  
;             title - title to give the plot
;            xticks - same as the keyword for the PLOT procedure
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 28 Aug 2017
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'fig1dan' & return & endif 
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
; Default to no title if keyword isn't passed
if ~keyword_set(title) then title=''
;
; Set x and y ranges
if ~keyword_set(xmin) then begin & xmin=79.000 & endif
if ~keyword_set(xmax) then begin & xmax=81.000 & endif
if ~keyword_set(ymin) then begin & ymin=0.000 & endif
if ~keyword_set(ymax) then begin & ymax=1.500 & endif
;
boxxmin=79 & boxxmax=81 & boxymin=-1 & boxymax=1
if keyword_set(two) then begin
   xmin=boxxmin & xmax=boxxmax
   ymin=boxymin & ymax=boxymax
endif
if keyword_set(three) then begin
   xmin=boxxmin-0.5 & xmax=boxxmax+0.5
   ymin=boxymin-0.5 & ymax=boxymax+0.5
endif
if keyword_set(four) then begin
   xmin=boxxmin-1.0 & xmax=boxxmax+1.0
   ymin=boxymin-1.0 & ymax=boxymax+1.0
endif
if keyword_set(five) then begin
   xmin=boxxmin-1.5 & xmax=boxxmax+1.5
   ymin=boxymin-1.5 & ymax=boxymax+1.5
endif
if keyword_set(six) then begin
   xmin=boxxmin-2 & xmax=boxxmax+2
   ymin=boxymin-2 & ymax=boxymax+2
endif
if keyword_set(seven) then begin
   xmin=boxxmin-2.5 & xmax=boxxmax+2.5
   ymin=boxymin-2.5 & ymax=boxymax+2.5
endif
if keyword_set(eight) then begin
   xmin=boxxmin-2.5 & xmax=boxxmax+2.5
   ymin=boxymin-2.5 & ymax=boxymax+2.5
endif
;
if ~keyword_set(xticks) then xticks=3

;
if keyword_set(zoom) then begin
   xmin=79.75 & xmax=80.5 & ymin=0.75 & ymax=1.375
endif
;
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750 & ymin=-4 & ymax=5
endif
;
if ~keyword_set(co) and ~keyword_set(cgps) then begin
   xlab='Galactic Longitude';'Galactic Longitude [deg]'
   ylab='Galactic Latitude';'Galactic Latitude [deg]'
   size=2.5 & thick=2.5
   x=findgen(10) & y=x*x
   syms,1,0,0
   plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
        /xstyle,/ystyle,$
        xtitle=xlab,ytitle=ylab,$
        title=title,charsize=size,charthick=thick,$
        xticks=xticks
   ;
   imgname='/home/danryb/Cygnus/images/Spitzer/scaled.tiff'
   img=read_tiff(imgname)
   img=img[0:2,*,*] 
   ;   
   ;imgxmin=77 & imgxmax=83 & imgymin=-2 & imgymax=2
   ;imgxmin=73.875 & imgxmax=83.85 & imgymin=-3 & imgymax=4
   ;imgxmin=74.11 & imgxmax=83.6 & imgymin=4.65 & imgymax=-3.12


   ;imgxmin=75.46 & imgxmax=83.3 & imgymin=4.11 & imgymax=-2.718
   imgxmin=75.485 & imgxmax=83.356 & imgymin=4.128 & imgymax=-2.424
   
   oplotimage,img,imgxrange=[imgxmax,imgxmin],imgyrange=[imgymin,imgymax]
   if xmin ge imgxmin then axis,xaxis=0,xrange=[xmax,xmin],$
                                xtitle='',/xstyle,color=!white,$
                                xminor=10,xthick=2.0,$
                                xtickname=replicate(' ', 10)
   if xmax le imgxmax then axis,xaxis=1,xrange=[xmax,xmin],$
                                xtitle='',/xstyle,color=!white,$
                                xminor=10,xthick=2.0,$
                                xtickname=replicate(' ', 10)
   if ymin le imgymin then axis,yaxis=0,yrange=[ymin,ymax],$
                                ytitle='',/xstyle,color=!white,$
                                yminor=10,ythick=2.0,$
                                ytickname=replicate(' ', 10)
   if ymax ge imgymax then axis,yaxis=1,yrange=[ymin,ymax],$
                                ytitle='',/xstyle,color=!white,$
                                yminor=10,ythick=2.0,$
                                ytickname=replicate(' ', 10)
endif
;   
if keyword_set(co) then begin   
   ; Read in CfA 1.2m data
   infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
   mini=mrdfits(infile,0,hdr,status=status,/silent)
   ;
   v0  = -1.128982E+02 & dv =  6.501820E-01
   vlsr=findgen(256) & vlsr=vlsr*dv + v0
   gl0 = 8.700000E+01  & dl = -1.250000E-01
   gl=findgen(121) & gl=gl*dl + gl0
   gb0 = -4.000000     & db = +1.250000E-01
   gb=findgen(73) & gb=gb*db + gb0
   ;
   bzero  = 5.839462E+00 & bscale = 2.109709E-04
   ;
   ; Take care of longitude (x) and latitude (y) ranges
   gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx]
   nl=n_elements(gl)
   gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx]
   nb=n_elements(gb)
   xmn=min(gl_idx) & ymn=min(gb_idx)
   ;
   ncfa=make_array(nl,nb)       ; Array for contour
   for i=0,nl-1 do begin
      for j =0,nb-1 do begin
         x=mini[*,i+xmn,j+ymn]         ; grab velocities
         idx=where(x eq -32768, count) ; identify invalid values
         spect=float(x)*bscale+bzero   ; convert to km/s
         if count ne 0 then spect[idx]=0 ; set invalid values to 0 
         sumspect=total(spect)           ; integrate
         wco=sumspect*dv
         ncfa[i,j]=wco
      endfor
   endfor
   ;
   xco=2.e20    ; Value accepted in Heyer & Dame A&A paper
   z=where(ncfa lt 0.000) & ncfa[z]=0.000
   Nh2=xco*ncfa                 ; N_H2 = X_CO * W_CO
   Np=2.*Nh2                    ; N_protons = N_HI + 2*N_H2
   ;
   plotgl=gl & plotgb=gb
   ;
   ; 
   mn=min(Np) & mx=max(Np)  ; gradient color with only velocities on plot
   lines=100. & spacing=(mx-mn)/(lines-3.)
   levels=(mn-spacing)+findgen(lines)*spacing -3
   ;
   colors=findgen(lines)*2.45 
   xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
   ;
   contour,Np,plotgl,plotgb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
           yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
           charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
endif
;
;
;
;
if keyword_set(cgps) then begin
   ; Read in and plot CGPS continuum data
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
   ; Plot 1420MHz continuum contours
   lo=min(reg4) & hi=max(reg4)
   n_levels=70
   if keyword_set(zoom) then n_levels=35
;   c_levels=findgen(n_levels)*1.1*(hi-lo)/(n_levels-1)+.9*lo
;   c_thick=c_levels/n_levels
   c_levels=findgen(20)*8
;   if n_elements(l1idx) gt 1 and $
;      n_elements(b1idx) gt 1 then $
         contour,reg1,l1,b1,levels=c_levels,/overplot,color=!white
;   if n_elements(l2idx) gt 1 and $
;      n_elements(b2idx) gt 1 then $
         contour,reg2,l2,b2,levels=c_levels,/overplot,color=!white
;   if n_elements(l3idx) gt 1 and $
;      n_elements(b3idx) gt 1 then $
         contour,reg3,l3,b3,levels=c_levels,/overplot,color=!white
;   if n_elements(l4idx) gt 1 and $
;      n_elements(b4idx) gt 1 then $
         contour,reg4,l4,b4,levels=c_levels,/overplot,color=!white
;   if n_elements(l5idx) gt 1 and $
;      n_elements(b5idx) gt 1 then $
         contour,reg5,l5,b5,levels=c_levels,/overplot,color=!white
;   if n_elements(l6idx) gt 1 and $
;      n_elements(b6idx) gt 1 then $
         contour,reg6,l6,b6,levels=c_levels,/overplot,color=!white
;   if n_elements(l7idx) gt 1 and $
;      n_elements(b7idx) gt 1 then $
         contour,reg7,l7,b7,levels=c_levels,/overplot,color=!white
;   if n_elements(l8idx) gt 1 and $
;      n_elements(b8idx) gt 1 then $
         contour,reg8,l8,b8,levels=c_levels,/overplot,color=!white
;   if n_elements(l9idx) gt 1 and $
;      n_elements(b9idx) gt 1 then $
         contour,reg9,l9,b9,levels=c_levels,/overplot,color=!white
;   if n_elements(l10idx) gt 1 and $
;      n_elements(b10idx) gt 1 then $
         contour,reg10,l10,b10,levels=c_levels,/overplot,color=!white
endif
;
;
;
if keyword_set(stars) then begin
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
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glong, glat, 1
   clr=!yellow
   syms,1,1,1
   oplot,glong,glat,color=clr,psym=8
endif
;
;
;
; Read and plot WISE HII regions on contour
if keyword_set(hii) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   if keyword_set(vhiimax) or keyword_set(vhiimin) then begin
      if ~keyword_set(vhiimin) then vhiimin=min(vlsr)
      if ~keyword_set(vhiimax) then vhiimax=max(vlsr)
      v_in=where(vlsr le vhiimax and vlsr ge vhiimin)
      glong=glong[v_in]
      glat=glat[v_in]
      vlsr=vlsr[v_in]
   endif
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
   syms, 1, 1.2, 1
   oplot, glong, glat, psym=8, color=!yellow
   syms, 1, .8, 1
   oplot, glong, glat, psym=8, color=!blue
endif
;
;
;
;

if keyword_set(bar) then begin
   dist=1.37e+03
   theta=atan(50./dist)  ; angle in radians
   theta=theta*!radeg    ; angle in degrees
   oplotscale,80.25,.25,theta,'50 pc',$
              charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
;
;
if keyword_set(poster) then begin
   dist=1.37e+3
   cavsize=9
   cavcenter=[80.21,1.08]
   thetacav=atan(cavsize/dist)
   thetacav=thetacav*!radeg/2
   tvcircle,thetacav,cavcenter[0],cavcenter[1],!white,/data,thick=15
   tvcircle,thetacav,cavcenter[0],cavcenter[1],!green,/data,thick=7.5
   ;
   cygcenter=[80.224456,0.78422334]
   reff=10.1/60. & cygsize=2*reff
   theta=cygsize   
   tvcircle,theta,cygcenter[0],cygcenter[1],!white,/data,thick=15
   tvcircle,theta,cygcenter[0],cygcenter[1],!red,/data,thick=7.5
   ;
   lcoordsbow1=[80.19,80.19,80.26,80.26,80.19]
   bcoordsbow1=[0.77,0.84,0.84,0.77,0.77]
   lcoordsbow2=[80.2,80.2,80.3,80.3,80.2]
   bcoordsbow2=[0.66,0.8,0.8,0.66,0.66]
   for i=0,3 do begin
      plots,lcoordsbow1[i],bcoordsbow1[i] 
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow1[i],bcoordsbow1[i]
      plots,lcoordsbow1[i+1],bcoordsbow1[i+1],/continue,color=!black,thick=7.5
      plots,lcoordsbow2[i],bcoordsbow2[i] 
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!white,thick=15
      plots,lcoordsbow2[i],bcoordsbow2[i]
      plots,lcoordsbow2[i+1],bcoordsbow2[i+1],/continue,color=!black,thick=7.5
   endfor
   x0=80.04
   y0=1.15
   x1=79.865
   y1=1.19
   arrow,x0,y0,x1,y1,hsize=250,thick=15,color=!white,/data
   arrow,x0,y0,x1,y1,hsize=250,thick=7.5,color=!black,/data
   polyfill,[79.85,79.85,79.1,79.1],[1.15,1.25,1.25,1.15],col=!white
   xyouts,79.825,1.175,'A cavity in Cyg OB2',color=!black,$
          charsize=2.5,charthick=2.5
   x0=79.89
   y0=0.8
   x1=79.7
   y1=0.835
   arrow,x0,y0,x1,y1,hsize=250,thick=15,color=!white,/data
   arrow,x0,y0,x1,y1,hsize=250,thick=7.5,color=!black,/data
   polyfill,[79.625,79.625,79.09,79.09],[0.8,0.9,0.9,0.8],col=!white
   xyouts,79.615,0.825,'Proton column',color=!black,$
          charsize=2.5,charthick=2.5
   polyfill,[79.755,79.755,79.09,79.09],[0.675,0.805,0.805,0.675],col=!white
   xyouts,79.735,0.7175,'density and mass',color=!black,$
          charsize=2.5,charthick=2.5
   x0=lcoordsbow1[0]
   y0=bcoordsbow1[0]
   x1=79.74
   y1=0.35
   arrow,x0,y0,x1,y1,hsize=250,thick=15,color=!white,/data
   arrow,x0,y0,x1,y1,hsize=250,thick=7.5,color=!black,/data
   x0=lcoordsbow2[0]
   y0=bcoordsbow2[0]
   x1=79.74
   y1=0.35
   arrow,x0,y0,x1,y1,hsize=250,thick=15,color=!white,/data
   arrow,x0,y0,x1,y1,hsize=250,thick=7.5,color=!black,/data
   polyfill,[79.73,79.73,79.1,79.1],[0.25,0.35,0.35,0.25],col=!white
   xyouts,79.7,0.275,'Stellar velocities',color=!black,$
          charsize=2.5,charthick=2.5
   polyfill,[79.73,79.73,79.2,79.2],[0.14,0.25,0.25,0.14],col=!white
   xyouts,79.7,0.175,'in Cyg OB2',color=!black,$
          charsize=2.5,charthick=2.5
endif
;
if keyword_set(allx) then begin
;   xrayra  = [tenv(20,32,07),tenv(20,32,13.13)]
;   xraydec = [tenv(41,30,30),tenv(41,27,24.4)]
;   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
;   names = ['J2031+4130','J2032+4127']
;   align=[1.0,0]
   xrayra  = [tenv(20,16,02),tenv(20,18,35.03),tenv(20,19,25),$
              tenv(20,20,0),tenv(20,20,04.8),tenv(20,28,43.2),$
              tenv(20,31,12),tenv(20,32,07),tenv(20,32,13.13)]
   xraydec = [tenv(37,11,52),tenv(36,50,0),tenv(36,48,14),$
              tenv(38,0,0),tenv(40,25,26),tenv(41,18,36),$
              tenv(42,30,0),tenv(41,30,30),tenv(41,27,24.4)]
   names = ['VER J2016+371','VER J2019+37','VER J2019+368',$
            'MilagroDiffuse','VER J2019+407','MGRO J2031+41',$
            'ARGO J2031+4157','TeV J2032+4130','PSR J2032+4127']
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   onplot = where(xraygl gt xmin and xraygl lt xmax and $
                  xraygb gt ymin and xraygb lt ymax)
   xraygl=xraygl[onplot]
   xraygb=xraygb[onplot]
   names = names[onplot]
   oplot,[xraygl],[xraygb],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl],[xraygb]+(ymax-ymin)*.1,names,charthick=2.0,$
          charsize=1.0,align=0.5
;   for i=0,1 do begin
;      xyouts,xraygl[i],xraygb[i]+(ymax-ymin)*.1,names[i],charthick=3.0,$
;             charsize=2.0,align=align[i]
;   endfor
endif
;
if keyword_set(xray) then begin
   xrayra  = [tenv(20,32,07)]
   xraydec = [tenv(41,30,30)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   align=0.5
   oplot,[xraygl],[xraygb],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl],[xraygb]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
          charsize=2.0,align=align,color=!white

   xrayra  = [tenv(20,20,50)]
   xraydec = [tenv(40,26,0)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   name = textoidl('\gamma Cygni SNR (DR4)')
   align=0.5
   oplot,[xraygl],[xraygb],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl],[xraygb]+(ymax-ymin)*.1,name,charthick=3.0,$
          charsize=2.0,align=align,color=!white
endif

;
if keyword_set(ov) then begin
   lbox=[79,79,81,81,79]
   bbox=[0,1.5,1.5,0,0]
   for i=0,3 do begin
      plots,lbox[i],bbox[i] 
      plots,lbox[i+1],bbox[i+1],/continue,color=!white,thick=15
      plots,lbox[i],bbox[i]
      plots,lbox[i+1],bbox[i+1],/continue,color=!black,thick=7.5
   endfor
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
