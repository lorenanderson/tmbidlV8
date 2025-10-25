pro ebhiscob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
                  vmin=vmin,vmax=vmax,more=more,ps=ps,help=help
;+
; NAME: EBHISCOB2
;       
;        =============================================================
;        Syntax: ebhiscob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                          vmin=vmin,vmax=vmax,box=box,$
;                          help=help,ps=ps
;        =============================================================
;
;   ebhiscob2  HI EBHIS ananlysis: produces an l-b map of 
;   ---------  HI for 6x4 degree region of sky centered at Galactic
;              Longitude 80 deg and Galactic Latitude 0 deg, thus
;              covering the Cyg OB2 region
;
;
;  
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;                       in Cyg X range [72.875,86.750]
;              xmax - maximum desired Galactic Longitude in degrees  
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
if Keyword_Set(help) then begin & get_help,'ebhiscob2' & return & endif 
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
;
;
;
; Set up glong and glat arrays for plotting; the sizes correspond to
; the number of pixels in the Cyg X range
;
nglong=406
glongspacing=2*0.035
nglat=406
glatspacing=2*0.025
glong=findgen(nglong)*glongspacing + 72
glat =findgen(nglat)*glatspacing - 15.0 
;
;
; Create an array with six columns where the columns are RA index,
; DEC index, GL plot index, and GB plot index, GL index, and GB index,
; respectively. The plot indices are used for the contour, but not all
; intensities are properly mapped using these indices (but it is the
; best way to make the plot look good). The GL and GB indices are used
; to ensure that all intensities are included in the measurement of
; intensity
;
; Calculate GL and GB indices using a least distance calculation with
; respect to the glong and glat arrays (above)
;
arr=make_array(6,56090) ; There are 56090 columns because that is the number of 
                        ; points in the Cyg X range
count=0
nums=make_array(nglong,nglat)
testgl=[]
testgb=[]
for i=0,406 do begin ; for every RA
    for j=0,406 do begin ; for every DEC
        euler,ra[i],dec[j],gl,gb,select=1 ; convert RA and DEC to GL and GB
        ; save values in desired (GL,GB) range
        if (gl ge 72.875 and gl le 86.750 and gb ge -4.000 and gb le 5.000)$
        then begin
           testgl=[testgl,gl]
           testgb=[testgb,gb]
           arr[0,count]=i       ; store RA index
           arr[1,count]=j       ; store DEC index
           glpt=min(where(abs(glong - gl) - min(abs(glong - gl)) lt 0.17)) 
           gbpt=min(where(abs(glat - gb) - min(abs(glat - gb)) lt 0.11)) 
           arr[2,count]=glpt    ; store GL plot index
           arr[3,count]=gbpt    ; store GB plot index
           nums[glpt,gbpt]=nums[glpt,gbpt]+1
           count=count+1
                   endif
     endfor
endfor
nums=1/nums
nums[where(~finite(nums))]=0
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
plotwhi=make_array(nglong,nglat)     ; (GL,GB)
for i=0,56089 do begin
    int=ebhis[arr[0,i],arr[1,i],*] ; Use RA and DEC indices to get intensity
    plotint=int[vimin:vimax]
    plotint=total(plotint)             
    plotwhi[arr[2,i],arr[3,i]]= plotwhi[arr[2,i],arr[3,i]]+plotint 
endfor
;
zidx=where(plotwhi eq 0.000) & plotwhi[zidx]=1d15 ; Take care of zero values 
whi=plotwhi
plotwhi=plotwhi*1.823e+18
plotwhi=plotwhi*nums
;
; Make a contour plot:
; Begin by setting range of contour; default is 4x4 deg region around Cyg OB2
;
if ~keyword_set(xmin) then begin & xmin=77.000 & endif
if ~keyword_set(xmax) then begin & xmax=83.000 & endif
if ~keyword_set(ymin) then begin & ymin=-2.000 & endif
if ~keyword_set(ymax) then begin & ymax=2.000  & endif
;
; Set number of contours and spacing for plot
;
mn=min(plotwhi[where(plotwhi gt 0)]) ;& mx=max(plotwhi[where(plotwhi lt 1d30)])
mx=max(plotwhi[where(plotwhi le 0.99*max(plotwhi))])
lines=55.
spacing=(mx-mn)/(lines-3.)
levels=(mn-spacing)+findgen(lines)*spacing
colors=findgen(lines)*4
;
;
xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
title='EBHIS Integrated HI'
;
; Plot a black and white gradient
;
contour,plotwhi,glong,glat,levels=levels,xtitle=xlab,ytitle=ylab,$
        title=title,/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,$
        ythick=2.5,xrange=[xmax,xmin],yrange=[ymin,ymax],/fill,$
        /isotropic,c_colors=colors
;
;
if keyword_set(more) then begin
   contour,plotwhi,glong,glat,levels=levels,c_labels=fltarr(lines)+1,$
           color=!black,/overplot,/noerase
endif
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
zidx=where(plotwhi eq 0.000) & plotwhi[zidx]=1d15 ; Take care of zero values
;
;
;
;
;
scl=make_array(2,lines-1)
; Find the highest index, hst, in levels in the displayed contour
;     (since there is a buffer of a few levels between the max value
;      and the max of levels)
hst=min(where(abs(levels-mx) eq min(abs(levels-mx))))
;
for i=0,hst do begin & scl[0,i]=levels[i+1] & scl[1,i]=levels[i+1] & endfor
ylab=textoidl('W_{HI} [Kkms^{-1}]')
position=[.91,.15,.95,.80]
;
; Plot the scale bar
;
contour,scl,findgen(2),levels[1:lines-1],/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),/ystyle,charsize=1.5,yticks=4,$
        /fill,xminor=1,yminor=1
;
; Write label for scale bar
;
xyouts,position[0]+.055,position[1]+.325,ylab,align=0.5,$
       charsize=2.5,charthick=2,/normal,orientation=270
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
