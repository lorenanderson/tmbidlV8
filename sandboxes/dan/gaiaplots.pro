pro gaiaplots,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
              extinction=extinction,ob=ob,colorrange=colorrange,$
              both=both,help=help,ps=ps
;+
; NAME: GAIAPLOTS             
;       
;        ============================================================
;        Syntax:gaiaplots,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                         extinction=extinction,ob=ob,$
;                         colorrange=colorrange,both=both,help=help,ps=ps
;        ============================================================
;
;   gaiaplots  - Make plots for GAIA stars in Cyg OB2
;   -------
;
;
;   KEYWORDS:
  ;            xmin - control plot range
;              xmax - control plot range
;              ymin - control plot range
;              ymax - control plot range
;        extinction - (try to) account for the extinction
;                ob - only consider the possible OB stars
;        colorrange - the range of GBP-GRP colors (default is all
;                     colors)
;              both - do plots for all stars and overplot OB stars in red  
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
if Keyword_Set(help) then begin & get_help,'gaiaplots' & return & endif 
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


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;; READ IN THE STARS FROM GAIA IN CYG OB2 ;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
fname = '/home/danryb/Cygnus/data/GAIA/CygOB2/inob2.dat'
if keyword_set(ob) then $
   fname = '/home/danryb/Cygnus/data/GAIA/ob/gaianear.dat'
data  = ' '
read_table,fname,data=data,/silent

id                    = data.id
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
bp_g                  = data.bp_g
g_rp                  = data.g_rp
radial_velocity       = data.radial_velocity
radial_velocity_error = data.radial_velocity_error
teff_val              = data.teff_val
teff_percentile_lower = data.teff_percentile_lower
teff_percentile_upper = data.teff_percentile_upper
lum_val               = data.lum_val
lum_percentile_lower  = data.lum_percentile_lower
lum_percentile_upper  = data.lum_percentile_upper
gl                    = data.gl
gb                    = data.gb
n_inob2               = n_elements(id)


if keyword_set(both) then begin
;   fname = '/home/danryb/Cygnus/data/GAIA/ob/gaianear.dat'
   fname = '/home/danryb/Cygnus/data/GAIA/ob/gaianear_1to2kpc.dat'
   data  = ' '
   read_table,fname,data=data,/silent

   id_ob                    = data.id
   ra_ob                    = data.ra
   ra_error_ob              = data.ra_error
   dec_ob                   = data.dec
   dec_error_ob             = data.dec_error
   parallax_ob              = data.parallax
   parallax_error_ob        = data.parallax_error
   parallax_over_error_ob   = data.parallax_over_error
   pmra_ob                  = data.pmra
   pmra_error_ob            = data.pmra_error
   pmdec_ob                 = data.pmdec
   pmdec_error_ob           = data.pmdec_error
   phot_g_mean_mag_ob       = data.phot_g_mean_mag
   bp_rp_ob                 = data.bp_rp
   bp_g_ob                  = data.bp_g
   g_rp_ob                  = data.g_rp
   radial_velocity_ob       = data.radial_velocity
   radial_velocity_error_ob = data.radial_velocity_error
   teff_val_ob              = data.teff_val
   teff_percentile_lower_ob = data.teff_percentile_lower
   teff_percentile_upper_ob = data.teff_percentile_upper
   lum_val_ob               = data.lum_val
   lum_percentile_lower_ob  = data.lum_percentile_lower
   lum_percentile_upper_ob  = data.lum_percentile_upper
   gl_ob                    = data.gl
   gb_ob                    = data.gb
   n_inob2_ob               = n_elements(id)
endif

; Calculate the absolute magnitude (see GAIA paper)
MG                    = phot_g_mean_mag + 5 + 5*alog10(parallax/1000)

; Calculate the distance in pc and kpc
distance_pc           = 1000./parallax
distance_kpc          = 1./parallax


if keyword_set(extinction) then begin
   g_extinction  = 0
   bp_extinction = 0
   rp_extinction = 0
   bp_rp         = bp_rp + bp_extinction - rp_extinction
   bp_g          = bp_g  + bp_extinction - g_extinction
   g_rp          = g_rp  + g_extinction  - rp_extinction
endif


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;; NOW MAKE A BUNCH OF PLOTS ;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; First plot the positions of the stars

