pro gaiafindob,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
            help=help,ps=ps
;+
; NAME: GAIAFINDOB             
;       
;        ============================================================
;        Syntax:gaiafindob,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
;                       help=help,ps=ps
;        ============================================================
;
;   gaiafindob  - Sames as gaiaob2.pro, but only for OB stars
;   -------
;
;
;   KEYWORDS:  xmin - minimum longitude
;              xmax - maximum longitude
;              ymin - maximum latitude
;              ymax - maximum latitude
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
if Keyword_Set(help) then begin & get_help,'gaiafindob' & return & endif 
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
if ~keyword_set(xmax) then xmax = 360
if ~keyword_set(xmin) then xmin = 0
if ~keyword_set(ymax) then ymax = 90
if ~keyword_set(ymin) then ymin = -90
;
;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; READ THE OB STARS IN CYG OB2 (WRIGHT, BERLANAS) ;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

ob_ra  = []
ob_dec = []


fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
raw = tenv(rah, ram, ras)
decw = tenv(decd, decm, decs)


fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
rab = tenv(rah, ram, ras)
decb = tenv(decd, decm, decs)

raw = raw*15
rab = rab*15

ob_ra  = [raw,rab]
ob_dec = [decw,decb]



nstars = n_elements(ob_ra)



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
bp_rp                 = []
bp_g                  = []
g_rp                  = []
teff_val              = []
teff_percentile_lower = []
teff_percentile_upper = []
phot_g_mean_mag       = []
lum_val               = []
lum_percentile_lower  = []
lum_percentile_upper  = []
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
   phot_g_mean_mag       = [phot_g_mean_mag,data.field51]
   bp_rp                 = [bp_rp,data.field64]                
   bp_g                  = [bp_g,data.field65]                 
   g_rp                  = [g_rp,data.field66]  
   radial_velocity       = [radial_velocity,data.field67]
   radial_velocity_error = [radial_velocity_error,data.field68]               
   teff_val              = [teff_val,data.field79]             
   teff_percentile_lower = [teff_percentile_lower,data.field80]
   teff_percentile_upper = [teff_percentile_upper,data.field81]
   lum_val               = [lum_val,data.field92]             
   lum_percentile_lower  = [lum_percentile_lower,data.field93]
   lum_percentile_upper  = [lum_percentile_upper,data.field94]
endfor
;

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
phot_g_mean_mag       = phot_g_mean_mag[in_window_index]
bp_rp                 = bp_rp[in_window_index]                
bp_g                  = bp_g[in_window_index]
g_rp                  = g_rp[in_window_index]                
radial_velocity       = radial_velocity[in_window_index]
radial_velocity_error = radial_velocity_error[in_window_index]
teff_val              = teff_val[in_window_index]
teff_percentile_lower = teff_percentile_lower[in_window_index]
teff_percentile_upper = teff_percentile_upper[in_window_index]
lum_val               = lum_val[in_window_index]
lum_percentile_lower  = lum_percentile_lower[in_window_index]
lum_percentile_upper  = lum_percentile_upper[in_window_index]
gl                    = gl[in_window_index]
gb                    = gb[in_window_index]



near_ob = []
max_idx = fltarr(nstars)


for i=0,nstars-1 do begin
   ra_i  = ob_ra[i]
   dec_i = ob_dec[i]

   buffer = 1./150. ; spacing in deg from star
   
   near       = where((ra_i - ra)^2 + (dec_i - dec)^2 lt buffer^2)
   near_ob    = [near_ob,near]
   max_idx[i] = n_elements(near) - 1  
endfor

ngaia                 = n_elements(near_ob)
id                    = id[near_ob]
ra                    = ra[near_ob]
ra_error              = ra_error[near_ob]
dec                   = dec[near_ob]
dec_error             = dec_error[near_ob]
parallax              = parallax[near_ob]
parallax_error        = parallax_error[near_ob]
parallax_over_error   = parallax_over_error[near_ob]
pmra                  = pmra[near_ob]
pmra_error            = pmra_error[near_ob]
pmdec                 = pmdec[near_ob]
pmdec_error           = pmdec_error[near_ob]
phot_g_mean_mag       = phot_g_mean_mag[near_ob]
bp_rp                 = bp_rp[near_ob]                
bp_g                  = bp_g[near_ob]
g_rp                  = g_rp[near_ob]                
radial_velocity       = radial_velocity[near_ob]
radial_velocity_error = radial_velocity_error[near_ob]
teff_val              = teff_val[near_ob]
teff_percentile_lower = teff_percentile_lower[near_ob]
teff_percentile_upper = teff_percentile_upper[near_ob]
lum_val               = lum_val[near_ob]
lum_percentile_lower  = lum_percentile_lower[near_ob]
lum_percentile_upper  = lum_percentile_upper[near_ob]
gl                    = gl[near_ob]
gb                    = gb[near_ob]







fname='/home/danryb/Cygnus/data/GAIA/CygOB2/test.dat'
openw,unit,fname,/get_lun
printf,unit,'GAIA objects in Cyg OB2'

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

for i=0,ngaia-1 do begin
   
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
