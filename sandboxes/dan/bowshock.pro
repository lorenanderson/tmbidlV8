pro bowshock,hii=hii,stars=stars,near=near,one=one,id=id,$
             xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
             try=try,allpm=allpm,linear=linear,$
             reg1=reg1,reg2=reg2,runaway=runaway,vec=vec,$
             big=big,headsize=headsize,six=six,eight=eight,$
             fig1=fig1,bar=bar,skew=skew,new=new,cp=cp,help=help,ps=ps
;+
; NAME: BOWSHOCK
;       
;        ================================================================
;        Syntax:bowshock,hii=hii,stars=stars,near=near,one=one,id=id,$
;                        xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                        try=try,allpm=allpm,linear=linear,$
;                        reg1=reg1,reg2=reg2,runaway=runaway,vec=vec,$
;                        big=big,headsize=headsize,six=six,eight=eight,$
;                        fig1=fig1,bar=bar,help=help,ps=ps
;         ================================================================
;
;   bowshock    Make a pretty map of Cyg OB2/CygX
;   -------
;
;   KEYWORDS:   hii - plot WISE HII regions
;             stars - plot stars from Wright et al. (2015)
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              near - only plot the stars near the bowshock
;              reg1 - focus on 1st bowshock
;              reg2 - focus on 2nd bowshock
;               big - show large cloud in IR
;               vec - scale of velocity vectors; default is 0.005
;          headsize - size of arrowhead
;              fig1 - use the 3-color image (same as Figure 1)
;               bar - draw a scale bar   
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
if Keyword_Set(help) then begin & get_help,'bowshock' & return & endif 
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
; Set x and y ranges
if ~keyword_set(xmin) then begin & xmin=79.5 & endif
if ~keyword_set(xmax) then begin & xmax=80.5 & endif
if ~keyword_set(ymin) then begin & ymin=0.5 & endif
if ~keyword_set(ymax) then begin & ymax=1.5 & endif
;
if keyword_set(reg1) then begin
   xmin=80.19 & xmax=80.26 & ymin=0.77 & ymax=0.84
endif
if keyword_set(reg2) then begin
   xmin=80.18 & xmax=80.32 & ymin=0.65 & ymax=0.8
endif
if keyword_set(big) then begin
   xmin=80.2 & xmax=80.3 & ymin=0.66 & ymax=0.8
endif
if keyword_set(new) then begin
;   xmin=78.375 & xmax=78.475 & ymin=1.025 & ymax=1.125
   xmin=78.39 & xmax=78.45 & ymin=1.05 & ymax=1.10
endif
;
;
;
imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/ds9.tiff'
if keyword_set(linear) then $
   imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/ds9linear.tiff'
if keyword_set(reg2) or keyword_set(reg1) then $
   imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/reg2.tiff'
if keyword_set(six) then $
   imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/news/sixum.tiff' 
if keyword_set(eight) then $
   imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/news/eightum.tiff' 
if keyword_set(fig1) then $
   imgname='/home/danryb/Cygnus/images/Spitzer/ds9.tif'
if keyword_set(new) then $
   ;imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/G78421510808.tiff'
   imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/G78421510808_up.tiff'
img=read_tiff(imgname,orientation=a)
img=img[0:2,*,*]
imgxmin=79.2 & imgxmax=81.4 & imgymin=1.4 & imgymax=0.00
if keyword_set(reg2) or keyword_set(reg1) then begin
   imgxmin=80.1 & imgxmax=80.4 & imgymin=0.9 & imgymax=0.6
endif
if keyword_set(six) then begin
   imgxmin=79 & imgxmax=82 & imgymin=1.5744 & imgymax=0
endif
if keyword_set(eight) then begin
   imgxmin=79 & imgxmax=82 & imgymin=1.57238 & imgymax=0
endif
if keyword_set(fig1) then begin
   imgxmin=75.46 & imgxmax=83.3 & imgymin=4.11 & imgymax=-2.718
endif
if keyword_set(new) then begin
;   imgxmin=78.2 & imgxmax=78.625 & imgymin=1.2 & imgymax=0.9
   imgxmin=78.375 & imgxmax=78.5 & imgymin=1.125 & imgymax=1.00
