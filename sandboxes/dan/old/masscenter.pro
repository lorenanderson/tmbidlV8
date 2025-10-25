pro masscenter,hi=hi,h2=h2,whii=whii,cgps=cgps,bar=bar,box1=box1,box2=box2,$
           xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,dr21=dr21,bigh2=bigh2,$
           av=av,stats=stats,cygsize=cygsize,vmin=vmin,vmax=vmax,$
           cygx=cygx,more=more,mass=mass,help=help,ps=ps
;+
; NAME: MASSCENTER
;       
;        ======================================================
;        Syntax:masscenter,hi=hi,h2=h2,whii=whii,cgps=cgps,bar=bar,
;                      xmin=xmin,xmax=xmax,box1=box1,help,
;                      bigh2=bigh2,av=av,np=np,$
;                      cygsize=cygsize,help=help,ps=ps
;        ======================================================
;
;   masscenter  calculate and plot proton column density contour for 
;   ------------  Cygnus OB2  region using LAB and CfA 1.2m data, OB stars 
;                 from Kiminki et al (2007) 
;         
;
;
;   KEYWORDS:  hi   - plot only the column density of HI (atomic hydrogen)
;              h2   - plot only the column density of H2 (molecular
;                     hydrogen)
;              whii - plot WISE HII regions
;              cgps - plot emission contours from CGPS
;              bar  - draw a 50pc scale bar
;              box1  - draw a box for Prof Clemens' Cyg OB2 region
;              box2  - draw a box for Prof Clemens' 42 mosaic region
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              cygx - plot the entire Cyg X complex  
;              vmin - define minimum VLSR. Default is -20 km/s
;              vmax - define maximum VLSR. Default is 40 km/s
;              dr21 - plot pointing centers for DR21
;             bigh2 - plot only the column density of H2, but with low 
;                     pixel resolution (LAB resolution)
;                av - plot extinction, Av, instead of colden
;             stats - print the proton column density in the region  
;           cygsize - set the angular size of Cyg OB2 for near
;                     (default is 1 deg)  
;             np - print some useful information
;              more - draw labeled contours
;              mass - calculate and print the gas mass in the association  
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
if Keyword_Set(help) then begin & get_help,'masscenter' & return & endif 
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
;
;
; Set center of association (for use later)
cygcenter=[80.224456,0.78422334]
;
;
;
; Read in LAB data
fname='/data/hi/lab/lab.fit'
lab=mrdfits(fname,0,hdr,status=status,/silent)
;
;
;
; Define LAB longitude and latitude arrays
labv=findgen(891)
labv0=-4.586045262155e2
labdv = 1.030571969
labv=labv0+labv*labdv
labgl0=1.800e2
labdl=-5.000e-1
labgl=findgen(721)
labgl=labgl0+labgl*labdl
labgb0=-9.000e1
labdb=5.000e-1
labgb=findgen(361)
labgb=labgb0+labgb*labdb
;
;
;
if ~keyword_set(vmin) then vmin=-20
if ~keyword_set(vmax) then vmax=40
labvimin=min(where(abs(labv - vmin) eq min(abs(labv - vmin))))
labvimax=min(where(abs(labv - vmax) eq min(abs(labv - vmax))))
;
;
;
; Take care of longitude (x) and latitude (y) ranges
if ~keyword_set(xmin) then begin & xmin=79.500 & endif
if ~keyword_set(xmax) then begin & xmax=81.000 & endif
if ~keyword_set(ymin) then begin & ymin=0.400 & endif
if ~keyword_set(ymax) then begin & ymax=1.400 & endif
if keyword_set(cygx) then begin
   xmin=72.875 & xmax=86.750 & ymin=-4.00 & ymax=5.00
endif   
labgl_idx=where(labgl ge xmin-.9999*abs(labdl) and $
                labgl le xmax+.9999*abs(labdl))
labgl=labgl[labgl_idx] & nlabgl=n_elements(labgl)
labgb_idx=where(labgb ge ymin-.9999*abs(labdb) and $
                labgb le ymax+.9999*abs(labdb))
