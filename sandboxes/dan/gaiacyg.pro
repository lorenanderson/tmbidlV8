pro gaiacyg,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
            inob2=inob2,stars=stars,hist=hist,stats=stats,$
            remove=remove,help=help,ps=ps
;+
; NAME: GAIACYG             
;       
;        ============================================================
;        Syntax:gaiacyg,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
;                       inob2=inob2,hist=hist,help=help,ps=ps
;        ============================================================
;
;   gaiacyg  - Read in and analyze GAIA data for Cyg X
;   -------
;
;
;   KEYWORDS:  xmin - minimum longitude
;              xmax - maximum longitude
;              ymin - maximum latitude
;              ymax - maximum latitude
;             stars - plot the OB stars in and around Cyg OB2
;                       (Wright et al. 2015, Berlanas et al. 2017)  
;              hist - draw a histogram of the parallaxes (binsize = 0.05)  
;             inob2 - only consider points in Cyg OB2
;             stats - print out data
;            remove - remove stars without data
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 30 April 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'gaiacyg' & return & endif 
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
if ~keyword_set(xmax) then xmax = 82
if ~keyword_set(xmin) then xmin = 78
if ~keyword_set(ymax) then ymax = 3
if ~keyword_set(ymin) then ymin = -1
;
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;; READ IN ALL OF THE GAIA DATA FOR CYG OB2 ;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

datadir='/home/danryb/Cygnus/data/GAIA/'
files = file_search('/home/danryb/Cygnus/data/GAIA/GaiaSource*')

;
id                    = []
ra                    = []
ra_error              = []
dec                   = []
dec_error             = []
parallax              = []
parallax_error        = []
parallax_over_error   = []
pmra                  = []
pmra_error            = []
pmdec                 = []
pmdec_error           = []
radial_velocity       = []
radial_velocity_error = []
;
for i=0,n_elements(files)-1 do begin
   file     = files[i]
   data     = read_csv(file,header=gaiaheader,table_header=gaiatableheader)

   id                    = [id,data.field03]
   ra                    = [ra,data.field06]
   ra_error              = [ra_error,data.field07]
   dec                   = [dec,data.field08]
   dec_error             = [dec_error,data.field09]
   parallax              = [parallax,data.field10]
   parallax_error        = [parallax_error,data.field11]
   parallax_over_error   = [parallax_over_error,data.field12]
   pmra                  = [pmra,data.field13]
   pmra_error            = [pmra_error,data.field14]
   pmdec                 = [pmdec,data.field15]
   pmdec_error           = [pmdec_error,data.field16]
   radial_velocity       = [radial_velocity,data.field67]
   radial_velocity_error = [radial_velocity_error,data.field68]
endfor
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; PLOT ALL OF THE STARS IN THE GAIA COVERAGE ;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Go from degrees to hrs
ra_hrs = ra /15
;
glactc,ra_hrs,dec,2000,gl,gb,1
syms,1,1,1



in_window_index = where(gl gt xmin and gl lt xmax and $
                        gb gt ymin and gb lt ymax)

id                    = id[in_window_index]
ra                    = ra[in_window_index]
ra_error              = ra_error[in_window_index]
dec                   = dec[in_window_index]
dec_error             = dec_error[in_window_index]
parallax              = parallax[in_window_index]
parallax_error        = parallax_error[in_window_index]
parallax_over_error   = parallax_over_error[in_window_index]
pmra                  = pmra[in_window_index]
pmra_error            = pmra_error[in_window_index]
pmdec                 = pmdec[in_window_index]
pmdec_error           = pmdec_error[in_window_index]
radial_velocity       = radial_velocity[in_window_index]
radial_velocity_error = radial_velocity_error[in_window_index]
gl                    = gl[in_window_index]
gb                    = gb[in_window_index]


