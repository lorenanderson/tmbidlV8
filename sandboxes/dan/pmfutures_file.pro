pro pmfutures_file,com=com,help=help
;+
; NAME: PMFUTURES_FILE
;       
;        =========================================================
;        Syntax:pmfutures_file,com=com,help=help
;        =========================================================
;
;   pmfutures_file - print data about proper motions to a file
;   -------------- 
;
;
;   KEYWORDS:   com - use Comeron's method
;              help - gives this help  
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'pmfutures_file' & return & endif 
;
;
;
;
;
; Read in the data for all of the stars
; ======================================================================
;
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
;
;
signs = [-1.,-1.,-1.,1.,1.,1.]
ages  = [ 3., 2., 1.,1.,2.,3.]
;
distance_ob = fltarr(nstars) - 999
dist3Myr    = fltarr(nstars) - 999
dist2Myr     = fltarr(nstars) - 999
dist1Myr    = fltarr(nstars) - 999
distn1Myr   = fltarr(nstars) - 999
distn2Myr   = fltarr(nstars) - 999
distn3Myr   = fltarr(nstars) - 999
gl3Myr      = fltarr(nstars) - 999
gl2Myr       = fltarr(nstars) - 999
gl1Myr      = fltarr(nstars) - 999
gln1Myr     = fltarr(nstars) - 999
gln2Myr     = fltarr(nstars) - 999
gln3Myr     = fltarr(nstars) - 999
gb3Myr      = fltarr(nstars) - 999
gb2Myr       = fltarr(nstars) - 999
gb1Myr      = fltarr(nstars) - 999
gbn1Myr     = fltarr(nstars) - 999
gbn2Myr     = fltarr(nstars) - 999
gbn3Myr     = fltarr(nstars) - 999
gl3Myr_2    = fltarr(nstars) - 999
gl2Myr_2     = fltarr(nstars) - 999
gl1Myr_2    = fltarr(nstars) - 999
gln1Myr_2   = fltarr(nstars) - 999
gln2Myr_2   = fltarr(nstars) - 999
gln3Myr_2   = fltarr(nstars) - 999
gb3Myr_2    = fltarr(nstars) - 999
gb2Myr_2     = fltarr(nstars) - 999
gb1Myr_2    = fltarr(nstars) - 999
gbn1Myr_2   = fltarr(nstars) - 999
gbn2Myr_2   = fltarr(nstars) - 999
gbn3Myr_2   = fltarr(nstars) - 999
;
;
;
;
;
;
; Now cycle through +/- 3Myr
;
for n=0,5 do begin
;
;
;
; Read in and plot the data for all of the stars 
; ======================================================================
;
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
;
; Set up arrays to store gl,gb,pmgl,pmgb
   gl=fltarr(nstars)
   gb=fltarr(nstars)
   pmgl=fltarr(nstars)
   pmgb=fltarr(nstars)
;
; Set the pm in the reverse direction for the past
   pmra  = pmra  * signs[n]
   pmdec = pmdec * signs[n]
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
;
; Create arrays to keep the sign of the pms
   pmgl_sign = pmgl/abs(pmgl)
   pmgb_sign = pmgb/abs(pmgb)
;
;
; Determine the motions of the stars
; ===========================================================================
;
; Set the ages of the stars in seconds
   sec2yr      = 31557600.
   ages_yr     = (fltarr(nstars)+1)*1.0e+6 * ages[n] ; in years
   ages_s      = ages_yr*sec2yr ; in seconds
;
;
   mas2as = 1.0e-3
   as2deg = 1./3600.
;
; First, calculate the change in latitude
   db = pmgb * mas2as * as2deg * ages_yr
; Now calculate and store the future latitudes
   gb_future = gb + db 
;
;
; Now do some fancy calcualations to find the future gls
;
; Calculate the speed in km/s (for later use)
   mas2kms  = 6.49445                      ; calculated with vstats procedure
   kmsspeed = sqrt(pmgl^2 + pmgb^2) * mas2kms ; km/s
;
; Calculate the angular speed and distance (radians)
   angspeed      = sqrt(pmgl^2 + pmgb^2) * mas2as * as2deg / !radeg ; rad/s
;
   dist_pc       = 1.37e+3             ; distance to Cyg OB2 in pc
   dist_trav_rad = angspeed * ages_yr  ; radial distance [rad] 
   dist_trav_pc  = dist_trav_rad* dist_pc ; distance travelled in pc
;
;
; Put everything in radians
   gb        = gb/!radeg
   gb_future = gb_future/!radeg
   gl        = gl/!radeg
