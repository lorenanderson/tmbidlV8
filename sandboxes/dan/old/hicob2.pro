pro hicob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
            vmin=vmin,vmax=vmax,bar=bar,circle=circle,$
            vel=vel,novel=novel,near=near,help=help,ps=ps
;+
; NAME: HICOB2
;       
;        ===============================================================
;        Syntax:hicob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,
;                vmin=vmin,vmax=vmax,vel=vel,novel=novel,$
;                bar=bar,circle=circle,help=help,ps=ps
;        ===============================================================
;
;   hicob2  HI CGPS survey ananlysis: produces an l-b map of 
;   -------  HI for the 6x4 degree region of sky centered at Galactic
;            Longitude 80 deg and Galactic Latitude 0 deg, thus
;            covering the Cyg OB2 region, with OB stars and WISE HII
;            regions also plotted
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees                
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              vmin - minimum desired velocity in km/s; must be
;                     greater than -458.6 km/s
;              vmax - maximum desired velocity in km/s; must be less
;                     than 458.6 km/s
;              box  - draw a box around the Cygnus OB2 region
;              vel  - only plot WISE HII regions with known velocities
;              novel- plot OB stars without known VLSR
;              bar  - draw a 50 pc bar
;              cirlce - draw a circle showing the cavity in emission
;              near - only consider the immediate vicinity of Cyg OB2  
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 29 June 2016 drr
;      06 July 2016 drr added keyword vel
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'hicob2' & return & endif 
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
;
fname1='/data/dan/test/CGPS_ML1_HI_line_image.fits'
fname2='/data/dan/test/CGPS_ML2_HI_line_image.fits'
fname3='/data/dan/test/CGPS_MM1_HI_line_image.fits'
fname4='/data/dan/test/CGPS_MM2_HI_line_image.fits'
fname5='/data/dan/test/CGPS_MN1_HI_line_image.fits'
fname6='/data/dan/test/CGPS_MN2_HI_line_image.fits'
fname7='/data/dan/test/CGPS_MO1_HI_line_image.fits'
fname8='/data/dan/test/CGPS_MO2_HI_line_image.fits'
;
; Set default Cyg OB2 range
if ~ keyword_set(xmin) then begin & xmin=77.000   & endif
if ~ keyword_set(xmax) then begin & xmax=83.000 & endif 
if ~ keyword_set(ymin) then begin & ymin=-2.000   & endif
if ~ keyword_set(ymax) then begin & ymax=2.000 & endif 
;
fnames=[fname1,fname2,fname3,fname4,fname5,fname6,fname7,fname8]
gl0s=[8.875e+01,8.875e+01,$
      8.475e+01,8.475e+01,$
      8.075e+01,8.075e+01,$
      7.675e+01,7.675e+01]
gb0s=[-1.00,3.00,$
      -1.00,3.00,$
      -1.00,3.00,$
      -1.00,3.00]
bzeros=[4.997384643555E+01,3.733843994141E+01,$
        2.572904205322E+01,4.892693328857E+01,$
        -1.922956085205E+02,-2.011759643555E+02,$
        -1.565406646729E+02,-4.375152587891E+00]
bscales=[6.548701234015E-03,5.650293728174E-03,$
         5.836310604798E-03,5.724605753907E-03,$
         1.370694366203E-02,1.343373141858E-02,$
         1.385308341853E-02,7.738598094678E-03]

;
if keyword_set(near) then begin
   idx=[2,4]
   fnames=fnames[idx]
   gl0s=gl0s[idx]
   gb0s=gb0s[idx]
   bzeros=bzeros[idx]
   bscales=bscales[idx]   
endif
n_sets=n_elements(fnames)
;
first_plotted=0
;
for n=0,n_sets-1 do begin
   fname=fnames[n]
   cgps_hi=mrdfits(fname,0,hdr,status=status,/silent)
   ; 
   ; Define longitude, latitude, and velocity arrays
   gl0=gl0s[n] & d_gl=-4.9999994E-03 & gl=findgen(1024) & gl=gl0+gl*d_gl
   gb0=gb0s[n] & d_gb= 4.9999994E-03 & gb=findgen(1024) & gb=gb0+gb*d_gb
   vlsr0=-6.000000000000E+04 & d_vlsr=-8.2446002E+02 & vlsr=findgen(272) 
   vlsr=vlsr0+vlsr*d_vlsr
   vlsr=vlsr/1e3
   ;
   ; Take care of longitude (x) and latitude (y) ranges
   gl_idx=where(gl ge xmin and gl le xmax) & gl=gl[gl_idx]
   gb_idx=where(gb ge ymin and gb le ymax) & gb=gb[gb_idx]
   ;
   xmn=min(gl_idx) & ymn=min(gb_idx)
   ;
   xrange=n_elements(gl)
   yrange=n_elements(gb)
   ;
   arr=make_array(xrange,yrange)
   print,n,xrange,yrange
   ; 
   ; Set velocity range. Default is entire range
   vimin=0
   vimax=271
   if keyword_set(vmin) then begin 
      vimin=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
   endif
   if keyword_set(vmax) then begin
      vimax=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
   endif
   ;
   ; Take care of scaling for each pixel (bzero and bscale given in
   ; header)
   b0=bzeros[n] & bscale=bscales[n]
   ;
   for i=0,xrange-1 do begin    ; longitude loop
      for j=0,yrange-1 do begin ; latitude loop
         spect=cgps_hi[xmn+i,ymn+j,*]
         idx=where(spect eq -32768, count)
         spect=spect*bscale+b0
         if count ne 0 then spect[idx]=0 ; don't plot blanks
         spect=spect[vimin:vimax]
         whi=total(spect)*d_vlsr
         arr[i,j]=whi
      endfor                    ; end latitude loop
   endfor                       ; end longitude loop      
   ;
   ; Format lines and spacing for contour
   if n eq 0 then begin 
      mn=min(arr) & mx=max(arr) ; color based only on velocities on plot
      lines=100. & spacing=(mx-mn)/(lines-3.)
      levels=(mn-spacing)+findgen(lines)*spacing -3
      colors=findgen(lines)*2.45
      ;
      xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
      title=''
   endif
   ; Make black and white gradient
   if (first_plotted eq 0 and n_elements(arr) gt 0 and xrange gt 1 $
       and yrange gt 1) then begin
      ;print,max(arr)
      ;print,n_elements(arr)
      ;print,arr
      contour,arr,gl,gb,levels=levels,/xstyle,/ystyle,$
              xrange=[xmax,xmin],yrange=[ymin,ymax],$
              xtitle=xlab,ytitle=ylab,title=title,$
              charsize=2.5,charthick=2.5,xthick=2.5,ythick=2.5,$
              /fill,/isotropic,c_colors=colors
      first_plotted=1
   endif else begin
      if (n_elements(arr) gt 0 and xrange gt 1 and yrange gt 1) then begin
         contour,arr,gl,gb,/overplot,levels=levels,c_colors=colors
      endif
   endelse