endif
;
xlab='Galactic Longitude'
ylab='Galactic Latitude'
size=2.5 & thick=2.5
x=findgen(10) & y=x*x
x=findgen(1) & y=findgen(1)
syms,1,0,0
xtickinterval=0.1
ytickinterval=0.2
if keyword_set(reg1) then begin
   xtickinterval=0.025
   ytickinterval=0.025
endif
if keyword_set(reg2) then begin
   xtickinterval=0.05
   ytickinterval=0.05
endif
if keyword_set(new) then begin
   xtickinterval=0.02
   ytickinterval=0.01
endif
plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],$
     /isotropic,/xstyle,/ystyle,$
     xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick,$
     xtickinterval=xtickinterval,ytickinterval=ytickinterval
;
oplotimage,img,imgxrange=[imgxmax,imgxmin],imgyrange=[imgymin,imgymax]
axis,xaxis=0,xrange=[xmax,xmin],$
     xtitle='',/xstyle,color=!white,$
     xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 10)
axis,xaxis=1,xrange=[xmax,xmin],$
     xtitle='',/xstyle,color=!white,$
     xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 10)
axis,yaxis=0,yrange=[ymin,ymax],$
     ytitle='',/xstyle,color=!white,$
     yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 10)
axis,yaxis=1,yrange=[ymin,ymax],$
     ytitle='',/xstyle,color=!white,$
     yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 10)
;   
;
if keyword_set(stars) and ~keyword_set(new) then begin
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
   if keyword_set(near) then begin
      nearby=where(glongw gt 80.215 and glongw lt 80.24 and $
                   glatw lt 0.825 and glatw gt 0.77)
      glongw=glongw[nearby]
      glatw=glatw[nearby]
      mt91w=mt91w[nearby]
      print,mt91w
   endif
   if keyword_set(one) then begin
      if ~keyword_set(id) then id=473
      one=where(mt91w eq id)
      glongw=glongw[one]
      glatw=glatw[one]
      mt91w=mt91w[one]
      print,mt91w
   endif
   syms,1,1.5,1
   if keyword_set(reg2) then syms,1,1.75,1
   oplot,glongw,glatw,psym=8,color=!black;!white
   ;syms,1,1,1
   ;oplot,glongw,glatw,psym=8,color=!black
   if keyword_set(id) then begin
      onplot=where(glongw gt xmin and glongw lt xmax and $
                   glatw gt ymin and glatw lt ymax)
      print,mt91w[onplot]
   endif
   for i=0,n_elements(glongw)-1 do begin
      if mt91w[i] gt 0 and ~keyword_set(reg2) then begin
         numstr=string(mt91w[i],format='(i3)')
         if glongw[i] gt xmin and glongw[i] lt xmax and $
            glatw[i] gt ymin and glatw[i] lt ymax then begin
            if mt91w[i] ne 465 and mt91w[i] ne 462 and $
               mt91w[i] ne 517 then $
            xyouts,glongw[i],glatw[i]-(ymax-ymin)*0.04,numstr,$
                   color=!black,align=0.5,charsize=1.5,charthick=2.0
         endif
         if mt91w[i] eq 465 then $
            xyouts,glongw[i]+.001,glatw[i]-(ymax-ymin)*0.04,numstr,$
                   color=!black,align=0.5,charsize=1.5,charthick=2.0
         if mt91w[i] eq 462 then $
            xyouts,glongw[i]-.001,glatw[i]-(ymax-ymin)*0.04,numstr,$
                   color=!black,align=0.5,charsize=1.5,charthick=2.0
         if mt91w[i] eq 517 then $
            xyouts,glongw[i]-.001,glatw[i]-(ymax-ymin)*0.04,numstr,$
                   color=!black,align=0.5,charsize=1.5,charthick=2.0
      endif
   endfor
   ;
   ; Plot masses from 2017 paper
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   newid=data.object
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glongnew, glatnew, 1
   syms,1,1.5,1
   oplot,glongnew,glatnew,psym=8,color=!white
   syms,1,1,1
   oplot,glongnew,glatnew,psym=8,color=!black
   if keyword_set(id) then begin
      onplot=where(glongnew gt xmin and glongnew lt xmax and $
                   glatnew gt ymin and glatnew lt ymax)
      print,newid[onplot]
   endif
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat'
   data=' '
   read_table,fname,data=data, /silent
   mt91pm=data.idmt91
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   pmra=data.pmra
   pmdec=data.pmdec
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   gls=[]
   gbs=[]
   pmgls=[]
   pmgbs=[]
   for i=0,num-1 do begin
      glactc_pm,ra[i],dec[i],pmra[i],pmdec[i],2000,$
                gl,gb,pmgl,pmgb,1,/mustar
      gls=[gls,gl]
      gbs=[gbs,gb]
      pmgls=[pmgls,pmgl]
      pmgbs=[pmgbs,pmgb]
   endfor
   if ~keyword_set(vec) then vec=0.005
   newgls=gls+pmgls*vec
   newgbs=gbs+pmgbs*vec
   onplot=where(gls ge xmin and gls le xmax and $
                gbs ge ymin and gbs le ymax)
   gls=gls[onplot]
   gbs=gbs[onplot]
   newgls=newgls[onplot]
   newgbs=newgbs[onplot]
   onplot=where(newgls ge xmin and newgls le xmax and $
                newgbs ge ymin and newgbs le ymax)
   gls=gls[onplot]
   gbs=gbs[onplot]
   newgls=newgls[onplot]
   newgbs=newgbs[onplot]
   syms,1,1.5,1
   oplot,glong,glat,psym=8,color=!white
   syms,1,1,1
   oplot,glong,glat,psym=8,color=!black
   thick=0.01
   if keyword_set(reg1) then thick=2.0
   if ~keyword_set(headsize) and ~keyword_set(reg2) then $
      arrow,gls,gbs,newgls,newgbs,/data,color=!black,thick=thick
   if keyword_set(headsize) and ~keyword_set(reg2) then $
      arrow,gls,gbs,newgls,newgbs,hsize=headsize,/data,color=!black,thick=thick
   if keyword_set(reg2) then $
      arrow,gls,gbs,newgls,newgbs,hsize=250,/data,color=!black
