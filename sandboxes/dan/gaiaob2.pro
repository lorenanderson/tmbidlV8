pro gaiaob2,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
            inob2=inob2,stars=stars,hist=hist,stats=stats,$
            remove=remove,write=write,help=help,ps=ps
;+
; NAME: GAIAOB2             
;       
;        ============================================================
;        Syntax:gaiaob2,xmax=xmax,xmin=xmin,ymax=ymax,ymin=ymin,$
;                       inob2=inob2,hist=hist,help=help,ps=ps
;        ============================================================
;
;   gaiaob2  - Read in and analyze GAIA data for Cyg X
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
;             write - write data to file for read_table  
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
   phot_g_mean_mag       = phot_g_mean_mag[in_CygOB2]
   bp_rp                 = bp_rp[in_CygOB2]                
   bp_g                  = bp_g[in_CygOB2]
   g_rp                  = g_rp[in_CygOB2]          
   radial_velocity       = radial_velocity[in_CygOB2]
   radial_velocity_error = radial_velocity_error[in_CygOB2]
   teff_val              = teff_val[in_CygOB2]
   teff_percentile_lower = teff_percentile_lower[in_CygOB2]
   teff_percentile_upper = teff_percentile_upper[in_CygOB2]
   lum_val               = lum_val[in_CygOB2]
   lum_percentile_lower  = lum_percentile_lower[in_CygOB2]
   lum_percentile_upper  = lum_percentile_upper[in_CygOB2]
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
;
;
if keyword_set(write) then begin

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
   
   for i=0,nob2-1 do begin
   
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
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
