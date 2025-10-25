pro np,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
       vmin=vmin,vmax=vmax,more=more,circle=circle,$
       hi=hi,h2=h2,cygcenter=cygcenter,s16box=s16box,$
       cygsize=cygsize,zoom=zoom,cgps=cgps,cavity=cavity,$
       cavsize=cavsize,cavcenter=cavcenter,stars=stars,$
       dh=dh,levs=levs,whii=whii,clemens=clemens,clstars=clstars,$
       nobar=nobar,noleg=noleg,xticks=xticks,ps=ps,help=help
;+
; NAME: NP
;       
;        =============================================================
;        Syntax: np,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$   
;                 vmin=vmin,vmax=vmax,more=more,circle=circle,$       
;                 hi=hi,h2=h2,cygcenter=cygcenter,s16box=s16box,$     
;                 cygsize=cygsize,zoom=zoom,cgps=cgps,cavity=cavity,$
;                 cavsize=cavsize,cavcenter=cavcenter,stars=stars,$
;                 dh=dh,levs=levs,whii=whii,clemens=clemens,$
;                 clstars=clstars,xticks=xticks,ps=ps,help=help
;     =============================================================
;       np     Draw a map of proton column density  
;       --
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
;                     greater than -600 km/s (default is -10 km/s)
;              vmax - maximum desired velocity in km/s; must be less
;                     than 600 km/s (default is +20 km/s)
;              box  - draw a box around the Cygnus OB2 region
;              more - draw labeled contours on top of grayscale
;            circle - draw a circle showing the Cyg OB2 region
;         cygcenter - define the center of the association as [gl,gb]
;            s16box - draw the range of boxes in Schneider et al. 2016
;              cgps - draw cgps contours
;              levs - with cgps keyword, the number of contours to be drawn  
;                dh - with cgps keyword, draws downhill lines on contours  
;            cavity - if keyword circle is passed, draw the cavity
;           cavsize - with cavity keyword, changes size of cavity
;         cavcenter - with cavity keyword, sets center of cavity
;             stars - plot stars from Wright et al 2015
;              whii - plot HII regions from the WISE catalog
;           clemens - plot Clemens' vectors
;           clstars - run the clstars code
;             nobar - don't draw scalebar
;             noleg - don't draw legend
;            xticks - same as default keyword in PLOT procedure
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
dist=1.37e+3 ; pc
if ~keyword_set(cgycenter) then cygcenter=[80.224456,0.78422334]
reff=10.1/60.
if ~keyword_set(cygsize) then cygsize=2*reff
e_cygsize=0.9/60.
;
if ~keyword_set(xmin) then begin & xmin=72.875 & endif
if ~keyword_set(xmax) then begin & xmax=86.750 & endif
if ~keyword_set(ymin) then begin & ymin=-4.000 & endif
if ~keyword_set(ymax) then begin & ymax=5.000  & endif
;
if keyword_set(zoom) then begin
   xmin=79.5 & xmax=81
   ymin=-1e-13 & ymax=1.5
endif
;
if ~keyword_set(xticks) then xticks=3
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
; Make array with 56090 columns---the number of points in the Cyg X
; range
if ~keyword_set(hi) then begin
   arr=make_array(6,56090) 
   count=0
   nums=make_array(121,73)
   for i=0,406 do begin                   ; for every RA
      for j=0,406 do begin                ; for every DEC
         euler,ra[i],dec[j],gl,gb,select=1 ; convert RA and DEC to GL and GB
         if (gl ge 72.875 and gl le 86.750 and gb ge -4.000 and gb le 5.000) $
         then begin
            arr[0,count]=i      ; store RA index
            arr[1,count]=j      ; store DEC index
            glpt=(where(abs(glong - gl) eq min(abs(glong - gl)))) ; GL index
            gbpt=(where(abs(glat - gb) eq min(abs(glat - gb))))   ; GB index
            arr[2,count]=glpt   ; store GL plot index
            arr[3,count]=gbpt   ; store GB plot index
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
   if ~keyword_set(vmin) then vmin=-10
   if ~keyword_set(vmax) then vmax=20
   vimin=min(where(abs(v - vmin) eq min(abs(v - vmin))))
   vimax=min(where(abs(v - vmax) eq min(abs(v - vmax))))
   ;
   ;
   plotwhi=make_array(121,73)   ; (GL,GB)
   whi=make_array(121*2,73*2)   ; (GL,GB)
   for i=0,56089 do begin
      int=ebhis[arr[0,i],arr[1,i],*] ; Use RA and DEC indices to get intensity
      plotint=int[vimin:vimax]
      plotint=total(plotint)    ; Integrate
      plotwhi[arr[2,i],arr[3,i]]=plotwhi[arr[2,i],arr[3,i]]+plotint 
      int=int[vimin:vimax]      ; Set velocity range for intensity
      int=total(int)            ; Integrate for intensity
      whi[arr[4,i],arr[5,i]]=int ;+whi[arr[4,i],arr[5,i]]
   endfor
   ;
   nums[where(nums eq 0)]=1
   plotwhi=plotwhi/nums