xtitle='Galactic Longitude'
ytitle='Galactic Latitude'
title=''
syms,1,1,1
plot,gl,gb,xrange=[xmax,xmin],yrange=[ymin,ymax],$
     thick=2.0,xtitle=xtitle,ytitle=ytitle,title=title,$
     charsize=2.5,charthick=2.5,/isotropic,psym=8
if ~keyword_set(ob) then begin
   xyouts,79.75,1.25,'16546 Sources',charsize=2.5,charthick=2.5,$
          align=0.5
endif else begin
   xyouts,79.75,1.25,'1617 Sources',charsize=2.5,charthick=2.5,$
          align=0.5
endelse




; Now consider only the stars with known parallaxes
with_parallax = where(parallax ne 0)


id                    = id[with_parallax]                   
ra                    = ra[with_parallax]
ra_error              = ra_error[with_parallax]                 
dec                   = dec[with_parallax]                  
dec_error             = dec_error[with_parallax]            
parallax              = parallax[with_parallax]             
parallax_error        = parallax_error[with_parallax]       
parallax_over_error   = parallax_over_error[with_parallax]  
pmra                  = pmra[with_parallax]                 
pmra_error            = pmra_error[with_parallax]           
pmdec                 = pmdec[with_parallax]                
pmdec_error           = pmdec_error[with_parallax]          
phot_g_mean_mag       = phot_g_mean_mag[with_parallax]      
bp_rp                 = bp_rp[with_parallax]                
bp_g                  = bp_g[with_parallax]                 
g_rp                  = g_rp[with_parallax]                 
radial_velocity       = radial_velocity[with_parallax]      
radial_velocity_error = radial_velocity_error[with_parallax]
teff_val              = teff_val[with_parallax]             
teff_percentile_lower = teff_percentile_lower[with_parallax]
teff_percentile_upper = teff_percentile_upper[with_parallax]
lum_val               = lum_val[with_parallax]              
lum_percentile_lower  = lum_percentile_lower[with_parallax] 
lum_percentile_upper  = lum_percentile_upper[with_parallax] 
gl                    = gl[with_parallax]                   
gb                    = gb[with_parallax]
MG                    = MG[with_parallax]
distance_pc           = distance_pc[with_parallax]
distance_kpc          = distance_kpc[with_parallax]


if keyword_set(both) then begin
   with_parallax_ob = where(parallax_ob ne 0)


   id_ob                    = id[with_parallax_ob]                   
   ra_ob                    = ra[with_parallax_ob]
   ra_error_ob              = ra_error[with_parallax_ob]                 
   dec_ob                   = dec[with_parallax_ob]                  
   dec_error_ob             = dec_error[with_parallax_ob]            
   parallax_ob              = parallax_ob[with_parallax_ob]             
   parallax_error_ob        = parallax_error[with_parallax_ob]       
   parallax_over_error_ob   = parallax_over_error[with_parallax_ob]  
   pmra_ob                  = pmra[with_parallax_ob]                 
   pmra_error_ob            = pmra_error[with_parallax_ob]           
   pmdec_ob                 = pmdec[with_parallax_ob]                
   pmdec_error_ob           = pmdec_error[with_parallax_ob]          
   phot_g_mean_mag_ob       = phot_g_mean_mag[with_parallax_ob]      
   bp_rp_ob                 = bp_rp[with_parallax_ob]                
   bp_g_ob                  = bp_g[with_parallax_ob]                 
   g_rp_ob                  = g_rp[with_parallax_ob]                 
   radial_velocity_ob       = radial_velocity[with_parallax_ob]      
   radial_velocity_error_ob = radial_velocity_error[with_parallax_ob]
   teff_val_ob              = teff_val[with_parallax_ob]             
   teff_percentile_lower_ob = teff_percentile_lower[with_parallax_ob]
   teff_percentile_upper_ob = teff_percentile_upper[with_parallax_ob]
   lum_val_ob               = lum_val[with_parallax_ob]              
   lum_percentile_lower_ob  = lum_percentile_lower[with_parallax_ob] 
   lum_percentile_upper_ob  = lum_percentile_upper[with_parallax_ob] 
   gl_ob                    = gl[with_parallax_ob]                   
   gb_ob                    = gb[with_parallax_ob]
   MG_ob                    = MG[with_parallax_ob]

endif

