pro np,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
           vmin=vmin,vmax=vmax,more=more,$
           hi=hi,h2=h2,ps=ps,help=help
;+
; NAME: NP
;       
;        =============================================================
;        Syntax: np,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       vmin=vmin,vmax=vmax,box=box,$
;                       hi=hi,h2=h2,help=help,ps=ps
;        =============================================================
;
;   np     HI EBHIS ananlysis: produces an l-b map of 
;   ------     HI for 6x4 degree region of sky centered at Galactic
;              Longitude 80 deg and Galactic Latitude 0 deg, thus
;              covering the Cyg OB2 region
;
;
;  
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;                       in Cyg X range [72.875,86.750]
;              xmax - maximum desired Galactic Longitude in degrees             
;                       in Cyg X range [72.875,86.750]
;              ymin - minimum desired Galactic Latitude in degrees
;                       in Cyg X range [-4.000,5.000]
;              ymax - maximum desired Galactic Latitude in degrees
;                       in Cyg X range [-4.000,5.000]
;              vmin - minimum desired velocity in km/s; must be
;                     greater than -600 km/s
;              vmax - maximum desired velocity in km/s; must be less
;                     than 600 km/s
;              box  - draw a box around the Cygnus OB2 region
;              more - draw labeled contours on top of grayscale  
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 29 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'np' & return & endif 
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
if ~keyword_set(xmin) then begin & xmin=72.875 & endif
if ~keyword_set(xmax) then begin & xmax=86.750 & endif
if ~keyword_set(ymin) then begin & ymin=-4.000 & endif
if ~keyword_set(ymax) then begin & ymax=5.000  & endif
;
fname='/data/hi/ebhis/CAR_C16.fit'
ebhis=mrdfits(fname,0,hdr,status=status,/silent)
; 
; Define RA, DEC, and velocity arrays
;
ra0=310.
dra=.0542733333333333 
ra=findgen(407)-202.5
ra=reverse(ra)
ra=ra*dra+ra0
dec0=29.0
ddec=.0542733333333333
dec=findgen(407)
dec=dec0+dec*ddec
v=findgen(945)
dv=1200./945.
v=v*dv
v=v-600.
;
; Set up glong and glat arrays for plotting; the sizes correspond to
; the number of pixels in the Cyg X range
;
v0    = -1.128982E+02
dv    = 6.501820E-01
vlsr  = findgen(256)
vlsr  = vlsr*dv + v0
glco0 =  8.700000E+01
dl    = -1.250000E-01
glco  = findgen(121)
glco  = glco*dl + glco0
gbco0 = -4.000000
db    = +1.250000E-01
gbco  = findgen(73)
gbco  = gbco*db + gbco0
;
glong=glco
glat=gbco
;
;
; Create an array with four columns where the columns are RA index,
; DEC index, GL plot index, and GB plot index, respectively.
;
; Calculate GL and GB indices using a least distance calculation with
; respect to the glong and glat arrays (above)
;
;
; Make array with 56090 columns---the number of points in the Cyg X range
arr=make_array(6,56090) 
count=0
nums=make_array(121,73)
for i=0,406 do begin                      ; for every RA
    for j=0,406 do begin ; for every DEC
        euler,ra[i],dec[j],gl,gb,select=1 ; convert RA and DEC to GL and GB
        if (gl ge 72.875 and gl le 86.750 and gb ge -4.000 and gb le 5.000) $
        then begin
           arr[0,count]=i       ; store RA index
           arr[1,count]=j       ; store DEC index
           glpt=(where(abs(glong - gl) eq min(abs(glong - gl)))) ; GL index
           gbpt=(where(abs(glat - gb) eq min(abs(glat - gb))))   ; GB index
           arr[2,count]=glpt    ; store GL plot index
           arr[3,count]=gbpt    ; store GB plot index
           nums[glpt,gbpt]=nums[glpt,gbpt]+1
           count=count+1
        endif
     endfor
endfor
;
; Extract the corresponding indices from the array and calculate the
; integrated HI intensity, storing the value in the array WHI
;
vimin=0
vimax=944
if keyword_set(vmin) then begin 
    vimin=min(where(abs(v - vmin) eq min(abs(v - vmin))))
 endif
if keyword_set(vmax) then begin
    vimax=min(where(abs(v - vmax) eq min(abs(v - vmax))))
 endif
