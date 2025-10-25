pro masscalc2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
           av=av,stats=stats,cygsize=cygsize,vmin=vmin,vmax=vmax,$
           mass=mass,override=override,help=help,ps=ps
;+
; NAME: MASSCALC2
;       
;        ==============================================================
;        Syntax:masscalc2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                        av=av,stats=stats,cygsize=cygsize,vmin=vmin,$
;                        vmax=vmax,mass=mass,override=override,help=help,ps=ps
;        ==============================================================
;
;   masscalc2  same as masscalc, but for center at 80.2,0.9
;   ---------
;            
;         
;
;
;   KEYWORDS:  xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              vmin - define minimum VLSR. Default is -20 km/s
;              vmax - define maximum VLSR. Default is 40 km/s
;                av - plot extinction, Av, instead of colden
;             stats - print the proton column density in the region  
;           cygsize - set the angular size of Cyg OB2 for near
;                     (default is 1 deg)  
;              mass - calculate and print the gas mass in the
;                     association
;          override - give specific value of Np to be used in calculation  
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
if Keyword_Set(help) then begin & get_help,'masscalc' & return & endif 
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
cygcenter=[80.2,0.9]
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
if ~keyword_set(vmin) then vmin=-10
if ~keyword_set(vmax) then vmax=20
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
;labgb_idx=where(labgb ge 0.5 and labgb le 1.5)
labgb_idx=where(labgb ge 1.0 and labgb le 1.0)
labgb=labgb[labgb_idx] & nlabgb=n_elements(labgb)
xmn=min(labgl_idx) & ymn=min(labgb_idx)
;
Nhi=[]
;
;
; Take care of scaling for each pixel (bzero and bscale given in header)
bzero=7.000e1 & bscale=2.500e-3
;
for i=0,nlabgl-1 do begin
   for j =0,nlabgb-1 do begin
      x=lab[xmn+i,ymn+j,*]               ; grab velocities
      idx=where(x eq -32768, count)      ; identify invalid values
      spect=float(x)*bscale+bzero        ; convert to km/s
      if count ne 0 then spect[idx]=0    ; set invalid values to 0 
      spect=spect[labvimin:labvimax]
      sumspect=total(spect)
      whi=sumspect*labdv        ; integrate
      Nhi=[Nhi,whi]
   endfor
endfor
;
;
Nhi=1.823e18*Nhi
mNhi=median(Nhi[where(Nhi gt 0)])
Nhi=avg(Nhi[where(Nhi gt 0)])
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
;minigl_idx=where(minigl ge xmin-.9999*abs(minidl) and $
;                 minigl le xmax+.9999*abs(minidl))
minigl_idx=where(minigl ge 79.7 and minigl le 80.8)
minigl=minigl[minigl_idx]
mininl=n_elements(minigl)
;minigb_idx=where(minigb ge ymin-.9999*abs(minidb) and $
;                 minigb le ymax+.9999*abs(minidb))
minigb_idx=where(minigb ge 0.25 and minigb le 1.375)
minigb=minigb[minigb_idx]
mininb=n_elements(minigb)
xmn=min(minigl_idx) & ymn=min(minigb_idx)
;
;
;
Nh2=[]
for i=0,mininl-1 do begin
    for j =0,mininb-1 do begin
       x=mini[*,i+xmn,j+ymn] ; grab velocities
       idx=where(x eq -32768, count)    ; identify invalid values
       spect=float(x)*bscale+bzero ; convert to km/s
       if count ne 0 then spect[idx]=0 ; set invalid values to 0 
       spect=spect[minivimin:minivimax] ; select desired velocity range
       sumspect=total(spect)    ; integrate
       wco=sumspect*minidv
       if sqrt((minigl0[i+xmn]-cygcenter[0])^2 + $
               (minigb0[j+ymn]-cygcenter[1])^2) le cygsize then Nh2=[Nh2,wco]
     endfor
endfor
;
;
;
xco=2.e20   ; Value accepted in Heyer & Dame A&A paper
Nh2=xco*Nh2 ; N_H2 = X_CO * W_CO
mNh2=median(Nh2[where(Nh2 gt 0)])
Nh2=avg(Nh2[where(Nh2 gt 0)])
;
mNp=mNhi+mNh2
Np=Nhi+2.*Nh2
if keyword_set(override) then begin
   mNp=override
   Np=override
endif
;
;
;
if keyword_set(stats) then begin
   print,"Average NHI >0 :",Nhi
   print,"Median  NHI >0 :",mNhi
   print,"Average NH2 >0 :",Nh2       
   print,"Median  NH2 >0 :",mNh2
   print,"Average  Np >0 :",Np
   print,"Median   Np >0 :",mNp
endif
;
;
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
   pc2cm=3.085677e+18           ; convert pc to cm
   r=cygsize/!radeg*d*pc2cm     ; radius in cm of plotted region
   rangle=cygsize
   aangle=!pi*rangle^2
   msun=2.00e30
   mw=u*mh*Np*!pi*r*r/msun
   ; Print out the results
   fmt0='(a15,1x,f6.2,1x,a22)'
   fmt1='(i8,1x,a26)'
   fmt2='(a39,1x,f5.2)'
   fmt3='(a33,1x,f6.3,1x,a5)'
   print,"The mass of the",r/pc2cm,"pc plotted region is:",format=fmt0
   print,ms,"using Schneider's method",format=fmt1
   print,mw,"using Wright's method",format=fmt1
   print,"The ratio of the calculations (S:W) is ",ms/mw,format=fmt2
   print,"The area of the plotted region is",aangle,"deg^2",format=fmt3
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