;
   xleft=xmax-(xmax-xmin)*0.1
   kmsbar=(20./6.49445)
   xright=xleft-vec*kmsbar
   height=ymin+(ymax-ymin)*0.05
   if ~keyword_set(reg2) then begin
      plots,xleft,height
      plots,xright,height,/continue,color=!black,thick=4
   endif else begin
      plots,xleft+.011,height
      plots,xright+.011,height,/continue,color=!black,thick=4
   endelse
   kmslab=textoidl('20 kms^{-1}')
   if keyword_set(reg2) then xright=xright+.02
   xyouts,(xright+xleft)/2,height+(ymax-ymin)*.01,kmslab,$
          color=!black,align=0.5,charthick=1.5,charsize=1.5
endif
;
;
;
if keyword_set(new) then begin
; Plot masses from 2017 paper
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   newid=data.object
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glongnew, glatnew, 1
   syms,1,5,1
 ;  oplot,glongnew,glatnew,psym=8,color=!white
   syms,1,4,1
   oplot,glongnew,glatnew,psym=8,color=!black
;
   xyouts,78.42,1.084,'J20262484+4001413',$
          color=!black,align=0.7,charthick=2,charsize=1.5
endif
;
;
;
if keyword_set(allpm) then begin
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsAll.dat'
   data=' '
   read_table,fname,data=data,/silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   pmra=data.pmra
   pmdec=data.pmdec
   idx=data.idx
   num = n_elements(idx)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   allgls=[]
   allgbs=[]
   allpmgls=[]
   allpmgbs=[]
   for i=0,num-1 do begin
      pm2v=6.49445
      glactc_pm,ra[i],dec[i],pmra[i],pmdec[i],2000,$
                allgl,allgb,allpmgl,allpmgb,1,/mustar
      if ~keyword_set(runaway) or $
            sqrt(allpmgl^2+allpmgb^2)*pm2v ge 30 then begin
         allgls=[allgls,allgl]
         allgbs=[allgbs,allgb]
         allpmgls=[allpmgls,allpmgl]
         allpmgbs=[allpmgbs,allpmgb]
      endif
   endfor
   if keyword_set(reg1) then begin
      reg1idx=where(allgls ge 80.79 and allgls le 80.28 and $
                    allgbs ge 0.77 and allgbs le 0.84)
      allgls=allgls[reg1idx]
      allgbs=allgbs[reg1idx]
      allpmgls=allpmgls[reg1idx]
      allpmgbs=allpmgbs[reg1idx]
   endif
   if keyword_set(reg2) then begin
      topslope=(0.78-0.725)/(80.26-80.2)
      bottomslope=(0.725-0.675)/(80.29-80.245)
      topintercept=0.725-(topslope)*80.2
      bottomintercept=0.725-(bottomslope)*80.29
      ;oplot,findgen(100)*topslope + topintercept
      ;oplot,findgen(100)*bottomslope + bottomintercept
      reg2idx=where(allgbs le topslope*allgls+topintercept and $
                    allgbs ge bottomslope*allgls+bottomintercept)
      allgls=allgls[reg2idx]
      allgbs=allgbs[reg2idx]
      allpmgls=allpmgls[reg2idx]
      allpmgbs=allpmgbs[reg2idx]
   endif
      if keyword_set(big) then begin
      topslope=(0.78-0.725)/(80.26-80.2)
      bottomslope=(0.725-0.675)/(80.29-80.245)
      topintercept=0.725-(topslope)*80.2
      bottomintercept=0.725-(bottomslope)*80.29
      ;oplot,findgen(100)*topslope + topintercept
      ;oplot,findgen(100)*bottomslope + bottomintercept
      bigidx=where(allgbs le topslope*allgls+topintercept and $
                    allgbs ge bottomslope*allgls+bottomintercept)
      allgls=allgls[bigidx]
      allgbs=allgbs[bigidx]
      allpmgls=allpmgls[bigidx]
      allpmgbs=allpmgbs[bigidx]
   endif
   if ~keyword_set(vec) then vec=0.005
   allnewgls=allgls+allpmgls*vec
   allnewgbs=allgbs+allpmgbs*vec
   syms,1,1,1
   if n_elements(allgls) eq 1 then begin
      arrow,[allgls],[allgbs],[allnewgls],[allnewgbs],/data,color=!black
      oplot,[allgls],[allgbs],psym=8,color=!black
   endif
   if n_elements(allgls) gt 1 then begin
      onplot=where(allgls ge xmin and allgls le xmax and $
                   allgbs ge ymin and allgbs le ymax)
      allgls=allgls[onplot]
      allgbs=allgbs[onplot]
      allnewgls=allnewgls[onplot]
      allnewgbs=allnewgbs[onplot]
      onplot=where(allnewgls ge xmin and allnewgls le xmax and $
                   allnewgbs ge ymin and allnewgbs le ymax)
      allgls=allgls[onplot]
      allgbs=allgbs[onplot]
      allnewgls=allnewgls[onplot]
      allnewgbs=allnewgbs[onplot]
      if ~keyword_set(headsize) then begin
         arrow,allgls,allgbs,allnewgls,allnewgbs,$
               /data,color=!black
      endif else begin
         arrow,allgls,allgbs,allnewgls,allnewgbs,$
               /data,color=!black,hsize=headsize
      endelse
      oplot,allgls,allgbs,psym=8,color=!black
   endif