labgb=labgb[labgb_idx] & nlabgb=n_elements(labgb)
xmn=min(labgl_idx) & ymn=min(labgb_idx)
;
;
;
; Make array for contour plot
nlab=make_array(nlabgl,nlabgb)
;
;
; Take care of scaling for each pixel (bzero and bscale given in header)
bzero=7.000e1 & bscale=2.500e-3
;
if cygsize ge abs(labdl) then begin
   for i=0,nlabgl-1 do begin
      for j =0,nlabgb-1 do begin
         x=lab[xmn+i,ymn+j,*]          ; grab velocities
         idx=where(x eq -32768, count) ; identify invalid values
         spect=float(x)*bscale+bzero   ; convert to km/s
         if count ne 0 then spect[idx]=0 ; set invalid values to 0 
         spect=spect[labvimin:labvimax]
         sumspect=total(spect)
         whi=sumspect*labdv        ; integrate
         nlab[i,j]=whi          ; set pixel value to whi
         if sqrt((labgl[i]-cygcenter[0])^2+$
                 (labgb[j]-cygcenter[1])^2) gt cygsize then nlab[i,j]=0
      endfor
   endfor
endif else begin
   for i=1,2 do begin
      for j=1,2 do begin
         x=lab[xmn+i,ymn+j,*]
         idx=where(x eq -32768, count) ; identify invalid values
         spect=float(x)*bscale+bzero   ; convert to km/s
         if count ne 0 then spect[idx]=0 ; set invalid values to 0 
         spect=spect[labvimin:labvimax]
         sumspect=total(spect)
         whi=sumspect*labdv        ; integrate
         nlab[i,j]=whi          ; set pixel value to whi
      endfor
   endfor
endelse

;xmn=xmn-1
;x1=lab[xmn+1,xmn+1,*]
;x1=float(x1)*bscale+bzero
;x1[where(x1 lt 0)]=0
;x1=x1[labvimin:labvimax]
;x1=total(x1)*1.823e+18
;print,x1
;x2=lab[xmn+1,xmn+2,*]
;x2=float(x2)*bscale+bzero
;x2[where(x2 lt 0)]=0
;x2=x2[labvimin:labvimax]
;x2=total(x2)*1.823e+18
;print,x2
;x3=lab[xmn+2,xmn+1,*]
;x3=float(x3)*bscale+bzero
;x3[where(x3 lt 0)]=0
;x3=total(x3)*1.823e+18
;print,x3
;x4=lab[xmn+2,xmn+2,*]
;x4[where(x4 lt 0)]=0
;x4=total(x4)*1.823e+18
;print,x4


;
;
Nhi=1.823e18*nlab
; see astro.uni-bonn.de/~uklein/teaching/ISM/InterstellarMedium.pdf eq 3.59
;
;
;
; Read in CfA 1.2m data
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
miniv0  = -1.128982E+02
minidv =  6.501820E-01
minivlsr=findgen(256)
minivlsr=minivlsr*minidv+miniv0
minigl0 = 8.700000E+01
minidl = -1.250000E-01
minigl=findgen(121)
minigl=minigl*minidl+minigl0
minigb0 = -4.000000
minidb = +1.250000E-01
minigb=findgen(73)
minigb=minigb*minidb+minigb0



minigl0=minigl
minigb0=minigb


;
;
;
minivimin=min(where(abs(minivlsr - vmin) eq min(abs(minivlsr - vmin))))
minivimax=min(where(abs(minivlsr - vmax) eq min(abs(minivlsr - vmax))))
;
;
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
;
;
; Take care of longitude (x) and latitude (y) ranges
minigl_idx=where(minigl ge xmin-.9999*abs(minidl) and $
                 minigl le xmax+.9999*abs(minidl))
minigl=minigl[minigl_idx]
mininl=n_elements(minigl)
minigb_idx=where(minigb ge ymin-.9999*abs(minidb) and $
                 minigb le ymax+.9999*abs(minidb))
minigb=minigb[minigb_idx]
mininb=n_elements(minigb)
xmn=min(minigl_idx) & ymn=min(minigb_idx)
;
;
;
;if keyword_set(h2) then begin ; used if only plotting H2
ncfa=make_array(mininl,mininb)       ; Array for contour
for i=0,mininl-1 do begin
    for j =0,mininb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count) ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       spect=spect[minivimin:minivimax] ; select desired velocity range
       sumspect=total(spect)    ; integrate
       wco=sumspect*minidv
       ncfa[i,j]=wco
       if sqrt((minigl[i]-cygcenter[0])^2+$
               (minigb[j]-cygcenter[1])^2) gt cygsize then ncfa[i,j]=0
     endfor
