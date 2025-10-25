pro gaiaobfile,drange=drange,help=help,ps=ps
;+
; NAME: GAIAOBFILE             
;       
;        ============================================================
;        Syntax:gaiaobfile,drange=[dmin,dmax],help=help,ps=ps
;        ============================================================
;
;   gaiaobfile  - Make cuts to select OB stars from Wright et al 2015
;   ----------      and Berlanas et al 2017, and write to a file
;
;
;   KEYWORDS:
;          drange - array for min and max distances in pc.
;                       Default is [1000,2000]  
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 19 June 2018
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'gaiaobfile' & return & endif 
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

fname = '/home/danryb/Cygnus/data/GAIA/ob/gaianear.dat'
data  = ' '
read_table,fname,data=data,/silent

;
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
radial_velocity       = data.radial_velocity      
radial_velocity_error = data.radial_velocity_error
bp_rp                 = data.bp_rp                
bp_g                  = data.bp_g                 
g_rp                  = data.g_rp                 
teff_val              = data.teff_val             
teff_percentile_lower = data.teff_percentile_lower
teff_percentile_upper = data.teff_percentile_upper
phot_g_mean_mag       = data.phot_g_mean_mag
lum_val               = data.lum_val
lum_percentile_lower  = data.lum_percentile_lower
lum_percentile_upper  = data.lum_percentile_upper
gl                    = data.gl
gb                    = data.gb


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;; MAKE DISTANCE CUTS ;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

if ~keyword_set(drange) then drange = [1000.,2000.]

distance_pc = 1000./parallax
in_distance_range = where(finite(distance_pc) and $
                          distance_pc gt min(drange) and $
                          distance_pc lt max(drange))

id                    = id[in_distance_range]                    
ra                    = ra[in_distance_range]                   
ra_error              = ra_error[in_distance_range]              
dec                   = dec[in_distance_range]                   
dec_error             = dec_error[in_distance_range]             
parallax              = parallax[in_distance_range]              
parallax_error        = parallax_error[in_distance_range]        
parallax_over_error   = parallax_over_error[in_distance_range]   
pmra                  = pmra[in_distance_range]                  
pmra_error            = pmra_error[in_distance_range]            
pmdec                 = pmdec[in_distance_range]                 
pmdec_error           = pmdec_error[in_distance_range]           
radial_velocity       = radial_velocity[in_distance_range]       
radial_velocity_error = radial_velocity_error[in_distance_range] 
bp_rp                 = bp_rp[in_distance_range]                 
bp_g                  = bp_g[in_distance_range]                  
g_rp                  = g_rp[in_distance_range]                  
teff_val              = teff_val[in_distance_range]              
teff_percentile_lower = teff_percentile_lower[in_distance_range] 
teff_percentile_upper = teff_percentile_upper[in_distance_range] 
phot_g_mean_mag       = phot_g_mean_mag[in_distance_range]       
lum_val               = lum_val[in_distance_range]               
lum_percentile_lower  = lum_percentile_lower[in_distance_range]  
lum_percentile_upper  = lum_percentile_upper[in_distance_range]  
gl                    = gl[in_distance_range]
gb                    = gb[in_distance_range]


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;; WRITE TO A FILE ;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

fname='/home/danryb/Cygnus/data/GAIA/ob/test_ob.dat'
openw,unit,fname,/get_lun
printf,unit,'OB candidates in GAIA'

headfmt='(' + $
        'a2,2x,' + $
        'a2,2x,' + $
        'a8,2x,' + $
        'a3,2x,' + $
        'a9,2x,' + $
        'a8,2x,' + $
        'a14,2x,' + $
        'a19,2x,' + $
        'a4,2x,' + $
        'a10,2x,' + $
        'a5,2x,' + $
        'a11,2x,' + $
        'a15,2x,' + $
        'a5,2x,' + $
        'a4,2x,' + $
        'a4,2x,' + $
        'a15,2x,' + $
        'a21,2x,' + $
        'a8,2x,' + $
        'a21,2x,' + $
        'a21,2x,' + $
        'a7,2x,' + $
        'a20,2x,' + $
        'a20,2x,' + $
        'a2,2x,' + $
        'a2,2x' + $
        ')'

printf,unit,$
       'id',$                    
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
       'phot_g_mean_mag',$
       'bp_rp',$                
       'bp_g',$                 
       'g_rp',$                 
       'radial_velocity',$           
       'radial_velocity_error',$
       'teff_val',$             
       'teff_percentile_lower',$
       'teff_percentile_upper',$
       'lum_val',$
       'lum_percentile_lower',$
       'lum_percentile_upper',$
       'gl',$                  
       'gb',$
       format=headfmt



unitsfmt='(' + $
         'a2,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a6,2x,' + $
         'a6,2x,' + $
         'a6,2x,' + $
         'a6,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a3,2x,' + $
         'a4,2x,' + $
         'a4,2x,' + $
         'a1,2x,' + $
         'a1,2x,' + $
         'a1,2x,' + $
         'a4,2x,' + $
         'a4,2x,' + $
         'a4,2x,' + $
         'a3,2x,' + $
         'a3,2x' + $
         ')'

printf,unit,$
       'id',$                    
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
       'mag',$
       'mag',$                
       'mag',$                 
       'mag',$                 
       'km/s',$           
       'km/s',$
       'K',$             
       'K',$
       'K',$
       'LSun',$
       'LSun',$
       'LSun',$
       'deg',$                  
       'deg',$
       format=unitsfmt



datafmt='(' + $
        'i19,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x,' + $
        'f12.5,2x' + $
        ')'

nstars = n_elements(id)
for i=0,nstars-1 do begin
   
   printf,unit,$
          id[i],$                    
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
          phot_g_mean_mag[i],$
          bp_rp[i],$                
          bp_g[i],$                 
          g_rp[i],$                 
          radial_velocity[i],$           
          radial_velocity_error[i],$
          teff_val[i],$             
          teff_percentile_lower[i],$
          teff_percentile_upper[i],$
          lum_val[i],$
          lum_percentile_lower[i],$
          lum_percentile_upper[i],$
          gl[i],$                  
          gb[i],$
          format=datafmt
endfor

free_lun,unit
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
