pro rdorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minne=minne,minnp=minnp,bar=bar,$
            cygx=cygx,extend=extend,x=x,noco=noco,nocgps=nocgps,$
            help=help,ps=ps
;+
; NAME: RDORIGINS
;       
;        =========================================================
;        Syntax:rdorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       minne=minne,minnp=minnp,cygx=cygx,
;                       extend=extend,x=x,help=help,ps=ps
;        =========================================================
;
;   rdorigins - plot where the stars with proper motions in Cyg OB2
;   -------   originate from
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              noco - don't draw contours for CO (H2) emission
;            nocgps - don't draw continuum emission contours
;             dense - plot only the stars coming from the densest ne
;                       regions in the CGPS
;             minne - minimum electron density to qualify a regions as high
;                       density. The default is 200 cm^-3. Must be used
;                       with dense keyword
;             minnp - minimum column density to qualify a regions as high
;                       density. The default is 2e20 cm^-3. Must be used
;                       with dense keyword
;              cygx - plot the region of the entire Cygnus X complex
;            extend - draw star paths that are outside of the plotted
;                     area, up to the border
;               bar - draw a 50 pc scale bar
;                 x - draw an X to indicate rdorigins  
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
if Keyword_Set(help) then begin & get_help,'rdorigins' & return & endif 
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
;       if mt91w[j] eq num then begin
;          fmt='(i3,1x,i3,1x,a10,1x,f6.3,1x,f6.3,1x,f6.3,1x,f6.3)'
;          print,num,mt91w[j],sptype[j],age[j],mass[j],pmra[i],pmdec[i],format=fmt
;       endif
   endfor
endfor
;
mt91w=mt91w[overlap]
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
glorigins=fltarr(npm) & gborigins=fltarr(npm)
plotvrad=fltarr(npm)
plotmt91=fltarr(npm)
plotra=fltarr(npm)
plotdec=fltarr(npm)
plotnewra=fltarr(npm)
plotnewdec=fltarr(npm)
;
for i=0,npm-1 do begin
         idx=min(where(plotpmdec eq 0));min(where(plotvrad eq 0))
         plotmt91[idx]=mt91pm[i]
         plotpmra[idx]=pmra[i] & plotpmdec[idx]=pmdec[i]
         deltara=pmra[i]/54000. & deltadec=pmdec[i]/3600;deltadec=tenv(0,0,pmdec[i])
         deltara=deltara*1e3*age[i] & deltadec=deltadec*1e3*age[i]
         newra=ra[i]-deltara       & newdec=dec[i]-deltadec
         plotra[idx]=ra[i]
         plotdec[idx]=dec[i]
         plotnewra[idx]=newra
         plotnewdec[idx]=newdec
endfor
;
;
;
;
;
syms,1,0,1
;

syms,4,2,1
;plot,plotnewra,plotnewdec,xrange=[21.5,20],yrange=[20,60],$
;     xtitle="Right Ascension",ytitle="Declination",psym=8

;syms,1,1,1
;oplot,plotra,plotdec,psym=8,color=!red



fname='/data/hi/ebhis/CAR_C16.fit'
ebhis=mrdfits(fname,0,hdr,status=status,/silent)
ra0=310. & dra=.0542733333333333 & ra=findgen(407)-202.5 & ra=reverse(ra) & ra=ra*dra+ra0
dec0=29.0 & ddec=.0542733333333333 & dec=findgen(407) & dec=dec0+dec*ddec
v=findgen(945) & v=v-741.921630003202 & dv=1288.21496912415 & v=v*dv
;
whi=make_array(407,407)
;
for i=0,406 do begin ; ra loop
    for j=0,406 do begin; dec loop
        int=ebhis[i,j,*] ; grab intensity at point
        int=total(int) ; integrate
        whi[i,j]=int ; store integrated HI intensity in whi
    endfor ; close dec loop 
endfor ; close ra loop
;
lines=60 & spacing=120
levels=findgen(lines)*spacing -30
colors=fltarr(lines)
colors[0:5]=!purple & colors[5:12]=!blue & colors[13:20]=!green
colors[21:29]=!yellow & colors[30:39]=!orange & colors[40:59]=!red
;
xlab='RA [deg]' & ylab='Dec [deg]'
title='EBHIS Integrated HI Emission Contour'
ra=reverse(ra)
contour,whi,ra,dec,levels=levels,xtitle=xlab,ytitle=ylab,/fill,$
        title="",/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,ythick=2.5


plotnewra=plotnewra*15
plotra=plotra*15

syms,4,2,1
oplot,plotnewra,plotnewdec,color=!green,psym=8
     

syms,1,1,1
oplot,plotra,plotdec,psym=8,color=!red
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