endif
;
;
;
;
;
if keyword_set(cp) then begin

   fname='/home/danryb/Cygnus/data/ProperMotions/allpm.dat'
   data=' '
   read_table,fname,data=data,/silent
;
   dance_id  = data.dance
   dance_idx = data.idx
   mt91      = data.idmt91
   rah       = data.rah
   ram       = data.ram
   ras       = data.ras
   decd      = data.decd
   decm      = data.decm
   decs      = data.decs
   pmra      = data.pmra
   e_pmra    = data.e_pmra
   pmdec     = data.pmdec
   e_pmdec   = data.e_pmdec
   obage     = data.age
   mass      = data.mass
   nstars    = n_elements(dance_id)
;
   ra=tenv(rah,ram,ras)
   dec=tenv(decd,decm,decs)
;
; Set up arrays to store gl,gb,pmgl,pmgb
   gl=fltarr(nstars)
   gb=fltarr(nstars)
   pmgl=fltarr(nstars)
   pmgb=fltarr(nstars)
;
;
; Calculate all values for gl,gb,pmgl,pmgb and store in abovementioned arrays
   for i=0,nstars-1 do begin
      glactc_pm,ra[i],dec[i],pmra[i],pmdec[i],2000,$
                gl_i,gb_i,pmgl_i,pmgb_i,1,/mustar
      gl[i]   = gl_i
      gb[i]   = gb_i
      pmgl[i] = pmgl_i
      pmgb[i] = pmgb_i
   endfor
   
   U = 7                        ; km/s
   V = 14                       ; km/s
   W = 7                        ; km/s
   A = 12.5                     ; km/s/kpc
   B = -12.5                    ; km/s/kpc
   D = 1.37                     ; kpc
