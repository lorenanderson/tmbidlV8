pro sne_multi,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
              showx=showx,four=four,stars=stars,hii=hii,$
              symsize=symsize,cygcenter=cygcenter,help=help,ps=ps
;+
; NAME: SNE_MULTI
;       
;        =============================================================
;        Syntax:sne_multi,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                         showx=showx,four=four,stars=stars,$
;                         hii=hii,symsize=symsize,cygcenter=cygcenter,$
;                         help=help,ps=ps
;        =============================================================
;
;   sne_multi  show effects of (probable) SNe at different wavelenghts
;   ---------     (default is 6 wavelengths, but keyword 'four' will
;                 plot an RGB image for the IR  
;
;
;   KEYWORDS:
;               xmin - minimum longitude
;               xmax - maximum longitude
;               ymin - minimum latitude
;               ymax - maximum latitude
;              showx - show the SNe candidates with an X
;               four - show four plots (RGB for Spitzer IR)
;              stars - show all of the OB stars
;                hii - show all of the HII regions from the WISE
;                      catalog
;            symsize - size of stars and HII regions if plotted
;          cygcenter - show the center of Cyg OB2
;               help - gives this help
;                 ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 10 May 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'sne_multi' & return & endif 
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
if ~keyword_set(symsize) then symsize=1.0
;
if ~keyword_set(xmin) then xmin = 78
if ~keyword_set(xmax) then xmax = 82
if ~keyword_set(ymin) then ymin = -1
if ~keyword_set(ymax) then ymax = 3
;
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;; SHOW THE X-RAY SNE SOURCE ;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

if keyword_set(showx) then begin
   xrayra  = [tenv(20,32,07)]
   xraydec = [tenv(41,30,30)]
   glactc,xrayra,xraydec,2000,xraygl1,xraygb1,1
   align=0.5


;   xrayra  = [tenv(20,20,50)]
;   xraydec = [tenv(40,26,0)]
;   glactc,xrayra,xraydec,2000,xraygl2,xraygb2,1
;   name = textoidl('\gamma Cygni SNR (DR4)')
;   align=0.5
endif


;
;
; Set up the system to show multiple plots
oldpmulti=!p.multi
oldpos=!p.position
olderase=!p.noerase
ptop1=[0.080,0.540,0.340,0.900]
ptop2=[0.385,0.540,0.645,0.900]
ptop3=[0.690,0.540,0.950,0.900]
pbot1=[0.080,0.100,0.340,0.460]
pbot2=[0.385,0.100,0.645,0.460]
pbot3=[0.690,0.100,0.950,0.460]
ppositions=[[ptop1],[ptop2],[ptop3],[pbot1],[pbot2],[pbot3]]
!p.multi=[0,3,2]
!p.noerase=1

if keyword_set(four) then begin
ptop1=[0.200,0.600,0.400,0.900]
ptop2=[0.600,0.600,0.900,0.900]
pbot1=[0.200,0.100,0.400,0.400]
pbot2=[0.600,0.100,0.900,0.400]
!p.multi=[0,2,2]
endif
;
;
;

x=findgen(1)
y=x*x


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;; SHOW THE ATOMIC HYDROGEN ;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

!p.position=ptop1
np,/hi,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
   /noleg,/nobar
if keyword_set(showx) then begin
   oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
          charsize=2.0,align=align,color=!white
;   oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;         symsize=3
;   xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;          charsize=2.0,align=align,color=!white
endif

if keyword_set(stars) then oplotstars,size=symsize
if keyword_set(hii)   then oplothii,size=symsize
if keyword_set(cygcenter) then begin
   xrayra  = [tenv(20,33,16)]
   xraydec = [tenv(41,18,45)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
         symsize=3
endif


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;; SHOW THE MOLECULAR HYDROGEN ;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

!p.position=ptop2
np,/h2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
   /noleg,/nobar
if keyword_set(showx) then begin
   oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
          charsize=2.0,align=align,color=!white
;   oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;         symsize=3
;   xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;          charsize=2.0,align=align,color=!white
endif

if keyword_set(stars) then oplotstars,size=symsize
if keyword_set(hii)   then oplothii,size=symsize
if keyword_set(cygcenter) then begin
   xrayra  = [tenv(20,33,16)]
   xraydec = [tenv(41,18,45)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
         symsize=3
endif

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;; SHOW THE CGPS CONTINUUM ;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

!p.position=ptop3
if keyword_set(four) then !p.position=pbot1
bighii,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
       title='1420 MHz Continuum'

if keyword_set(showx) then begin
   oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
         symsize=3
   xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
          charsize=2.0,align=align,color=!white
;   oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;         symsize=3
;   xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;          charsize=2.0,align=align,color=!white
endif

if keyword_set(stars) then oplotstars,size=symsize
if keyword_set(hii)   then oplothii,size=symsize
if keyword_set(cygcenter) then begin
   xrayra  = [tenv(20,33,16)]
   xraydec = [tenv(41,18,45)]
   glactc,xrayra,xraydec,2000,xraygl,xraygb,1
   oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
         symsize=3
endif


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;; SHOW THE SPITZER INFRARED ;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; If 'four' isn't passed, show 5.8um, 8um, and 24um separately
if ~keyword_set(four) then begin
   xtitle = 'Galactic Longitude'
   ytitle = 'Galactic Latitude'
   spitzerimagedirectory = '/home/danryb/Cygnus/images/Spitzer/'
   
   
   !p.position=pbot1
   plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],/nodata,/isotropic,$
        title=textoidl('5.8 \mu\m'),xtitle=xtitle,ytitle=ytitle,$
        charsize=2.5,charthick=2.5,/xstyle,/ystyle,xticks=3
   spitzer5_8    = spitzerimagedirectory + 'Spitzer_5_8micron_galactic.fits'
   spitzer5_8    = mrdfits(spitzer5_8,0,hdr,status=status,/silent)
   s5_8min       = 5;min(spitzer5_8[where(finite(spitzer5_8))])
   s5_8max       = 350;400
   oplotimage,spitzer5_8,range=[s5_8min,s5_8max],$
              imgxrange=[86.714,71.081388],imgyrange=[-2.3771,3.00513]
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   
   if keyword_set(showx) then begin
      oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
            symsize=3
      xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
             charsize=2.0,align=align,color=!white
;      oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;            symsize=3
;      xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;             charsize=2.0,align=align,color=!white
   endif

   if keyword_set(stars) then oplotstars,size=symsize
   if keyword_set(hii)   then oplothii,size=symsize
   if keyword_set(cygcenter) then begin
      xrayra  = [tenv(20,33,16)]
      xraydec = [tenv(41,18,45)]
      glactc,xrayra,xraydec,2000,xraygl,xraygb,1
      oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
            symsize=3
   endif
   

   !p.position=pbot2
   plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],/nodata,/isotropic,$
        title=textoidl('8 \mu m'),xtitle=xtitle,ytitle=ytitle,$
        charsize=2.5,charthick=2.5,/xstyle,/ystyle,xticks=3
   spitzer8  = spitzerimagedirectory+'Spitzer_8micron_galactic.fits'
   spitzer8  = mrdfits(spitzer8,0,hdr,status=status,/silent)
   s8min     = 5;min(spitzer8[where(finite(spitzer8))])
   s8max     = 350;400
   oplotimage,spitzer8,range=[s8min,s8max],$
              imgxrange=[86.805,71.137],imgyrange=[-2.39154,2.998]
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   
   if keyword_set(showx) then begin
      oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
            symsize=3
      xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
             charsize=2.0,align=align,color=!white
;   oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;         symsize=3
;   xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;          charsize=2.0,align=align,color=!white
   endif
   
   if keyword_set(stars) then oplotstars,size=symsize
   if keyword_set(hii)   then oplothii,size=symsize
   if keyword_set(cygcenter) then begin
      xrayra  = [tenv(20,33,16)]
      xraydec = [tenv(41,18,45)]
      glactc,xrayra,xraydec,2000,xraygl,xraygb,1
      oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
            symsize=3
   endif
   
   
   !p.position=pbot3
   plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],/nodata,/isotropic,$
        title=textoidl('24 \mu m'),xtitle=xtitle,ytitle=ytitle,$
        charsize=2.5,charthick=2.5,/xstyle,/ystyle,xticks=3
   spitzer24 = spitzerimagedirectory+'Spitzer_24micron_galactic.fits'
   spitzer24 = mrdfits(spitzer24,0,hdr,status=status,/silent)
   s24min    = 5;min(spitzer24[where(finite(spitzer24))])
   s24max    = 350;400
   oplotimage,spitzer24,range=[s24min,s24max],$
              imgxrange=[83,76.44344],imgyrange=[-2.4199,4.1439]
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 8),$
        xtitle='',xthick=2.5,/xstyle
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 8),$
        ytitle='',ythick=2.5,/ystyle
   
   if keyword_set(showx) then begin
      oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
            symsize=3
      xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
             charsize=2.0,align=align,color=!white