endif else begin
   ; See ebhsiscob2.pro for rationale
   nglong=406
   glongspacing=2*0.035
   nglat=406
   glatspacing=2*0.025
   glong=findgen(nglong)*glongspacing + 72
   glat =findgen(nglat)*glatspacing - 15.0 
   ;
   arr=make_array(6,56090)
   count=0
   nums=make_array(nglong,nglat)
   testgl=[]
   testgb=[]
   for i=0,406 do begin                   ; for every RA
      for j=0,406 do begin                ; for every DEC
         euler,ra[i],dec[j],gl,gb,select=1 ; convert RA and DEC to GL and GB
                                ; save values in desired (GL,GB) range
         if (gl ge 72.875 and gl le 86.750 and gb ge -4.000 and gb le 5.000)$
         then begin
            testgl=[testgl,gl]
            testgb=[testgb,gb]
            arr[0,count]=i      ; store RA index
            arr[1,count]=j      ; store DEC index
            glpt=min(where(abs(glong - gl) - min(abs(glong - gl)) lt 0.17)) 
            gbpt=min(where(abs(glat - gb) - min(abs(glat - gb)) lt 0.11)) 
            arr[2,count]=glpt   ; store GL plot index
            arr[3,count]=gbpt   ; store GB plot index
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
   plotwhi=make_array(nglong,nglat) ; (GL,GB)
   for i=0,56089 do begin
      int=ebhis[arr[0,i],arr[1,i],*] ; Use RA and DEC indices to get intensity
      plotint=int[vimin:vimax]
      plotint=total(plotint)             
      plotwhi[arr[2,i],arr[3,i]]= plotwhi[arr[2,i],arr[3,i]]+plotint 
   endfor
   ;
   zidx=where(plotwhi eq 0.000) & plotwhi[zidx]=1d15 ; Take care of zero values 
   whi=plotwhi
   plotwhi=plotwhi*nums
endelse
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
; Change if either hi or h2 keyword is set
if keyword_set(hi) then begin
   Np=Nhi
endif 
if keyword_set(h2) then begin
   Np=Nh2
endif
if ~keyword_set(h2) and ~keyword_set(hi) then begin
   Np=Nhi+2*Nh2
endif
;  
;
;
if ~keyword_set(hi) then begin
   diff=0.001
   minl=min(where(abs(glong - xmin) lt diff))
   maxl=max(where(abs(glong - xmax) lt diff))
   minb=min(where(abs(glat - ymin) lt diff))
   maxb=max(where(abs(glat - ymax) lt diff))
   ;
   Np=Np[maxl:minl,*]
   Np=Np[*,minb:maxb]
   Nhi=Nhi[maxl:minl,*]
   Nhi=Nhi[*,minb:maxb]
   Nh2=Nh2[maxl:minl,*]
   Nh2=Nh2[*,minb:maxb]
   plotgl=glong[maxl:minl]
   plotgb=glat[minb:maxb]
endif else begin
   plotgl=glong
   plotgb=glat
endelse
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
if keyword_set(hi) then begin
   mn=min(Np[where(Np gt 0)])
   mx=max(Np[where(Np le 0.99*max(Np))])
   lines=55.
   spacing=(mx-mn)/(lines-3.)
   levels=(mn-spacing)+findgen(lines)*spacing
   colors=findgen(lines)*4
endif
;
;
;
xlab='Galactic Longitude' & ylab='Galactic Latitude'
title='';'N(p)'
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
        c_colors=colors,xticks=xticks
;
;
; If the keyword is set, draw labeled contours
if keyword_set(more) then begin
   if keyword_set(s16box) then begin
      morelevels=findgen(10)*2e+21
   endif else begin
      morelevels=levels
   endelse
   contour,Np,plotgl,plotgb,levels=morelevels,c_labels=fltarr(lines)+1,$
           color=!black,/overplot,/noerase