;
plotwhi=make_array(121,73) ; (GL,GB)
whi=make_array(121*2,73*2) ; (GL,GB)
for i=0,56089 do begin
    int=ebhis[arr[0,i],arr[1,i],*] ; Use RA and DEC indices to get intensity
    plotint=int[vimin:vimax]
    plotint=total(plotint)             ; Integrate
    plotwhi[arr[2,i],arr[3,i]]=plotwhi[arr[2,i],arr[3,i]]+plotint 
    int=int[vimin:vimax]           ; Set velocity range for intensity
    int=total(int)                 ; Integrate for intensity
    whi[arr[4,i],arr[5,i]]=int;+whi[arr[4,i],arr[5,i]]
endfor
;
nums[where(nums eq 0)]=1
plotwhi=plotwhi/nums
;
Nhi=plotwhi*1.823e+18
;
;
;
;
;
;
; Read in CfA 1.2m data
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
v0    = -1.128982E+02
dv    = 6.501820E-01
vlsr  = findgen(256)
vlsr  = vlsr*dv + v0
glco0 =  8.700000E+01
dl    = -1.250000E-01
glco  = findgen(121)
glco  = glco*dl + glco0
gbco0 = -4.000000
db    = +1.250000E-01
gbco  = findgen(73)
gbco  = gbco*db + gbco0
;
; Extract velocities
viminco=0
vimaxco=255
if keyword_set(vmin) then begin 
    viminco=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
 endif
if keyword_set(vmax) then begin
    vimaxco=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
endif
;
bzero  = 5.839462E+00
bscale = 2.109709E-04
;
;
nl=121
nb=73
;
;
ncfa=make_array(nl,nb)
for i=0,nl-1 do begin
   for j =0,nb-1 do begin
      x=mini[*,i,j]            ; grab velocities
      idx=where(x eq -32768, count)    ; identify invalid values
      spect=float(x)*bscale+bzero      ; convert to km/s
      if count ne 0 then spect[idx]=0  ; set invalid values to 0 
       spect=spect[viminco:vimaxco] ; select desired velocity range
       sumspect=total(spect)        ; integrate
       wco=sumspect*dv
       ncfa[i,j]=wco
    endfor
endfor
;
xco=2.e20 ; Value accepted in Heyer & Dame A&A paper
Nh2=xco*ncfa ; N_H2 = X_CO * W_CO
z=where(Nh2 lt 0.000) & Nh2[z]=0.000
;
;
;
;
; Set the Np value for the plot and calculation
;
Np=Nhi+2*Nh2
;
; Change if either hi or h2 keyword is set
if keyword_set(hi) then begin
   Np=Nhi
endif
if keyword_set(h2) then begin
   Np=Nh2
endif 
;
minl=min(where(abs(glong - xmin) lt .001))
maxl=max(where(abs(glong - xmax) lt .001))
minb=min(where(abs(glat - ymin) lt .001))
maxb=max(where(abs(glat - ymax) lt .001))
Np=Np[maxl:minl,*]
Np=Np[*,minb:maxb]
plotgl=glong[maxl:minl]
plotgb=glat[minb:maxb]
;
;
;
;
; Make a contour plot:
;
; Set min values, number of contours, and spacing for plot
mn=min(Np[where(Np gt 0)]) & mx=max(Np)
;
lines=100.
spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing
colors=findgen(lines)*2.45
;
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title='N(p)'
;
; Change title to match plot, if necessary
if keyword_set(hi) then begin
   title='N(HI)'
endif
if keyword_set(h2) then begin
   title=textoidl('N(H_{2})')
endif
;
;
;
;
;
;
; Plot a black and white gradient
;
contour,Np,plotgl,plotgb,levels=levels,xtitle=xlab,ytitle=ylab,$
        title=title,/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,$
        ythick=2.5,xrange=[xmax,xmin],yrange=[ymin,ymax],/fill,/isotropic,$
        c_colors=colors
;
;
; If the keyword is set, draw labeled contours
if keyword_set(more) then begin
   contour,np,glong,glat,levels=levels,c_labels=fltarr(lines)+1,color=!black,$
           /overplot,/noerase
endif
;
;
;
; Add a legend giving velocity range
;
if ~keyword_set(vmin) then begin & vmin=-600 & endif
if ~keyword_set(vmax) then begin & vmax= 600 & endif
lower=strtrim(string(round(vmin)),1) &  upper=strtrim(string(round(vmax)),1)
unit=textoidl('kms^{-1}')
leq=textoidl('\leq V_{LSR} \leq')
al_legend,lower+unit+leq+upper+unit,$
    /left_legend,/bottom,background_color=!black,charsize=1.5