endfor
ncfa_mini=ncfa
;endif
;
;
;
if ~keyword_set(h2) and ~keyword_set(hi) then begin
ncfa=make_array(nlabgl,nlabgb) ; Array for contour-- same size as LAB
;
for a=0,1 do begin 
   for b=0,1 do begin
      gl_idx=where(minigl ge 80 and minigl le 80.5)
      gladd=min(gl_idx)
      gb_idx=where(minigb ge 0.5 and minigb le 1.0)
      gbadd=min(gb_idx)
      for i=0,3 do begin
         for j=0,3 do begin
            x=mini[*,xmn+gladd+i,ymn+gbadd+j]
            ;print,i,minigl0[xmn+gladd+i]
            ;print,j,minigb0[ymn+gbadd+j]
            idx=where(x eq -32768, count)   ; identify invalid values
            spect=float(x)*bscale+bzero     ; convert to km/s
            if count ne 0 then spect[idx]=0 ; set invalid values to 0
            spect=spect[minivimin:minivimax]    ; select desired velocity range
            sumspect=total(spect)           ; integrate
            wco=sumspect*minidv
            ;print,wco
            case a of
               0: begin
                  if b eq 0 then begin
                     if j eq 0 or j eq 1 and i eq 0 or i eq 1 then $
                        ncfa[a+1,b+1]=ncfa[a+1,b+1]+wco*.125
                  endif
                  if b eq 1 then begin
                     if j eq 2 or j eq 3 and i eq 0 or i eq 1 then $
                        ncfa[a+1,b+1]=ncfa[a+1,b+1]+wco*.125
                  endif                  
               end
               1: begin
                  if b eq 0 then begin
                     if j eq 0 or j eq 1 and i eq 2 or i eq 3 then $
                        ncfa[a+1,b+1]=ncfa[a+1,b+1]+wco*.125
                  endif
                  if b eq 1 then begin
                     if j eq 2 or j eq 3 and i eq 2 or i eq 3 then $
                        ncfa[a+1,b+1]=ncfa[a+1,b+1]+wco*.125
                  endif                  
               end
            endcase               
            ;ncfa[a+1,b+1]=ncfa[a+1,b+1]+wco*.0625
         endfor
      endfor
   endfor
endfor
endif
;

print,avg(ncfa)

;
;
;
xco=2.e20 ; Value accepted in Heyer & Dame A&A paper
if ~keyword_set(hi) then Nh2=xco*ncfa ; N_H2 = X_CO * W_CO
if keyword_set(hi) then Nh2=make_array(nlabgl,nlabgb)
z=where(Nh2 lt 0.000) & Nh2[z]=0.000
;
;
;
; Now sum the proton contribution from HI and H2
;
Np=Nhi+2.*Nh2
plotgl = labgl & plotgb = labgb
if keyword_set(hi) then begin & Np=Nhi & endif
if keyword_set(h2) then begin
   Np=2.*Nh2 & plotgl=minigl & plotgb=minigb
endif
if keyword_set(bigh2) then begin & Np=2.*Nh2 & endif
avfactor=2.21e+21  ; Guver & Ozel, 2009
if keyword_set(av) then begin & Np=Np/avfactor & endif   
;
;
Nplot=Np

print,"NHI",Nhi
print,"NH2",Nh2
print,"Np",Nplot

   
;
;
mn=min(Nplot) & mx=max(Nplot) ; gradient color based only on velocities on plot
lines=100. & spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing -3
if keyword_set(av) then levels=(mn-spacing)+findgen(lines)*spacing
;
;
;
colors=findgen(lines)*2.45 
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title = 'Proton Column Density in Cyg OB2'
if keyword_set(av) then begin & title = 'Extinction in Cyg OB2' & endif
if keyword_set(hi) then begin & title = title + ' (HI only)' & endif
if keyword_set(h2) then begin
   title = title + ' (' + textoidl('H_{2} only)')
endif
;
;
;
;
;
contour,Nplot,plotgl,plotgb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
  yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,charsize=2.5,$
  charthick=2.5,xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors
;
if keyword_set(more) then begin
   labels=fltarr(n_elements(levels))+1
   contour,Nplot,plotgl,plotgb,levels=levels,/overplot,/noerase,$
           c_labels=labels,color=!red