if keyword_set(colorrange) then begin
   with_color = where(bp_rp gt min(colorrange) and $
                      bp_rp lt max(colorrange))
   
   id                    = id[with_color]                   
   ra                    = ra[with_color]
   ra_error              = ra_error[with_color]                 
   dec                   = dec[with_color]                  
   dec_error             = dec_error[with_color]            
   parallax              = parallax[with_color]             
   parallax_error        = parallax_error[with_color]       
   parallax_over_error   = parallax_over_error[with_color]  
   pmra                  = pmra[with_color]                 
   pmra_error            = pmra_error[with_color]           
   pmdec                 = pmdec[with_color]                
   pmdec_error           = pmdec_error[with_color]          
   phot_g_mean_mag       = phot_g_mean_mag[with_color]      
   bp_rp                 = bp_rp[with_color]                
   bp_g                  = bp_g[with_color]                 
   g_rp                  = g_rp[with_color]                 
   radial_velocity       = radial_velocity[with_color]      
   radial_velocity_error = radial_velocity_error[with_color]
   teff_val              = teff_val[with_color]             
   teff_percentile_lower = teff_percentile_lower[with_color]
   teff_percentile_upper = teff_percentile_upper[with_color]
   lum_val               = lum_val[with_color]              
   lum_percentile_lower  = lum_percentile_lower[with_color] 
   lum_percentile_upper  = lum_percentile_upper[with_color] 
   gl                    = gl[with_color]                   
   gb                    = gb[with_color]
   MG                    = MG[with_color]
   distance_pc           = distance_pc[with_color]
   distance_kpc          = distance_kpc[with_color]

endif


; Plot color vs distnace
dvcolortitle=textoidl('G_{BP}-G{RP}')
syms,1,.05,1
plot,abs(distance_pc[where(bp_rp ne 0)]),bp_rp[where(bp_rp ne 0)],psym=8,$
     xtitle='Distance (pc)',ytitle=dvcolortitle,$
     title='',charsize=2,charthick=2.5,ythick=2,$
     xthick=2,xrange=[0,3e+3],yrange=[-1,8]


if keyword_set(both) then begin
   syms,1,.7,1
   plot,abs(distance_pc[where(bp_rp ne 0)]),bp_rp[where(bp_rp ne 0)],psym=8,$
        xtitle='Distance (pc)',ytitle=dvcolortitle,$
        title='',charsize=2,charthick=2.5,ythick=2,$
        xthick=2,xrange=[0,3e+3],yrange=[-1,8]
   dist_ob = 1000./parallax_ob
   oplot,abs(dist_ob[where(bp_rp_ob ne 0)]),bp_rp_ob[where(bp_rp_ob ne 0)],$
         psym=8,color=!red
endif

syms,1,1,1
; Now make the histograms

binsize=.05
nbins=1000
xrange=[-10,10]
yrange=[0,1000]
if keyword_set(ob) then yrange=[0,150]
xtitle='Parallax (mas)'
hist_plot,parallax,binsize=binsize,nbins=nbins,$
          xtitle=xtitle,ytitle="N",title="",$
          charsize=2,charthick=2,xthick=2,ythick=2,$
          xrange=xrange,yrange=yrange
if keyword_set(both) then ohist_plot,parallax_ob,color=!red,$
                                     binsize=binszie,nbins=nbins
yrange=[0,500]
if keyword_set(ob) then yrange=[0,50]
xtitle=textoidl('\mu_{\alpha} (mas/yr)')
hist_plot,pmra,binsize=binsize,nbins=nbins,$
          xtitle=xtitle,ytitle="N",title="",$
          charsize=2,charthick=2,xthick=2,ythick=2,$
          xrange=xrange,yrange=yrange
if keyword_set(both) then ohist_plot,pmra_ob,color=!red,$
                                     binsize=binszie,nbins=nbins

xtitle=textoidl('\mu_{\delta} (mas/yr)')
hist_plot,pmdec,binsize=binsize,nbins=nbins,$
          xtitle=xtitle,ytitle="N",title="",$
          charsize=2,charthick=2,xthick=2,ythick=2,$
          xrange=xrange,yrange=yrange
if keyword_set(both) then ohist_plot,pmdec_ob,color=!red,$
                                     binsize=binszie,nbins=nbins

xrange=[0,15]
xtitle=textoidl('|\mu| (mas/yr)')
pm=sqrt(pmra^2+pmdec^2)
if keyword_set(both) then begin
   pm_ob=sqrt(pmra_ob^2+pmdec_ob^2)
   hist_plot,pm,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=xrange,yrange=yrange
