pro pmfutures,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$               
              co=co,ob=ob,past=past,age=age,bar=bar,$
              help=help,ps=ps
;+
; NAME: PMFUTURES
;       
;        =========================================================
;        Syntax:pmfutures,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                         co=co,ob=ob,age=age,bar=bar,help=help,ps=ps
;        =========================================================
;
;   pmfutures - plot where the stars with proper motions in Cyg OB2
;   ----------    will be in the future
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;                co - draw CO contours
;                ob - only plot the ob stars
;               age - time elapsed (in Myr)
;               bar - draw a 50 pc scale bar  
;              help - gives this help  
;                ps - creates .ps file 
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
if Keyword_Set(help) then begin & get_help,'pmfutures' & return & endif 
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
; Set plot ranges
if ~keyword_set(xmin) then xmin=79
if ~keyword_set(xmax) then xmax=81
if ~keyword_set(ymin) then ymin=0
if ~keyword_set(ymax) then ymax=2
;
;
;
; Plot the CO emission if asked
; ==================================================================
;
if keyword_set(co) then begin
;
; Read in CfA 1.2m data
   infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
   mini=mrdfits(infile,0,hdr,status=status,/silent)
;
   v0    = -1.128982E+02
   dv    = 6.501820E-01
   vlsr  = findgen(256)
   vlsr  = vlsr*dv + v0
   glco0 =  8.700000E+01
   dlco  = -1.250000E-01
   glco  = findgen(121)
   glco  = glco*dlco + glco0
   gbco0 = -4.000000
   dbco  = +1.250000E-01
   gbco  = findgen(73)
   gbco  = gbco*dbco + gbco0
;
; Extract velocities
   viminco = 0
   vimaxco = 255
   vmin    = -10  ;km/s
   vmax    = 20   ; kms
   viminco=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
   vimaxco=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
;
   bzero  = 5.839462E+00
   bscale = 2.109709E-04
;
;
   nl=121
   nb=73
;
;
   ncfa=make_array(nl,nb)
   for i=0,nl-1 do begin
      for j =0,nb-1 do begin
         x=mini[*,i,j]                ; grab velocities
         idx=where(x eq -32768, count) ; identify invalid values
         spect=float(x)*bscale+bzero   ; convert to km/s
         if count ne 0 then spect[idx]=0 ; set invalid values to 0 
         spect=spect[viminco:vimaxco]    ; select desired velocity range
         sumspect=total(spect)           ; integrate
         wco=sumspect*dv
         ncfa[i,j]=wco
      endfor
   endfor
;
   xco=2.e20     ; Value accepted in Heyer & Dame A&A paper
   Nh2=xco*ncfa  ; N_H2 = X_CO * W_CO
   z=where(Nh2 lt 0.000) & Nh2[z]=0.000 ; fix zeroes
;
; Plot the contour   
   mn=min(Nh2[where(Nh2 gt 0)]) & mx=max(Nh2)
;
   lines=100.
   spacing=(mx-mn)/(lines-3.)
   levels=(mn-spacing)+findgen(lines)*spacing
   colors=findgen(lines)*2.45
;
   if keyword_set(hi) then begin
      mn=min(Nh2[where(Nh2 gt 0)])
      mx=max(Nh2[where(Nh2 le 0.99*max(Nh2))])
      lines=55.
      spacing=(mx-mn)/(lines-3.)
      levels=(mn-spacing)+findgen(lines)*spacing
      colors=findgen(lines)*4
   endif
;
;
;
   xlab='Galactic Longitude'
   ylab='Galactic Latitude'
   title=''
;
;  
   contour,Nh2,glco,gbco,levels=levels,xtitle=xlab,ytitle=ylab,$
           title=title,/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,$
           ythick=2.5,xrange=[xmax,xmin],yrange=[ymin,ymax],/fill,/isotropic,$
           c_colors=colors
;
   axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
        xtitle='',xthick=2.5,/xstyle,color=!white
   axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
        xtitle='',xthick=2.5,/xstyle,color=!white
   axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
        ytitle='',ythick=2.5,/ystyle,color=!white
   axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
        ytitle='',ythick=2.5,/ystyle,color=!white
;   
endif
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
;
; Set the pm in the reverse direction for the past
if keyword_set(past) then begin
   pmra  = -1 * pmra
   pmdec = -1 * pmdec
endif
;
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
; Determine which of the stars are OB stars and which aren't
obstars    = where(mt91 gt 0)
notobstars = where(mt91 lt 0)
;
;
; Determine the motions of the stars
; ===========================================================================
;
if ~keyword_set(arrows) then begin
; Set the ages of the stars in seconds
   sec2yr           = 31557600.
   ages_yr          = (fltarr(nstars)+1)*1.0e+6 ; in years
   ages_yr[obstars] = obage[obstars]*1.0e+6
   if keyword_set(age) then $
      ages_yr[notobstars]  = ages_yr[notobstars] * age
   ages_s           = ages_yr*sec2yr     ; in seconds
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
   gl_notob = gl_future[notobstars]
   gb_notob = gb_future[notobstars]
   gl_ob    = gl_future[obstars]
   gb_ob    = gb_future[obstars]
;
   syms,1,1,1
