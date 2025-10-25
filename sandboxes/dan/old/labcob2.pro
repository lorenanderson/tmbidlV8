pro labcob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
            vmin=vmin,vmax=vmax,bar=bar,circle=circle,show=show,$
            vel=vel,novel=novel,cygsize=cygsize,help=help,near=near,ps=ps
;+
; NAME: LABCOB2
;       
;        ===============================================================
;        Syntax:labcob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,
;                vmin=vmin,vmax=vmax,vel=vel,novel=novel,$
;                bar=bar,circle=circle,near=near,help=help,ps=ps
;        ===============================================================
;
;   labcob2  HI LAB survey ananlysis: produces an l-b map of 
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
;              near - plot only immediately around Cyg OB2
;           cygsize - set the angular size of Cyg OB2 for near
;                     (default is 1)
;              show - draw line contours  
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
if Keyword_Set(help) then begin & get_help,'labcob2' & return & endif 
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
if ~keyword_set(cygsize) then cygsize=1.
;
fname='/data/hi/lab/lab.fit'
lab=mrdfits(fname,0,hdr,status=status,/silent)
; 
;hdroff
;
; Define longitude, latitude, and velocity arrays
gl0=1.800e2 & d_gl=-5.000e-1 & gl=findgen(721) & gl=gl0+gl*d_gl
gb0=-9.000e1 & d_gb=5.000e-1 & gb=findgen(361) & gb=gb0+gb*d_gb
vlsr0=-4.586045262155e2 & d_vlsr=1.030571969000 & vlsr=findgen(891) 
vlsr=vlsr0+vlsr*d_vlsr
;
; Set default Cyg OB2 range
if ~ keyword_set(xmin) then begin & xmin=77.000   & endif
if ~ keyword_set(xmax) then begin & xmax=83.000 & endif 
if ~ keyword_set(ymin) then begin & ymin=-2.000   & endif
if ~ keyword_set(ymax) then begin & ymax=2.000 & endif 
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
;
; Set velocity range. Default is entire range
vimin=0
vimax=890
if keyword_set(vmin) then begin 
    vimin=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
 endif
if keyword_set(vmax) then begin
    vimax=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
 endif
;
; Take care of scaling for each pixel (bzero and bscale given in
; header)
b0=7.000e1 & bscale=2.500e-3
;
for i=0,xrange-1 do begin ; longitude loop
    for j=0,yrange-1 do begin ; latitude loop
        spect=lab[xmn+i,ymn+j,*]
        idx=where(spect eq -32768, count)
        spect=spect*bscale+b0
        if count ne 0 then spect[idx]=0 ; don't plot blanks
        spect=spect[vimin:vimax]
        whi=total(spect)*d_vlsr
        arr[i,j]=whi
        if keyword_set(near) then begin
           cygcenter=[80.224456,0.78422334]
           if sqrt((gl[i]-cygcenter[0])^2 + $
                   (gb[j]-cygcenter[1])^2) gt cygsize then begin
              arr[i,j]=0
           endif           
        endif
    endfor  ; end latitude loop
endfor  ; end longitude loop      
;
;print,total(arr)
;print,avg(arr[where(arr gt 0)])
Nhi=1.823e18*arr
print,avg(Nhi)
; Format lines and spacing for contour
;
mn=min(arr) & mx=max(arr) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
colors=findgen(lines)*2.45 
;
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
;title='Leiden/Argentine/Bonn (LAB) Integrated HI'
title=''
;
; Make black and white gradient 
contour,arr,gl,gb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
        yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
        charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
;
if keyword_set(show) then begin
   showcolors=fltarr(lines)
   showcolors[0:lines/10]=!black
   showcolors[lines/10+1:2*lines/10]=!purple
   showcolors[2*lines/10+1:3*lines/10]=!blue
   showcolors[3*lines/10+1:4*lines/10]=!cyan
   showcolors[4*lines/10+1:5*lines/10]=!green
   showcolors[5*lines/10+1:6*lines/10]=!yellow
   showcolors[6*lines/10+1:7*lines/10]=!orange
   showcolors[7*lines/10+1:8*lines/10]=!red
   showcolors[8*lines/10+1:lines-1]=!white
   contour,arr,gl,gb,levels=levels,/overplot,/noerase,$
           c_colors=showcolors
   print,levels[5*lines/10+1:8*lines/10+1]*1.823e18
   print,levels*1.823e18
endif
;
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
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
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
