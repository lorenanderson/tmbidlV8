pro gaiaob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            write=write,remove=remove,ob=ob,help=help,ps=ps
;+
; NAME: GAIAOB2             
;       
;        ============================================================
;        Syntax:gaiaob2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                       write=write,ob=ob,help=help,ps=ps
;        ============================================================
;
;   gaiaob2  - Analyze all GAIA stars in Cyg OB2 and create 
;   -------      a plot of their spatial distributiion, and histograms
;                for parallax, distance, pmra, pmdec, and pm and
;                color-color diagrams
;  
;
;
;   KEYWORDS: write - write the stars to a file
;                     (/home/danryb/Cygnus/data/GAIA/near/gaianear.dat'
;              xmin - control plot range
;              xmax - control plot range
;              ymin - control plot range
;              ymax - control plot range
;            remove - get rid of the stars without measured values
;                ob - only consider the OB stars  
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
if Keyword_Set(help) then begin & get_help,'gaiaob2' & return & endif 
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

if ~keyword_set(xmin) then xmin = 79.
if ~keyword_set(xmax) then xmax = 81.
if ~keyword_set(ymin) then ymin = 0.
if ~keyword_set(ymax) then ymax = 2.

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; WRITE THE NEARBY STARS TO A FILE IF KEYWORD IS PASSED ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

if keyword_set(write) then begin
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;; READ IN ALL OF THE GAIA DATA FOR CYG X ;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

   datadir='/home/danryb/Cygnus/data/GAIA/'
   files = file_search('/home/danryb/Cygnus/data/GAIA/GaiaSource*')
   
;
   id                    = []
   ra                    = []
   ra_error              = []
   dec                   = []
   dec_error             = []
   parallax               = []
   parallax_error         = []
   parallax_over_error    = []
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
      parallax               = [parallax,data.field10]
      parallax_error         = [parallax_error,data.field11]
      parallax_over_error    = [parallax_over_error,data.field12]
      pmra                  = [pmra,data.field13]
      pmra_error            = [pmra_error,data.field14]
      pmdec                 = [pmdec,data.field15]
      pmdec_error           = [pmdec_error,data.field16]
      radial_velocity       = [radial_velocity,data.field67]
      radial_velocity_error = [radial_velocity_error,data.field68]
   endfor
   
; Calculate gl and gb
   ra_hrs = ra /15
   glactc,ra_hrs,dec,2000,gl,gb,1
;
   
   
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;; FIND THE GAIA IN CYG OB2 ;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
   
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
   


   fname='/home/danryb/Cygnus/data/GAIA/near/inob2_updated.dat'
   openw,unit,fname,/get_lun
   printf,unit,'GAIA objects near OB stars in Cyg OB2'
   
   
   headfmt='(a2,1x,a2,1x,2x,1x,a2,1x,a8,1x,a3,1x,a9,1x,a8,1x,a14,1x,a19,1x,a4,1x,a10,1x,a5,1x,a11,1x,a15,1x,a21)'
   printf,unit,$
          'id',$
          'gl',$
          'gb',$
          'ra',$                   
          'ra_error',$             
          'dec',$                  
          'dec_error',$            
          'parallax',$              
          'parallax_error',$        
          'parallax_over_error',$   
          'pmra',$                 
          'pmra_error',$           
          'pmdec',$                
          'pmdec_error',$          
          'radial_velocity',$
          'radial_velocity_error',$
          format=headfmt
   



   unitsfmt='(a2,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a6,1x,a6,1x,a6,1x,a6,1x,a4,1x,a4)'
   printf,unit,$
          'id',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'deg',$
          'mas',$
          'mas',$
          'mas',$
          'mas/yr',$
          'mas/yr',$
          'mas/yr',$
          'mas/yr',$
          'km/s',$
          'km/s',$
          format=unitsfmt
;
   fmt='(i19,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x,f10.6,1x)'
   for i=0,nob2 - 1 do begin
      printf,unit,$
             id[i],$
             gl[i],$
             gb[i],$
             ra[i],$                   
             ra_error[i],$             
             dec[i],$                  
             dec_error[i],$            
             parallax[i],$              
             parallax_error[i],$        
             parallax_over_error[i],$   
             pmra[i],$                 
             pmra_error[i],$           
             pmdec[i],$                
             pmdec_error[i],$          
             radial_velocity[i],$      
             radial_velocity_error[i],$
             format=fmt
   endfor

   free_lun,unit
endif
;
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; MAKE HISTOGRAMS OF THE IMPORTANT QUANTITIES ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
if ~keyword_set(write) then begin
   fname = '/home/danryb/Cygnus/data/GAIA/CygOB2/inob2.dat'
   data=' '
   read_table,fname,data=data,/silent
   id                    = data.id
   gl                    = data.gl
   gb                    = data.gb
   ra                    = data.ra
   ra_error              = data.ra_error
   dec                   = data.dec
   dec_error             = data.dec_error
   parallax              = data.parallax
   parallax_error        = data.parallax_error
   parallax_over_error   = data.parallax_over_error
   pmra                  = data.pmra
   pmra_error            = data.pmra_error
   pmdec                 = data.pmdec
   pmdec_error           = data.pmdec_error
   phot_g_mean_mag       = data.phot_g_mean_mag
   bp_rp                 = data.bp_rp 
   bp_g                  = data.bp_rp
   g_rp                  = data.g_rp
   radial_velocity       = data.radial_velocity
   radial_velocity_error = data.radial_velocity_error
   teff_val              = data.teff_val
   teff_percentile_upper = data.teff_percentile_upper
   teff_percentile_lower = data.teff_percentile_lower
   lum_val               = data.lum_val
   lum_percentile_upper  = data.lum_percentile_upper
   lum_percentile_lower  = data.lum_percentile_lower
   n_inob2               = n_elements(id)
   


   MG = phot_g_mean_mag + 5 + 5*alog10(parallax/1000)

   parallax              = parallax[where(parallax ne 0)]
   parallax_error        = parallax_error[where(parallax ne 0)]
   parallax_over_error   = parallax_over_error[where(parallax ne 0)]
   pmra                  = pmra[where(pmra ne 0)]
   pmra_error            = pmra_error[where(pmra ne 0)]
   pmdec                 = pmdec[where(pmdec ne 0)]
   pmdec_error           = pmdec_error[where(pmdec ne 0)]
   radial_velocity       = radial_velocity[where(radial_velocity ne 0)]
   radial_velocity_error = radial_velocity_error[where(radial_velocity ne 0)]
   

; First plot the positions of the stars

   xtitle='Galactic Longitude'
   ytitle='Galactic Latitude'
   title=''
   syms,1,1,1
   plot,gl,gb,xrange=[xmax,xmin],yrange=[ymin,ymax],$
        thick=2.0,xtitle=xtitle,ytitle=ytitle,title=title,$
        charsize=2.5,charthick=2.5,/isotropic,psym=8
   xyouts,79.75,1.25,'16546 Sources',charsize=2.5,charthick=2.5,$
          align=0.5


; Now make the histograms
   
   binsize=.05
   nbins=1000
   xrange=[-10,10]
   yrange=[0,1000]
   xtitle='Parallax (mas)'
   hist_plot,parallax,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   yrange=[0,500]
   xtitle=textoidl('\mu_{\alpha} (mas/yr)')
   hist_plot,pmra,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   xtitle=textoidl('\mu_{\delta} (mas/yr)')
   hist_plot,pmdec,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
   xrange=[0,15]
   xtitle=textoidl('|\mu| (mas/yr)')
   pm=sqrt(pmra^2+pmdec^2)
   hist_plot,pm,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange

   binsize=20
   nbins=4000
   xrange=[0,5000]
   yrange=[0,200]
   xtitle='Distance (pc)'
   distance = 1/parallax * 1e+3
   hist_plot,distance,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange

; Now plot color color diagrams   
   bp_rp_title=textoidl('G_{BP}-G_{RP}')
   bp_g_title=textoidl('G_{BP}-G')
   g_rp_title=textoidl('G-G_{RP}')

   syms,1,1,1
   plot,bp_rp,bp_g,thick=2,xtitle=bp_rp_title,ytitle=bp_g_title,$
        charsize=2.5,charthick=2.5,psym=8
   plot,bp_g,bp_rp,thick=2,ytitle=bp_rp_title,xtitle=bp_g_title,$
        charsize=2.5,charthick=2.5,psym=8
   plot,bp_rp,g_rp,thick=2,xtitle=bp_rp_title,ytitle=g_rp_title,$
        charsize=2.5,charthick=2.5,psym=8
   plot,g_rp,bp_rp,thick=2,ytitle=bp_rp_title,xtitle=g_rp_title,$
        charsize=2.5,charthick=2.5,psym=8
   plot,bp_g,g_rp,thick=2,xtitle=bp_g_title,ytitle=g_rp_title,$
        charsize=2.5,charthick=2.5,psym=8
   plot,g_rp,bp_g,thick=2,ytitle=bp_g_title,xtitle=g_rp_title,$
        charsize=2.5,charthick=2.5,psym=8


; Now plot the HR diagram
   MG_title=textoidl('M_{G}')
   plot,bp_rp,MG,thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
        charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle

   logL = alog10(lum_val)
   L_title=textoidl('log_{10}(L)')
   plot,bp_rp,logL,thick=2,xtitle=bp_rp_title,ytitle=L_title,$
        charsize=2.5,charthick=2.5,psym=8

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