endif
if keyword_set(both) then ohist_plot,pm_ob,color=!red,$
                                     binsize=binszie,nbins=nbins



binsize=20
nbins=4000
xrange=[0,5000]
yrange=[0,200]
if keyword_set(ob) then yrange=[0,50]
xtitle='Distance (pc)'
distance = 1/parallax * 1e+3
hist_plot,distance,binsize=binsize,nbins=nbins,$
          xtitle=xtitle,ytitle="N",title="",$
          charsize=2,charthick=2,xthick=2,ythick=2,$
          xrange=xrange,yrange=yrange

if keyword_set(both) then begin
   dist_ob = 1/parallax_ob*1e+3
   ohist_plot,dist_ob,binsize=binsize,nbins=nbins,$
             color=!red
endif

; Now plot color color diagrams   
bp_rp_title=textoidl('G_{BP}-G_{RP}')
bp_g_title=textoidl('G_{BP}-G')
g_rp_title=textoidl('G-G_{RP}')

syms,1,1,1
plot,bp_rp,bp_g,thick=2,xtitle=bp_rp_title,ytitle=bp_g_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,bp_rp_ob,bp_g_ob,psym=8,color=!red
plot,bp_g,bp_rp,thick=2,ytitle=bp_rp_title,xtitle=bp_g_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,bp_g_ob,bp_rp_ob,psym=8,color=!red
plot,bp_rp,g_rp,thick=2,xtitle=bp_rp_title,ytitle=g_rp_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,bp_rp_ob,g_rp_ob,psym=8,color=!red
plot,g_rp,bp_rp,thick=2,ytitle=bp_rp_title,xtitle=g_rp_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,g_rp_ob,bp_rp_ob,psym=8,color=!red
plot,bp_g,g_rp,thick=2,xtitle=bp_g_title,ytitle=g_rp_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,bp_g_ob,g_rp_ob,psym=8,color=!red
plot,g_rp,bp_g,thick=2,ytitle=bp_g_title,xtitle=g_rp_title,$
     charsize=2.5,charthick=2.5,psym=8
if keyword_set(both) then oplot,g_rp_ob,bp_g_ob,psym=8,color=!red


; Now plot the HR diagram
MG_title=textoidl('M_{G}')
plot,bp_rp,MG,thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle

if keyword_set(both) then oplot,bp_rp_ob,MG_ob,psym=8,color=!red


plot,bp_rp,MG,thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle

for i=0,n_elements(bp_rp)-1 do begin
   if finite(distance_pc[i]) then color=distance_pc[i]/10.
   if ~finite(distance_pc[i]) then color=!black
   oplot,[bp_rp[i]],[MG[i]],psym=8,color=color
endfor




logL = alog10(lum_val)
L_title=textoidl('log_{10}(L)')
plot,bp_rp,logL,thick=2,xtitle=bp_rp_title,ytitle=L_title,$
     charsize=2.5,charthick=2.5,psym=8



plot,bp_rp,logL,thick=2,xtitle=bp_rp_title,ytitle=L_title,$
     charsize=2.5,charthick=2.5,psym=8

for i=0,n_elements(bp_rp)-1 do begin
   if finite(distance_pc[i]) then color=distance_pc[i]/10.
   if ~finite(distance_pc[i]) then color=!black
   oplot,[bp_rp[i]],[logL[i]],psym=8,color=color
endfor



; Plot HRD for different distances

spacing  = 50
min_dist = 1000
max_dist = min_dist + spacing

while (max_dist le 2000) do begin
   max_dist= min_dist + spacing
   bounds = where(distance_pc ge min_dist and $
                  distance_pc le max_dist)
   title = strtrim(string(min_dist),1) + ' pc to ' + $
           strtrim(string(max_dist),1) + ' pc'
   plot,bp_rp[bounds],MG[bounds],$
        thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
        charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
        title=title,xrange=[-2,8]
   min_dist = max_dist ; for next plot 
endwhile


surface,dist(10),/xstyle,/ystyle,/zstyle,/nodata,/save, $
        yrange=[-2,8],xrange=[0,3000],zrange=[20,-5],$
        ytitle=bp_rp_title,xtitle='Distance (pc)',ztitle=MG_title,$
        charsize=2,charthick=1

syms,1,1.5,1
plots,distance,bp_rp,MG,color=!blue,psym=8,/t3d


;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