;
   if ~keyword_set(co) then $
      plot,gl,gb,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],$
           /isotropic,color=!white
   if keyword_set(co) then $
      oplot,gl,gb,psym=8,color=!white
   if ~keyword_set(ob) then $
      oplot,gl_notob,gb_notob,psym=8,color=!red
   oplot,gl_ob,gb_ob,psym=8,color=!red
;
;    
;
;  
;
;   
; Determine the motion of the stars using ras and decs
; =============================================================
;
; First, calculate the change in latitude
   ddec = pmdec * mas2as * as2deg * ages_yr
; Now calculate and store the future latitudes
   dec_future = dec + ddec
;
;
; Now do some fancy calcualations to find the future gls
;
; Calculate the speed in km/s (for later use)
   mas2kms  = 6.49445                      ; calculated with vstats procedure
   kmsspeed = sqrt(pmra^2 + pmdec^2) * mas2kms ; km/s
;
; Calculate the angular speed and distance (radians)
   angspeed      = sqrt(pmra^2 + pmdec^2) * mas2as * as2deg / !radeg ; rad/s
;
   dist_pc       = 1.37e+3             ; distance to Cyg OB2 in pc
   dist_trav_rad = angspeed * ages_yr  ; radial distance [rad] 
   dist_trav_pc  = dist_trav_rad* dist_pc ; distance travelled in pc
;
;
; Put everything in radians
   ra=ra*15
   dec         = dec/!radeg
   dec_future  = dec_future/!radeg
   ra          = ra/!radeg
;
; Now calculate the change in gl
   dra        = acos((cos(dist_trav_rad)-sin(dec)*sin(dec_future))/$
                    (cos(dec)*cos(dec_future)))
   ra_future = ra + dra * pmra/(abs(pmra))
;
; Convert back to degrees
   dec        = dec*!radeg
   dec_future = dec_future*!radeg
   ra         = ra*!radeg
   ra_future  = ra_future*!radeg
;
; Take care of NaN values
   nans = where(~finite(ra_future))
   ra_future[nans]=ra[nans]
   ra=ra/15.
   ra_future=ra_future/15.
;
   glactc,ra_future,dec_future,2000,gl_future,gb_future,1
;
;
   syms,6,1,1
;
;
   gl_notob = gl_future[notobstars]
   gb_notob = gb_future[notobstars]
   gl_ob    = gl_future[obstars]
   gb_ob    = gb_future[obstars]
;
;   if ~keyword_set(ob) then $
;      oplot,gl_notob,gb_notob,psym=8,color=!green
;   oplot,gl_ob,gb_ob,psym=8,color=!green
;
;
;
;
;
;
; Determine the motions by imitating Comeron & Pasquali (2007)
; =============================================================
;
; First define (U, V, W) , the Oort constants A and B, and distance D 
   U = 7.      ; km/s
   V = 14.     ; km/s
   W = 7.      ; km/s
   A = 12.5    ; km/s/kpc
   B = -12.5   ; km/s/kpc
   D = 1.37    ; kpc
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
   if ~keyword_set(past) then begin
      delta_mu_l_cosb = pmgl * cos(gb) - mu_l_cosb0
      delta_mu_b      = pmgb - mu_b0
   endif else begin
      delta_mu_l_cosb = pmgl * cos(gb) + mu_l_cosb0
      delta_mu_b      = pmgb + mu_b0
   endelse         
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
   mas2kms  = 6.49445                      ; calculated with vstats procedure
   kmsspeed = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * mas2kms ; km/s
;
; Calculate the angular speed and distance (radians)
   angspeed      = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * $
                   mas2as * as2deg / !radeg ; rad/s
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
   gl_future = gl + dl * delta_mu_l_cosb/abs(delta_mu_l_cosb)
;
; Convert back to degrees
   gb        = gb*!radeg
   gb_future = gb_future*!radeg
   gl        = gl*!radeg
   gl_future = gl_future*!radeg
;
;
   syms,1,1,1
;
   gl_notob = gl_future[notobstars]
   gb_notob = gb_future[notobstars]
   gl_ob    = gl_future[obstars]
   gb_ob    = gb_future[obstars]
;
   if ~keyword_set(ob) then $
      oplot,gl_notob,gb_notob,psym=8,color=!magenta
   oplot,gl_ob,gb_ob,psym=8,color=!magenta
;   
endif                 
;
;
; Draw the proper motion vectors
; ====================================================================
if keyword_set(arrows) then begin
;
; Make the length of the vector components proportional to the pm
   proportion = 0.03
   dl         = pmgl * proportion
   db         = pmgb * proportion
;
; Now create the arrowhead coordinates using these lenghts
   arrow_gl = gl + dl
   arrow_gb = gb + db
;
; Draw the arrows from the current (gl,gb) positions
   syms,1,1,1
   plot,gl,gb,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic
   arrow,gl,gb,arrow_gl,arrow_gb,/data


   erase
   plot,ra*15,dec,psym=8,/isotropic,/xstyle,/ystyle
   arrowra=ra*15+proportion*pmra
   arrowdec=dec+proportion*pmdec
   arrow,ra*15,dec,arrowra,arrowdec,/data
endif
;
;
;
;
; Draw a 50 pc scale bar if asked
if keyword_set(bar) then begin
   dist=1.37e+03
   pcs = 50  ; size of bar in pc
   theta=atan(pcs/dist) ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,85.5,-3.5,theta,'50 pc',charsize=1.5,charthick=3.0,thick=3.0,$
              color=!white
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
