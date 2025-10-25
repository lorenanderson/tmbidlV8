pro dataorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minne=minne,minnp=minnp,bar=bar,$
            cygx=cygx,extend=extend,x=x,help=help,ps=ps
;+
; NAME: DATAORIGINS
;       
;        =========================================================
;        Syntax:dataorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       minne=minne,minnp=minnp,cygx=cygx,
;                       extend=extend,x=x,help=help,ps=ps
;        =========================================================
;
;   origins - plot where the stars with proper motions in Cyg OB2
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
;             minnp - minimum column density to qualify a regions as high
;                       density. The default is 2e20 cm^-3. Must be used
;                       with dense keyword
;              cygx - plot the region of the entire Cygnus X complex
;            extend - draw star paths that are outside of the plotted
;                     area, up to the border
;               bar - draw a 50 pc scale bar
;                 x - draw an X to indicate origins  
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
if Keyword_Set(help) then begin & get_help,'dataorigins' & return & endif 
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
plotvrad=fltarr(npm)
plotmt91=fltarr(npm)
;
for i=0,npm-1 do begin
         idx=min(where(plotpmdec eq 0));min(where(plotvrad eq 0))
         plotmt91[idx]=mt91pm[i]
         plotgl[idx]=glongpropmo[i] & plotgb[idx]=glatpropmo[i]
         plotpmra[idx]=pmra[i] & plotpmdec[idx]=pmdec[i]
;         vscale=1
;         newra=ra[i]*15 + vscale*pmra[i]/3600. & newdec=dec[i] + vscale*pmdec[i]/3600.
;         euler,newra,dec[i],newglra,newgbra,1
;         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
;         euler,ra[i]*15,newdec,newgldec,newgbdec,1
;         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
;         deltara=tenv(0,0,pmra[i]) & deltadec=tenv(0,0,pmdec[i])
         deltara=pmra[i]/54000. & deltadec=tenv(0,0,pmdec[i])
         deltara=deltara*1e3*age[i] & deltadec=deltadec*1e3*age[i]
         newra=ra[i]+deltara       & newdec=dec[i]+deltadec
         glactc,newra,dec[i],2000,newglra,newgbra,1
         glactc,ra[i],newdec,2000,newgldec,newgbdec,1
         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
         print,pmra[i],pmdec[i],age[i],deltara,deltadec,plotgl[idx],plotgb[idx],plotglnewra[idx],plotgbnewra[idx],plotglnewdec[idx],plotgbnewdec[idx],ra[i],newra,dec[i],newdec
endfor
;
;
;
;
;
;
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