;
   gl = gl/!radeg
   gb = gb/!radeg
;
   mu_l_cosb0 = 0.211 * (A * cos(2 * gl) * cos(gb) $
                         + B * cos(gb) + $
                         (U/D) * sin(gl) - $
                         (V/D) * cos(gl))
   mu_b0      = 0.211 * (-1. * A * sin(2 * gl) * sin(gb) * cos(gb) + $
                         (U/D) * cos(gl) * sin(gb) + $
                         (V/D) * sin(gl) * sin(gb) - $
                         (W/D) * cos(gb))
;
   delta_mu_l_cosb = pmgl * cos(gb) -  mu_l_cosb0
   delta_mu_b      = pmgb - mu_b0
;
;
   gl=gl*!radeg
   gb=gb*!radeg

   gl=gl[where(mt91 gt 0)]
   gb=gb[where(mt91 gt 0)]
   pmgl=pmgl[where(mt91 gt 0)]
   pmgb=pmgb[where(mt91 gt 0)]

   syms,1,2,1
   oplot,[gl],[gb],color=!black,psym=8
   
   arrowglcp=gl+delta_mu_l_cosb*.06
   arrowgbcp=gb+delta_mu_b*.06
   arrow,gl,gb,arrowglcp,arrowgbcp,/data,color=!black
  
endif
;   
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
   cyg=where(glong gt xmin and glong lt xmax and $
             glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg]
   if n_elements(cyg) gt 0 then begin 
      syms, 1, 1.5, 1
      oplot, glong, glat, psym=8, color=!white
      syms, 1, 1, 1
      oplot, glong, glat, psym=8, color=!blue
   endif
endif
;
;
;
if keyword_set(bar) then begin
   distance=1.37e+3 ; kpc
   if keyword_set(reg1) then begin
      size=0.5;pc
      sizelab='0.5 pc'
      bargl=80.245
      bargb=0.775
   endif
   if keyword_set(reg2) then begin
      size=0.5;pc
      sizelab='0.5 pc'
      bargl=80.242
      bargb=0.68      
   endif
   if keyword_set(big)  then begin
      size=1;pc
      sizelab='1 pc'
      bargl=80.275
      bargb=0.7885      
   endif
   theta=atan(size/distance)
   theta=theta*!radeg
   if ~keyword_set(skew) then begin
      oplotscale,bargl,bargb,theta,sizelab,$
                 charsize=1.5,charthick=3,thick=3,color=!black
   endif else begin
      gls=[80.295,80.201]
      gbs=[0.79,0.6735]
      plots,gls[0],gbs[0]
      plots,gls[1],gbs[1],/continue,color=!black,thick=6
      ; ~3.6pc in lenght
      gls=[80.275,80.2325]
      gbs=[0.71,0.7525]
      plots,gls[0],gbs[0]
      plots,gls[1],gbs[1],/continue,color=!black,thick=6
      dist=sqrt((gls[1]-gls[0])^2+(gbs[1]-gbs[0])^2)
      print,dist/!radeg*1.37e+3
   endelse
endif
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