endif
;
;
;
Np_avg=avg(Nplot[where(Nplot gt 0)])
if keyword_set(stats) then begin
   print,"Average NHI >0 :",avg(Nhi[where(Nhi gt 0)])
   print,"Median  NHI >0 :",median(Nhi[where(Nhi gt 0)])
   print,"Average NH2 >0 :",avg(Nh2[where(Nh2 gt 0)]), $
         " OR ",avg(ncfa_mini[where(ncfa_mini gt 0)])*xco 
   print,"Median  NH2 >0 :",median(Nh2[where(Nh2 gt 0)])
   print,"Average  Np >0 :",avg(Nplot[where(Nplot gt 0)]),$
         " OR ",7.61290e+21 + avg(Nhi[where(Nhi gt 0)])
   print,"Median   Np >0 :",median(Nplot[where(Nplot gt 0)])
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
  def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify 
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
;
;
;
;
; Read and plot WISE HII regions on contour
if keyword_set(whii) then begin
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
;
;
;
; Draw 50 pc par if keyword is passed
if keyword_set(bar) then begin
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,80.25,.25,theta,'50 pc',charsize=1.5,$
              charthick=2.0,thick=2.0,color=!white
endif
;
;
;
;
;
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
;   atop the existing contour
scl=make_array(2,lines)
; Find the highest index, hst, in levels in the displayed
;   contour (since there is a buffer of a few levels between
;   the max value and the max of levels)
hst=max(where(abs(levels-mx) eq min(abs(levels-mx))))
; Start at index 1 because levels starts 1 level
;     below the min value on the contour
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
xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,$
       charthick=2,/normal,orientation=270
;
;
;
if keyword_set(mass) then begin
   miniv0  = -1.128982E+02
   minidv =  6.501820E-01
   minivlsr=findgen(256)
   minivlsr=minivlsr*minidv+miniv0
   minigl0 = 8.700000E+01
   minidl = -1.250000E-01
   minigl=findgen(121)
   minigl=minigl*minidl+minigl0
   minigb0 = -4.000000
   minidb = +1.250000E-01
   minigb=findgen(73)
   minigb=minigb*minidb+minigb0
   ;
   minivimin=min(where(abs(minivlsr - vmin) eq min(abs(minivlsr - vmin))))
   minivimax=min(where(abs(minivlsr - vmax) eq min(abs(minivlsr - vmax))))
   ;
   nl=n_elements(minigl)
   nb=n_elements(minigb)
   ;
   bzero  = 5.839462E+00 & bscale = 2.109709E-04
   ;
   arr=make_array(nl,nb)
   for i=0,nl-1 do begin
      for j =0,nb-1 do begin
         x=mini[*,i,j]         ; grab velocities
         idx=where(x eq -32768, count) ; identify invalid values
         spect=float(x)*bscale+bzero   ; convert to km/s
         if count ne 0 then spect[idx]=0 ; set invalid values to 0
                                ;  (i.e. not on contour) 
         spect=spect[minivimin:minivimax] ; select desired velocity range
         sumspect=total(spect)            ; integrate
         wco=sumspect*minidv
         arr[i,j]=wco
         cygcenter=[80.224456,0.78422334]
         if sqrt((minigl[i]-cygcenter[0])^2+$
                 (minigb[j]-cygcenter[1])^2) gt cygsize $
         then arr[i,j]=0
      endfor
   endfor
   ;
   z=where(arr lt 0.000) & arr[z] = 0 ; remove negative values
   XCO=2.0e20
   arr=arr*XCO
   ; Make the mass calculations and print out the comparison
   ; First follow Schneider (2006)
   ms=arr*6.6e-24 
   d=1.37e+03
   a=abs(minidl*minidb)*n_elements(where(ms gt 0))
   ms=ms*abs(minidl*minidb)*d^2
   ms=total(ms)
   ; Now follow Wright (2016)
   u=2*1.008               ; atomic mass of hydrogen
   mh=1.6727e-27           ; mass of hydrogen atom in kg
   nh=avg(Nplot[where(Nplot gt 0)])
   pc2cm=3.085677e+18           ; convert pc to cm
   r=cygsize/!radeg*d*pc2cm     ; radius in cm of plotted region
   msun=2.00e30
   mw=u*mh*nh*!pi*r*r/msun
   ; Print out the results
   fmt0='(a15,1x,f6.2,1x,a22)'
   fmt1='(i8,1x,a26)'
   fmt2='(a39,1x,f5.2)'
   print,"The mass of the",r/pc2cm,"pc plotted region is:",format=fmt0
   print,ms,"using Schneider's method",format=fmt1
   print,mw,"using Wright's method",format=fmt1
   print,"The ratio of the calculations (S:W) is ",ms/mw,format=fmt2
   
endif
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