endif
;
if keyword_set(cgps) then begin
   ; Plot emission contours from CGPS 
   ;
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
   def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db 
   l1=def_l+7.675e+01 & b1=def_b + 3.000
   l2=def_l+7.675e+01 & b2=def_b - 1.000
   l3=def_l+8.075e+01 & b3=def_b + 3.00
   l4=def_l+8.075e+01 & b4=def_b - 1.000
   ;
   nan1=where(~finite(reg1)) & reg1[nan1]=0
   nan2=where(~finite(reg2)) & reg2[nan2]=0
   nan3=where(~finite(reg3)) & reg3[nan3]=0
   nan4=where(~finite(reg4)) & reg4[nan4]=0
   ;
   all=[reg1,reg2,reg3,reg4]
   cgpsmax=max(all)
   cgpsmin=min(all[where(all gt 0)])
   if ~keyword_set(levs) then levs=301
   em_levels=findgen(levs)*cgpsmax/(levs-1)+cgpsmin
   c_thick=em_levels/(max(em_levels)-min(em_levels))*150
   contour,reg1,l1,b1,levels=em_levels,/overplot,c_colors=!red,$
           downhill=dh,c_thick=c_thick
   contour,reg2,l2,b2,levels=em_levels,/overplot,c_colors=!red,$
           downhill=dh,c_thick=c_thick
   contour,reg3,l3,b3,levels=em_levels,/overplot,c_colors=!red,$
           downhill=dh,c_thick=c_thick
   contour,reg4,l4,b4,levels=em_levels,/overplot,c_colors=!red,$
           downhill=dh,c_thick=c_thick
   ;
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
        ytitle='',ythick=2.5,/ystyle
endif
;
if keyword_set(s16box) then begin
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
if ~keyword_set(noleg) then $
   al_legend,lower+unit+leq+upper+unit,$
             /left_legend,/bottom,background_color=!gray,charsize=1.5
;
;
;
;
;
;
;
if keyword_set(stars) then begin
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
   clr=!yellow
   syms,1,1,1
   oplot,glong,glat,color=clr,psym=8
   ; Plot stars from 2017 paper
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
;
if keyword_set(whii) then begin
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
endif
   ;
if keyword_set(box) then begin
   xmin=79.5000 & xmax=81.000 & ymin=0.000 & ymax=1.500
   plots,xmin,ymin & plots,xmin,ymax,/continue,thick=2.5
   plots,xmin,ymax & plots,xmax,ymax,/continue,thick=2.5
   plots,xmax,ymax & plots,xmax,ymin,/continue,thick=2.5
   plots,xmax,ymin & plots,xmin,ymin,/continue,thick=2.5
endif
;
;
;
if keyword_set(circle) then begin
   theta=cygsize
   case keyword_set(cavity) of
      1: begin
         if ~keyword_set(cavsize) then cavsize=12.
         if ~keyword_set(cavcenter) then cavcenter=[80.15,1.05]
         thetacav=atan(cavsize/dist)
         thetacav=thetacav*!radeg/2
         tvcircle,thetacav,cavcenter[0],cavcenter[1],!green,/data,thick=8
      end
      0: tvcircle,theta,cygcenter[0],cygcenter[1],!green,/data,thick=8
   endcase
endif
;
;
;
if keyword_set(clemens) then drawclemens
if keyword_set(clstars) then begin
   dist=1.37e+3
   cavsize=9
   cavcenter=[80.21,1.08]
   thetacav=atan(cavsize/dist)
   thetacav=thetacav*!radeg/2
   tvcircle,thetacav,cavcenter[0],cavcenter[1],!white,/data,thick=15
   ;
   cygcenter=[80.224456,0.78422334]
   reff=10.1/60. & cygsize=2*reff
   theta=cygsize   
;   tvcircle,theta,cygcenter[0],cygcenter[1],!white,/data,thick=15
   ;
   oclstars,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            headsize=150,clscale=5,/cav;,/features
endif
;
;
;
; Now make a scale bar for the intensities
if ~keyword_set(nobar) then begin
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
      ylab=textoidl('N(p) (cm^{-2})')
      if keyword_set(hi) then ylab=textoidl('N(HI) (cm^{-2})')
      if keyword_set(h2) then ylab=textoidl('N(H_{2}) (cm^{-2})')
      position=[.91,.15,.95,.80]
      if (xmax-xmin)-(ymax-ymin) lt 0.01 then position=[.71,.15,.75,.80]
;
; Plot the scale bar
;
      if ~keyword_set(h2) then begin 
         contour,scl,findgen(2),levels[1:lines-1],/noerase,$
                 title='',xtitle='',ytitle='',$
                 position=position,c_colors=colors,levels=levels,xticks=1,$
                 xtickname=replicate(' ',2),/ystyle,charsize=1.5,yticks=4,$
                 /fill,xminor=1,yminor=1
      endif else begin
         testnames=[]
         testnames=[testnames,textoidl('6.40\times10^{20}')]
         testnames=[testnames,textoidl('3.80\times10^{21}')]
         testnames=[testnames,textoidl('6.90\times10^{21}')]
         testnames=[testnames,textoidl('1.00\times10^{22}')]
         testnames=[testnames,textoidl('1.30\times10^{22}')]
         contour,scl,findgen(2),levels[1:lines-1],/noerase,$
        title='',xtitle='',ytitle='',$
                 position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),/ystyle,charsize=1.5,yticks=4,$
                 /fill,xminor=1,yminor=1,$
                 ytickv=[6.40e+20,3.80e+21,6.9e+21,1.00e+22,$
                                                 1.30e+22],$
                 ytickname=[testnames,testnames,testnames,testnames,testnames]
      endelse
