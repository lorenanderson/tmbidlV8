pro hicavity,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,$
             vmin=vmin,vmax=vmax,circle=circle,vel=vel,$
             stars=stars,hii=hii,novel=novel,help=help,ps=ps
;+
; NAME:
;      HICAVITY
;
;   hicavity   plot 3x2 display of HI emission at different velocities
;   --------   
;
;
;
;     ============================================================================
;     Syntax: hicavity,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,vmin=vmin,vmax=vmax
;                       vel=vel,novel=novel,help=help,ps=ps
;     ============================================================================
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
;                     greater than -112 km/s
;              vmax - maximum desired velocity in km/s; must be less
;                     than 52.89 km/s
;              box  - draw a box around the Cygnus OB2 region
;              vel  - only plot WISE HII regions with known velocities
;              novel- plot OB stars without known VLSR
;              help - gives this help
;              ps   - creates .ps file 
;
;-
; V8.0 29 June 2016  drr
;      06 July 2016  drr added keyword vel 
;                    
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'hicavity' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
vmins=[-15,-5,0,5,10,15]
vmaxs=vmins+10
positions=[.1,.15,.35,.5,$
           .1,.45,.35,.9,$
           .4,.15,.65,.5,$
           .4,.45,.65,.9,$
           .7,.15,.95,.5,$
           .7,.45,.95,.9]
positions=positions*1000

for nthplot=0,5 do begin
   fname='/data/hi/lab/lab.fit'
   lab=mrdfits(fname,0,hdr,status=status,/silent)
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
   vmin=vmins[nthplot]
   vmax=vmaxs[nthplot]
   vimin=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
   vimax=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
   ;
   ; Take care of scaling for each pixel (bzero and bscale given in
   ; header)
   b0=7.000e1 & bscale=2.500e-3
   ;
   for i=0,xrange-1 do begin    ; longitude loop
      for j=0,yrange-1 do begin ; latitude loop
         spect=lab[xmn+i,ymn+j,*]
         idx=where(spect eq -32768, count)
         spect=spect*bscale+b0
         if count ne 0 then spect[idx]=0 ; don't plot blanks
         spect=spect[vimin:vimax]
         whi=total(spect)*d_vlsr
         arr[i,j]=whi
      endfor ; end latitude loop
   endfor  ; end longitude loop      
   ;
   ;print,total(arr)
   ;print,avg(arr)
   ; Format lines and spacing for contour
   ;
   mn=min(arr) & mx=max(arr)    ; gradient color based only on velocities on plot
   lines=100. & spacing=(mx-mn)/(lines-3.)
   levels=(mn-spacing)+findgen(lines)*spacing -3
   colors=findgen(lines)*2.45 
   ;
   xlab='Galactic Longitude [deg]' & ylab='Galactic Latitude [deg]'
   title=''
   ;
   ; Make black and white gradient 
   contour,arr,gl,gb,levels=levels,/xstyle,/ystyle,xrange=[xmax,xmin], $
           yrange=[ymin,ymax],xtitle=xlab,ytitle=ylab,title=title,$
           xthick=2.5,ythick=2.5,/fill,/isotropic,c_colors=colors,$
           position=[positions[4*nthplot],positions[4*nthplot+1],$
                     positions[4*nthplot+2],positions[4*nthplot+3]],/device,/noerase
   ;
   if ~keyword_set(vmin) then begin & vmin=-113 & endif
   if ~keyword_set(vmax) then begin & vmax= 53  & endif
   lower=strtrim(string(round(vmin)),1) & upper=strtrim(string(round(vmax)),1)
   unit=textoidl('kms^{-1}')
   leq=textoidl(' \leq V_{LSR} \leq  ')
   color=!black
   if keyword_set(ps) then color=!gray
   ;al_legend,lower+unit+leq+upper+unit+'   ',$
   ;          /left_legend,/bottom,background_color=color,charsize=1.5
   ;
   syms,1,.05,1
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
   ;al_legend,names,colors=clrs,psym=psyms,$
   ;          /right_legend,/bottom,background_color=color,charsize=1.5
   ;
   ; Table of velocities for stars in Kiminki paper, with positions 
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
   if keyword_set(stars) then oplot,glong,glat,psym=8,color=!yellow
   ;  
   if keyword_set(novel) then begin
   ; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
      fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
      read_table, fname, data=data, /silent
      mt91w=data.mt91
      nw=n_elements(mt91w)
      rah = data.rah & ram = data.ram & ras = data.ras
      decd = data.decd & decm = data.decm & decs = data.decs
      sptype = data.sptype
      ;
      overlap=fltarr(nw)        ; An array that will indicate stars are in both data sets
      for i=0,nw-1 do begin     ; Kiminki data
         num=mt91w[i]
         for j=0,n-1 do begin   ; Wright data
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
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
   if keyword_set(vel) then begin
      vel=where(vlsr ge vmin and vlsr le vmax)
      glong=glong[vel] & glat=glat[vel] & vlsr=vlsr[vel] 
   endif
   ;
   syms,1,1,1
   if keyword_set(hii) then oplot, glong, glat, psym=8, color=!blue
   ;
   if keyword_set(box) then begin
      xmin=79.5000 & xmax=81.000 & ymin=0.000 & ymax=1.500
      plots,xmin,ymin & plots,xmin,ymax,/continue,thick=2.5
      plots,xmin,ymax & plots,xmax,ymax,/continue,thick=2.5
      plots,xmax,ymax & plots,xmax,ymin,/continue,thick=2.5
      plots,xmax,ymin & plots,xmin,ymin,/continue,thick=2.5
   endif
   ;
   if keyword_set(circle) then begin 
      radius=12
      ;dist=1.33e+03 & theta=atan(radius/dist) & theta=theta*!radeg
      dist=1.37e+03 & theta=atan(radius/dist) & theta=theta*!radeg      
      tvcircle,theta/2.0,80.15,1.05,!green,/data,thick=1
   endif 
   ;
endfor
;
;
;
if Keyword_Set(ps) then printoff
;
!x.crange=oldxcrange
;
return
end