;
; Now calculate the change in gl
   dl        = acos((cos(dist_trav_rad)-sin(gb)*sin(gb_future))/$
                    (cos(gb)*cos(gb_future)))
   gl_future = gl + dl * pmgl_sign
;
; Convert back to degrees
   gb        = gb*!radeg
   gb_future = gb_future*!radeg
   gl        = gl*!radeg
   gl_future = gl_future*!radeg
;
; Take care of NaN values
   nans = where(~finite(gl_future))
   gl_future[nans]=gl[nans]
   
;
;
      case n of
      0: begin
         gl3Myr   = gl_future
         gb3Myr   = gb_future
         dist3Myr = dist_trav_pc
      end
      1: begin
         gl2Myr   = gl_future
         gb2Myr   = gb_future
         dist2Myr = dist_trav_pc
      end
      2: begin
         gl1Myr   = gl_future
         gb1Myr   = gb_future
         dist1Myr = dist_trav_pc
      end
      3: begin
         gln1Myr   = gl_future
         gbn1Myr   = gb_future
         distn1Myr = dist_trav_pc
      end
      4: begin
         gln2Myr   = gl_future
         gbn2Myr   = gb_future
         distn2Myr = dist_trav_pc
      end
      5: begin
         gln3Myr   = gl_future
         gbn3Myr   = gb_future
         distn3Myr = dist_trav_pc
      end
   endcase
;
;    
;
;
;
;
      if keyword_set(com) then begin
; Determine the motions by imitating Comeron & Pasquali (2007)
; =============================================================
;
; First define (U, V, W) , the Oort constants A and B, and distance D 
         U = 7                  ; km/s
         V = 14                 ; km/s
         W = 7                  ; km/s
         A = 12.5               ; km/s/kpc
         B = -12.5              ; km/s/kpc
         D = 1.37               ; kpc
;
; Convert gl and gb into radians
         gl = gl/!radeg
         gb = gb/!radeg
;
; Now determine the value of mu_l_cosb0 and mu_b0
         mu_l_cosb0 = 0.211 * (A * cos(2 * gl) * cos(gb) $
                               + B * cos(gb) + $
                               (U/D) * sin(gl) - $
                               (V/D) * cos(gl))
         mu_b0      = 0.211 * (-1. * A * sin(2 * gl) * sin(gb) * cos(gb) + $
                               (U/D) * cos(gl) * sin(gb) + $
                               (V/D) * sin(gl) * sin(gb) - $
                               (W/D) * cos(gb))
;
; Find the proper motion wrt the ISM   
         delta_mu_l_cosb = pmgl * cos(gb) - mu_l_cosb0
         delta_mu_b      = pmgb - mu_b0
;
; Put gl and gb back into degrees (for the meantime)
         gl = gl * !radeg
         gb = gb * !radeg
;
; Calculate the angular distance theta in radians 
         theta = atan(delta_mu_l_cosb / delta_mu_b)
;
;
; First, calculate the change in latitude
         db = delta_mu_b * mas2as * as2deg * ages_yr
; Now calculate and store the future latitudes
         gb_future = gb + db
;
;
; Now do some fancy calcualations to find the future gls
;
; Calculate the speed in km/s (for later use)
         mas2kms  = 6.49445     ; calculated with vstats procedure
         kmsspeed = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * mas2kms ; km/s
;
; Calculate the angular speed and distance (radians)
         angspeed      = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * $
                         mas2as * as2deg / !radeg ; rad/s
;
         dist_pc       = 1.37e+3          ; distance to Cyg OB2 in pc
         dist_trav_rad = angspeed * ages_yr ; radial distance [rad] 
         dist_trav_pc  = dist_trav_rad* dist_pc ; distance travelled in pc
;
;
; Put everything in radians
         gb        = gb/!radeg
         gb_future = gb_future/!radeg
         gl        = gl/!radeg
;
; Now calculate the change in gl
         dl        = acos((cos(dist_trav_rad)-sin(gb)*sin(gb_future))/$
                          (cos(gb)*cos(gb_future)))
         gl_future = gl + dl * delta_mu_l_cosb/abs(delta_mu_l_cosb)
;
; Convert back to degrees
         gb        = gb*!radeg
         gb_future = gb_future*!radeg
         gl        = gl*!radeg
         gl_future = gl_future*!radeg