;
; Write label for scale bar
;
      xyouts,position[0]+.055,position[1]+.325,ylab,$
             align=0.5,charsize=2.5,charthick=2,/normal,orientation=270

endif
;
;
;
;
;
;
;
;
; Now make a calculation of the density in the region immediately
;     surrounding Cyg OB2
if ~keyword_set(hi) then begin ; too complicated with HI, just use ebhiscob2
   nl=n_elements(plotgl)
   nb=n_elements(plotgb)
   nps=[]
   nhis=[]
   nh2s=[]
   for i=0,nl-1 do begin
      for j=0,nb-1 do begin
         d=sqrt((plotgl[i]-cygcenter[0])^2+(plotgb[j]-cygcenter[1])^2)
         if d le cygsize then nps= [nps,  Np[i,j]]
         if d le cygsize then nhis=[nhis,Nhi[i,j]]
         if d le cygsize then nh2s=[nh2s,Nh2[i,j]]
   endfor
   endfor
   ;print,n_elements(nps)
   avgNp =avg(nps)
   avgNhi=avg(nhis)
   avgNh2=avg(nh2s)
   mNp   =median(nps)
   mNhi  =median(nhis)
   mNh2  =median(nh2s)
   ;
   ;
   ;
   ;
   ;
   ; Print out the column densities in the region
   print,"Average NHI >0 :",avgNhi
   print,"Median  NHI >0 :",mNhi
   print,"Average NH2 >0 :",avgNh2       
   print,"Median  NH2 >0 :",mNh2
   print,"Average  Np >0 :",avgNp
   print,"Median   Np >0 :",mNp
   ;
   ;
   ;
   ;
   ;
   ; Now use the column density to calculate the mass
   ;
   ; Wright's method
   d=1.37e+03
   e_d=[0.05e+03,0.06e+03]
   u=2*1.008                    ; atomic mass of hydrogen
   mh=1.6727e-27                ; mass of hydrogen atom in kg
   pc2cm=3.085677e+18           ; convert pc to cm
   r=cygsize/!radeg*d*pc2cm     ; radius in cm of plotted region
   print,r
   rangle=cygsize
   aangle=!pi*rangle^2
   msun=2.00e30
   mw=u*mh*avgNp*!pi*r*r/msun
   ;
   ; Schneider's method
   ms=avgNh2*6.6e-24
   minidl = -1.250000E-01
   minidb = +1.250000E-01
   ms=ms*abs(minidl*minidb)*d^2*n_elements(nh2s)
   ms=total(ms)
   ;
   ;
   ;
   ;
   ; Print out the stats
   fmt0='(a15,1x,f6.2,1x,a22)'
   fmt1='(i6,1x,a5,1x,i5,a6,1x,i5,a28)'
   fmt2='(i6,1x,a5,1x,i5,a6,1x,i5,a25)'
   fmt3='(a33,1x,f6.3,1x,a5)'
   fmtr='(a38,1x,f5.2)'
   print,"The area of the plotted region is",aangle,"deg^2",format=fmt3
   print,"The mass of the",r/pc2cm,"pc plotted region is:",format=fmt0
   e_ms=ms*sqrt(4*(e_d/d)^2+2*(e_cygsize/cygsize)^2)
   e_mw=mw*sqrt(2*(e_d/d)^2+2*(e_cygsize/cygsize)^2)
   print,ms,"[Plus",e_ms[0],"/Minus",e_ms[1],"] using Schneider's method",$
         format=fmt1
   print,mw,"[Plus",e_mw[0],"/Minus",e_mw[1],"] using Wright's method",$
         format=fmt2
   print,"The ratio of the calculations (S:W) is",ms/mw,format=fmtr
   mstar=1.65e+4
   e_mstar=[0.38e+4,0.28e+4]
   mtotalw=mw+mstar
   e_mtotalw=sqrt(e_mstar^2+e_mw^2)
   mtotals=ms+mstar
   e_mtotals=sqrt(e_mstar^2+e_ms^2)
   print,"The total mass (stars + gas) of the association is:"
   print,mtotals,"[Plus",e_mtotals[0],"/Minus",e_mtotals[1],$
         "] using Schneider's method",format=fmt1
   print,mtotalw,"[Plus",e_mtotalw[0],"/Minus",e_mtotalw[1],$
         "] using Wright's method",format=fmt2
endif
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