if keyword_set(inob2) or keyword_set(stats) then begin
   cygcenter = [80.224456,0.78422335]
   cygradius = 2.*(10.1/60.)
   in_CygOB2 = where((gl - cygcenter[0])^2 + (gb-cygcenter[1])^2 $
                     lt cygradius^2)
   id                    = id[in_CygOB2]
   ra                    = ra[in_CygOB2]
   ra_error              = ra_error[in_CygOB2]
   dec                   = dec[in_CygOB2]
   dec_error             = dec_error[in_CygOB2]
   parallax              = parallax[in_CygOB2]
   parallax_error        = parallax_error[in_CygOB2]
   parallax_over_error   = parallax_over_error[in_CygOB2]
   pmra                  = pmra[in_CygOB2]
   pmra_error            = pmra_error[in_CygOB2]
   pmdec                 = pmdec[in_CygOB2]
   pmdec_error           = pmdec_error[in_CygOB2]
   radial_velocity       = radial_velocity[in_CygOB2]
   radial_velocity_error = radial_velocity_error[in_CygOB2]
   gl                    = gl[in_CygOB2]
   gb                    = gb[in_CygOB2]
   nob2                  = n_elements(in_CygOB2)
   
   fmt = '(a9,1x,i5,1x,a35)'
   print,'There are',nob2,'stars in Cyg OB2 in the GAIA survey',$
         format=fmt

   n_rv = n_elements(where(radial_velocity ne 0))
   fmt = '(a9,1x,i5,1x,a28)'
   print,'There are',n_rv,'stars with radial velocities',$
         format=fmt

   av_pmra=avg(abs(pmra[where(pmra ne 0)]))
   av_pmdec=avg(abs(pmdec[where(pmdec ne 0)]))
   av_pm=sqrt(av_pmra^2+av_pmdec^2)

   fmt='(a31,1x,f10.5,a16)'
   print,'The average RA proper motion is',av_pmra,'mas/yr (abs val)',$
         format=fmt
   fmt='(a32,1x,f10.5,a16)'
   print,'The average DEC proper motion is',av_pmdec,'mas/yr (abs val)',$
         format=fmt
      fmt='(a34,1x,f10.5,a6)'
   print,'The average total proper motion is',av_pm,'mas/yr',$
         format=fmt

   par  = avg(abs(parallax[where(parallax ne 0)]))
   dist = avg(abs(1/parallax[where(parallax ne 0)]))*1e+3
   
   format='(a24,1x,f10.5,a3)'
   print,'The average parallax is',par,'mas',format=fmt
   print,'The average distance is',dist,'pc',format=fmt

endif

plot,gl,gb,/isotropic,psym=8,$
     xtitle='Galactic Longitude',ytitle='Galactic Latitude',$
     charsize=2.5,charthick=2.0,$
     xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle

if keyword_set(inob2) then $
   xyouts,79.5,1.5,'16546 Sources',charsize=2.5,charthick=2.5,/data

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; PLOT THE OB STARS IN CYG OB2 IF KEYWORD IS PASSED ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

if keyword_set(stars) then begin
   fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   nw = n_elements(ra)
   glactc, ra, dec, 2000., glw, gbw, 1
   clr=!yellow
   syms,1,1,1
   oplot,glw,gbw,color=clr,psym=8

; Plot stars from 2017 paper
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   num = n_elements(rah)
   glactc, ra, dec, 2000., glb, gbb, 1
   clr=!yellow
   syms,1,1,1
   oplot,glb,gbb,color=clr,psym=8
endif
     

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; PLOT HISTOGRAM OF PARALLAXES IF KEYWORD IS PASSED ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;
if keyword_set(hist) then begin

   if keyword_set(remove) then begin
      parallax              = parallax[where(parallax ne 0)]
      parallax_error        = parallax_error[where(parallax ne 0)]
      parallax_over_error   = parallax_over_error[where(parallax ne 0)]
      pmra                  = pmra[where(pmra ne 0)]
      pmra_error            = pmra_error[where(pmra ne 0)]
      pmdec                 = pmdec[where(pmdec ne 0)]
      pmdec_error           = pmdec_error[where(pmdec ne 0)]
      radial_velocity       = radial_velocity[where(radial_velocity ne 0)]
      radial_velocity_error = radial_velocity_error[where(radial_velocity ne 0)]
   endif
   
   binsize=.05
   nbins=1000
   xrange=[-10,10]
   yrange=[0,4e+4]
   if keyword_set(inob2) then yrange=[0,1000]
   xtitle='Parallax (mas)'
   hist_plot,parallax,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   xtitle='pmra (mas/yr)'
   hist_plot,pmra,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   xtitle='pmdec (mas/yr)'
   hist_plot,pmdec,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   if keyword_set(inob2) then begin
         binsize=5
         nbins=2000
         xrange=[0,10000]
         yrange=[0,1000]
         xtitle='Distance (pc)'
         hist_plot,dist,binsize=binsize,nbins=nbins,$
                   xtitle=xtitle,ytitle="N",title="",$
                   charsize=2,charthick=2,xthick=2,ythick=2,$
                   xrange=xrange,yrange=yrange
      endif
   pm=pmra^2+pmdec^2
   hist_plot,pm,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