;
         case n of
            0: begin
               gl3Myr_2   = gl_future
               gb3Myr_2   = gb_future
            end
            1: begin
               gl2Myr_2   = gl_future
               gb2Myr_2   = gb_future
            end
            2: begin
               gl1Myr_2   = gl_future
               gb1Myr_2   = gb_future
            end
            3: begin
               gln1Myr_2   = gl_future
               gbn1Myr_2   = gb_future
            end
            4: begin
               gln2Myr_2   = gl_future
               gbn2Myr_2   = gb_future
            end
            5: begin
               gln3Myr_2   = gl_future
               gbn3Myr_2   = gb_future
            end
         endcase
      endif
      
;
;
;
;
;
;
;
;
;          
endfor
;
;
;
;
;
;
; Open up file to write to
fname='/home/danryb/Cygnus/data/ProperMotions/allpmdata.dat'
openw,unit,fname,/get_lun
printf,unit,'Proper Motions from Wright et al. (2016) DANCe Survey'
headfmt='(a5,1x,a3,1x,a6,1x,a3,1x,a3,1x,a3,1x,a4,1x,a4,1x,a4,1x,a4,1x,a5,1x,a6,1x,a7,1x,a3,1x,a4,1x,a4,1x,a6,1x,a6,1x,a6,1x,a7,1x,a7,1x,a7,1x,a7,1x,a7,1x,a7,1x,a8,1x,a8,1x,a8,1x,a7,1x,a7,1x,a7,1x,a8,1x,a8,1x,a8,1x,a8,1x,a8,1x,a8,1x,a9,1x,a9,1x,a9,1x,a8,1x,a8,1x,a8,1x,a9,1x,a9,1x,a9)'
printf,unit,'DANCe','idx','idmt91','rah','ram','ras','decd','decm','decs',$
       'pmra','pmdec','e_pmra','e_pmdec','age','mass','d_OB',$
       'd_3Myr','d_2Myr','d_1Myr','d_n1Myr','d_n2Myr','d_n3Myr',$
       'gl_3Myr','gl_2Myr','gl_1Myr','gl_n1Myr','gl_n2Myr','gl_n3Myr',$
       'gb_3Myr','gb_2Myr','gb_1Myr','gb_n1Myr','gb_n2Myr','gb_n3Myr',$
       'gl_3MyrC','gl_2MyrC','gl_1MyrC','gl_n1MyrC','gl_n2MyrC','gl_n3MyrC',$
       'gb_3MyrC','gb_2MyrC','gb_1MyrC','gb_n1MyrC','gb_n2MyrC','gb_n3MyrC',$
       format=headfmt
;
unitsfmt='(a2,4x,a6,2x,a6,1x,a2,1x,a3,1x,a3,2x,a3,2x,a3,2x,a3,1x,a6,1x,a6,1x,a6,1x,a6,1x,a3,1x,a4,1x,a2,1x,a2,1x,a2,1x,a2,1x,a2,1x,a2,1x,a2,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3,1x,a3)'
printf,unit,'ID','number','number','hr','min','sec','deg','min','sec',$
       'mas/yr','mas/yr','mas/yr','mas/yr','Myr','MSun','pc','pc','pc','pc',$
       'pc','pc','pc','deg','deg','deg','deg','deg','deg','deg','deg','deg',$
       'deg','deg','deg','deg','deg','deg','deg','deg','deg',$
       'deg','deg','deg','deg','deg','deg',$
       format=unitsfmt
;
;
;
;
;
;
;
for n=0,nstars-1 do begin
   
fmt='(a19,1x,i4,1x,i4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f12.7,1x,f12.7,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f9.4,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7,1x,f12.7)'

;
   printf,unit,dance_id[n],dance_idx[n],mt91[n],$
         rah[n],ram[n],ras[n],decd[n],decm[n],decs[n],$
         pmra[n],pmdec[n],e_pmra[n],e_pmdec[n],$
         obage[n],mass[n],distance_ob[n],$
         dist3Myr[n],dist2Myr[n],dist1Myr[n],$
         distn1Myr[n],distn2Myr[n],distn3Myr[n],$
         gl3Myr[n],gl2Myr[n],gl1Myr[n],$
         gln1Myr[n],gln2Myr[n],gln3Myr[n],$
         gb3Myr[n],gb2Myr[n],gb1Myr[n],$
         gbn1Myr[n],gbn2Myr[n],gbn3Myr[n],$   
         gl3Myr_2[n],gl2Myr[n],gl1Myr_2[n],$
         gln1Myr_2[n],gln2Myr_2[n],gln3Myr_2[n],$
         gb3Myr_2[n],gb2Myr[n],gb1Myr_2[n],$
         gbn1Myr_2[n],gbn2Myr_2[n],gbn3Myr_2[n],$
         format=fmt
endfor
;          
;          
;
free_lun,unit
;
;   
;
;
return
end
