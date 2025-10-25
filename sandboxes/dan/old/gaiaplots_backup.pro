pro gaiaplots,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
              help=help,ps=ps
;+
; NAME: GAIAPLOTS             
;       
;        ============================================================
;        Syntax:gaiaplots,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                         help=help,ps=ps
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
;              ymax - control plot range\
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

; Calculate the absolute magnitude (see GAIA paper)
MG                    = phot_g_mean_mag + 5 + 5*alog10(parallax/1000)

; Calculate the distance in pc and kpc
distance_pc           = 1000./parallax
distance_kpc          = 1./parallax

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
xyouts,79.75,1.25,'16546 Sources',charsize=2.5,charthick=2.5,$
       align=0.5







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




; Plot HRD for different distances
dist_500to550  = where(distance_pc ge 500 and distance_pc le 550)
dist_550to600  = where(distance_pc ge 550 and distance_pc le 600)
dist_600to650  = where(distance_pc ge 600 and distance_pc le 650)
dist_650to700  = where(distance_pc ge 650 and distance_pc le 700)
dist_700to750  = where(distance_pc ge 700 and distance_pc le 750)
dist_750to800  = where(distance_pc ge 750 and distance_pc le 800)
dist_800to850  = where(distance_pc ge 800 and distance_pc le 850)
dist_850to900  = where(distance_pc ge 850 and distance_pc le 900)
dist_900to950  = where(distance_pc ge 900 and distance_pc le 950)
dist_950to1000  = where(distance_pc ge 950 and distance_pc le 1000)
dist_1000to1050 = where(distance_pc ge 1000 and distance_pc le 1050)
dist_1050to1100 = where(distance_pc ge 1050 and distance_pc le 1100)
dist_1100to1150 = where(distance_pc ge 1100 and distance_pc le 1150)
dist_1150to1200 = where(distance_pc ge 1150 and distance_pc le 1200)
dist_1200to1250 = where(distance_pc ge 1200 and distance_pc le 1250)
dist_1250to1300 = where(distance_pc ge 1250 and distance_pc le 1300)
dist_1300to1350 = where(distance_pc ge 1300 and distance_pc le 1350)
dist_1350to1400 = where(distance_pc ge 1350 and distance_pc le 1400)
dist_1400to1450 = where(distance_pc ge 1400 and distance_pc le 1450)
dist_1450to1500 = where(distance_pc ge 1450 and distance_pc le 1500)
dist_1500to1550 = where(distance_pc ge 1500 and distance_pc le 1550)
dist_1550to1600 = where(distance_pc ge 1550 and distance_pc le 1600)
dist_1600to1650 = where(distance_pc ge 1600 and distance_pc le 1650)
dist_1650to1700 = where(distance_pc ge 1650 and distance_pc le 1700)
dist_1700to1750 = where(distance_pc ge 1700 and distance_pc le 1750)
dist_1750to1800 = where(distance_pc ge 1750 and distance_pc le 1800)
dist_1800to1850 = where(distance_pc ge 1800 and distance_pc le 1850)
dist_1850to1900 = where(distance_pc ge 1850 and distance_pc le 1900)
dist_1900to1950 = where(distance_pc ge 1900 and distance_pc le 1950)
dist_1950to2000 = where(distance_pc ge 1950 and distance_pc le 2000)
dist_2000to2050 = where(distance_pc ge 2000 and distance_pc le 2050)
dist_2050to2100 = where(distance_pc ge 2050 and distance_pc le 2100)



plot,bp_rp[dist_500to550],MG[dist_500to550],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='500 pc to 550 pc'

plot,bp_rp[dist_550to600],MG[dist_550to600],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='550 pc to 600 pc'

plot,bp_rp[dist_600to650],MG[dist_600to650],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='600 pc to 650 pc'

plot,bp_rp[dist_650to700],MG[dist_650to700],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='650 pc to 700 pc'

plot,bp_rp[dist_700to750],MG[dist_700to750],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='700 pc to 750 pc'

plot,bp_rp[dist_750to800],MG[dist_750to800],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='750 pc to 800 pc'

plot,bp_rp[dist_800to850],MG[dist_800to850],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='800 pc to 850 pc'

plot,bp_rp[dist_850to900],MG[dist_850to900],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='850 pc to 900 pc'

plot,bp_rp[dist_900to950],MG[dist_900to950],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='900 pc to 950 pc'

plot,bp_rp[dist_950to1000],MG[dist_950to1000],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='950 pc to 1000 pc'

plot,bp_rp[dist_1000to1050],MG[dist_1000to1050],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1000 pc to 1050 pc'

plot,bp_rp[dist_1050to1100],MG[dist_1050to1100],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1050 pc to 1100 pc'

plot,bp_rp[dist_1100to1150],MG[dist_1100to1150],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1100 pc to 1150 pc'

plot,bp_rp[dist_1150to1200],MG[dist_1150to1200],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1150 pc to 1200 pc'

plot,bp_rp[dist_1200to1250],MG[dist_1200to1250],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1200 pc to 1250 pc'

plot,bp_rp[dist_1250to1300],MG[dist_1250to1300],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1250 pc to 1300 pc'

plot,bp_rp[dist_1300to1350],MG[dist_1300to1350],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1300 pc to 1350 pc'

plot,bp_rp[dist_1350to1400],MG[dist_1350to1400],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1350 pc to 1400 pc'

plot,bp_rp[dist_1400to1450],MG[dist_1400to1450],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1400 pc to 1450 pc'

plot,bp_rp[dist_1450to1500],MG[dist_1450to1500],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1450 pc to 1500 pc'

plot,bp_rp[dist_1500to1550],MG[dist_1500to1550],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1500 pc to 1550 pc'

plot,bp_rp[dist_1550to1600],MG[dist_1550to1600],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1550 pc to 1600 pc'

plot,bp_rp[dist_1600to1650],MG[dist_1600to1650],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1600 pc to 1650 pc'

plot,bp_rp[dist_1650to1700],MG[dist_1650to1700],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1650 pc to 1700 pc'

plot,bp_rp[dist_1700to1750],MG[dist_1700to1750],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1700 pc to 1750 pc'

plot,bp_rp[dist_1750to1800],MG[dist_1750to1800],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='750 pc to 800 pc'

plot,bp_rp[dist_1800to1850],MG[dist_1800to1850],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1800 pc to 1850 pc'

plot,bp_rp[dist_1850to1900],MG[dist_1850to1900],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1850 pc to 1900 pc'

plot,bp_rp[dist_1900to1950],MG[dist_1900to1950],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1900 pc to 1950 pc'

plot,bp_rp[dist_1950to2000],MG[dist_1950to2000],$
     thick=2,xtitle=bp_rp_title,ytitle=MG_title,$
     charsize=2.5,charthick=2.5,psym=8,yrange=[20,-5],/ystyle,$
     title='1950 pc to 2000 pc'


spacing  = 50
min_dist = 500
max_dist = min_dist + spacing

while (max_dist le 2100) do begin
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

;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