;   oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;         symsize=3
;   xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;          charsize=2.0,align=align,color=!white
   endif

   if keyword_set(stars) then oplotstars,size=symsize
   if keyword_set(hii)   then oplothii,size=symsize
   if keyword_set(cygcenter) then begin
      xrayra  = [tenv(20,33,16)]
      xraydec = [tenv(41,18,45)]
      glactc,xrayra,xraydec,2000,xraygl,xraygb,1
      oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
            symsize=3
   endif
   
endif else begin
   !p.position=pbot2
   fig1dan,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
           title='Infrared',xticks=3
   if keyword_set(showx) then begin
      oplot,[xraygl1],[xraygb1],psym=7,color=!white,thick=5,$
            symsize=3
      xyouts,[xraygl1],[xraygb1]+(ymax-ymin)*.1,'J2031+4130',charthick=3.0,$
             charsize=2.0,align=align,color=!white
;      oplot,[xraygl2],[xraygb2],psym=7,color=!white,thick=5,$
;            symsize=3
;      xyouts,[xraygl2],[xraygb2]+(ymax-ymin)*.1,name,charthick=3.0,$
;             charsize=2.0,align=align,color=!white
   endif
   if keyword_set(stars) then oplotstars,size=symsize
   if keyword_set(hii)   then oplothii,size=symsize
   if keyword_set(cygcenter) then begin
      xrayra  = [tenv(20,33,16)]
      xraydec = [tenv(41,18,45)]
      glactc,xrayra,xraydec,2000,xraygl,xraygb,1
      oplot,[xraygl],[xraygb],psym=7,color=!red,thick=5,$
            symsize=3
   endif

endelse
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
;
!plthdr=oldplthdr
;
!p.multi=0
!p.position=oldpos
!p.noerase=olderase
;
;
return
end