;
;
;
;
;
;
;
; Read and plot Cyg OB2 stars
;
fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
num = n_elements(rah)
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glong = fltarr(num) & glat = fltarr(num)
glactc, ra, dec, 2000., glong, glat, 1
sort=['W*','D', 'A', 'N','O3*','O4*','O5*','O6*','O7*','O8*','O9*','I',$
      'B0*','E','L','R','B1*','Y','B','A','B2*','B3*','B4*','B5*']
for i=0,5 do begin
   case i of 
   0: begin & type='W'        & end
   1: begin & type='O3 to O6' & end
   2: begin & type='O7 to O9' & end
   3: begin & type='B1'       & end
   4: begin & type='B2'       & end
   5: begin & type='B3 to B5' & end
   else: begin & end
   endcase
   w=where(strmatch(sptype,sort[4*i]) or strmatch(sptype,sort[4*i+1]) $
           or strmatch(sptype,sort[4*i+2]) or strmatch(sptype,sort[4*i+3]))
   clr=!red
   syms,1,1,1
   oplot,glong[w],glat[w],color=clr,psym=8
endfor
;
;
;
;
; Read and plot WISE HII regions on contour
; 
fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
read_table, fname, data=data, /silent
glong=data.glong
glat=data.glat
valid=where(data.vlsr gt -900.) & glong=glong[valid] & glat=glat[valid]
neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
;
syms, 1, 1, 1
cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
oplot, glong[cyg], glat[cyg], psym=8, color=!blue
;
if keyword_set(box) then begin
    xmin=79.5000 & xmax=81.000 & ymin=0.000 & ymax=1.500
    plots,xmin,ymin & plots,xmin,ymax,/continue,thick=2.5
    plots,xmin,ymax & plots,xmax,ymax,/continue,thick=2.5
    plots,xmax,ymax & plots,xmax,ymin,/continue,thick=2.5
    plots,xmax,ymin & plots,xmin,ymin,/continue,thick=2.5
 endif
;
; Now make a scale bar for the intensities
;
zidx=where(whi eq 0.000) & whi[zidx]=1d15 ; Take care of zero values
;
; Make an array, z, that has the correct values for intensities and
; maps on to the currently displayed contour. Note: the only reason
; that this more accurate contour is not display is purely aesthetic
;
z=make_array(121,73)
for i=0,120 do begin
    for j=0,72 do begin
        x=[whi[i*2,j*2],whi[i*2+1,j*2],whi[i*2,j*2+1],whi[i*2+1,j*2+1]]
        z[i,j]=avg(x[where(x ne 0 and x lt 1d10)])
     endfor
 endfor
;
;
scl=make_array(2,lines-1)
; Find the highest index, hst, in levels in the displayed contour
;    (since there is a  buffer of a few levels between the max value
;    and the max of levels)
hst=min(where(abs(levels-mx) eq min(abs(levels-mx))))
;
for i=0,hst do begin & scl[0,i]=levels[i+1] & scl[1,i]=levels[i+1] & endfor
;
ylab=textoidl('N(p) [cm^{-2}]')
position=[.91,.15,.95,.80]
;
; Plot the scale bar
;
contour,scl,findgen(2),levels[1:lines-1],/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),/ystyle,charsize=1.5,yticks=4,$
        /fill,xminor=1,yminor=1
;
;
;
; Write label for scale bar
;
xyouts,position[0]+.055,position[1]+.325,ylab,$
       align=0.5,charsize=2.5,charthick=2,/normal,orientation=270
;
;
;
;
;
;
; Now make a calculation of the density in the region immediately
;     surrounding Cyg OB2
cygcenter=[80.224456,0.78422334]
reff=10.1/60.
cygsize=2*reff
nl=n_elements(plotgl)
nb=n_elements(plotgb)
nps=[]
for i=0,nl-1 do begin
   for j=0,nb-1 do begin
      d=sqrt((plotgl[i]-cygcenter[0])^2+(plotgb[j]-cygcenter[1])^2)
      if d le cygsize then nps=[nps,Np[i,j]]
   endfor
endfor
avgNp=avg(nps)
print,avgNp
d=1.37e+03
u=2*1.008                ; atomic mass of hydrogen
mh=1.6727e-27            ; mass of hydrogen atom in kg
pc2cm=3.085677e+18       ; convert pc to cm
r=cygsize/!radeg*d*pc2cm ; radius in cm of plotted region
rangle=cygsize
aangle=!pi*rangle^2
msun=2.00e30
mw=u*mh*avgNp*!pi*r*r/msun
print,'Mass',mw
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