endfor
;
; Make a legend
;
; Identify velocity range in legend
if ~keyword_set(vmin) then begin & vmin=-460 & endif
if ~keyword_set(vmax) then begin & vmax= 460 & endif
;
lower=strtrim(string(round(vmin)),1) &  upper=strtrim(string(round(vmax)),1)
unit=textoidl('kms^{-1}')
leq=textoidl(' \leq V_{LSR} \leq  ')
color=!black
if keyword_set(ps) then color=!gray
al_legend,lower+unit+leq+upper+unit+'   ',$
    /left_legend,/bottom,background_color=color,charsize=1.5
;
syms,1,1,1
v=textoidl('V_{LSR}')
known='Stars with known '+v
unknown='Stars without known '+v
wise='HII Regions'
clrs=[!yellow,!blue]
psyms=[8,8]
names=[known,wise]
if keyword_set(novel) then begin 
   psyms=[8,8,8] 
   names=[known,unknown,wise] 
   clrs=[!yellow,!red,!blue]
endif
;
al_legend,names,colors=clrs,psym=psyms,$
    /right_legend,/bottom,background_color=color,charsize=1.5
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
if keyword_set(vel) then begin
   vel=where(vavg ge vmin and vavg le vmax)
   glong=glong[vel] & glat=glat[vel] & vavg=vavg[vel] 
endif
;
syms,1,1,1
oplot,glong,glat,psym=8,color=!yellow
;
; Read and plot stars from Wright et al 2015 not in the Kiminki RV
; paper
if keyword_set(novel) then begin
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
if keyword_set(vel) then begin
   vel=where(vlsr ge vmin and vlsr le vmax)
   glong=glong[vel] & glat=glat[vel] & vlsr=vlsr[vel] 
endif
oplot, glong, glat, psym=8, color=!blue
;
; draw a box around Cyg OB2 if box keyword is set
if keyword_set(box) then begin
    x0=79.500 & x1=81.000 & y0=0.000 & y1=1.500
    plots,x0,y0 & plots,x0,y1,/continue,thick=2.5
    plots,x0,y1 & plots,x1,y1,/continue,thick=2.5
    plots,x1,y1 & plots,x1,y0,/continue,thick=2.5
    plots,x1,y0 & plots,x0,y0,/continue,thick=2.5
 endif
;
; Draw 50 pc par if keyword is passed
if keyword_set(bar) then begin
   ;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,80.25,.25,theta,'50 pc',charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
; Draw a circle showing cavity
if keyword_set(circle) then begin
   ;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   radius=190
   ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg 
   dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg 
   tvcircle,theta/2.0,80.15,1.05,!green,/data,thick=1
endif
;
; Make a scale bar by creating a contour of levels and plotting it
; atop the existing contour
scl=make_array(2,lines-1)
; Find the highest index, hst, in levels in the displayed contour (since there is a
; buffer of a few levels between the max value and the max of levels)
hst=min(where(abs(levels-mx) eq min(abs(levels-mx))))
; Start at index 1 because levles starts 1 level below the min value
; on the contour
;for i=0,hst do begin & scl[0,i]=levels[i+1] & scl[1,i]=levels[i+1] & endfor
;ylab=textoidl('W_{HI} [Kkms^{-1}]')
;position=[.915,.15,.955,.80]
;; Plot the scale bar
;contour,scl,findgen(2),levels[1:lines-1],/noerase,title='',xtitle='',ytitle='',;$
;        position=position,c_colors=colors,levels=levels,xticks=1,$
;        xtickname=replicate(' ',2),/ystyle,charsize=1.5,/fill,yticks=4,$
;        ytickv=floor(((findgen(5)*(mx-mn)/4+mn))/100)*100,xminor=1,$
;        yminor=1
;
; Write label for scale bar
;xyouts,position[0]-.03,position[1]+.05,ylab,align=1,charsize=1.5,/normal
;xyouts,position[0]+.055,position[1]+.325,ylab,align=0.5,charsize=2.0,charthick=;2,$
;       /normal,orientation=270
;;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
