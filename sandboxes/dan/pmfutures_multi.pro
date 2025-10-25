pro pmfutures_multi,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$               
              cygx=cygx,noco=noco,cp=cp,help=help,ps=ps
;+
; NAME: PMFUTURES_MULTI
;       
;        =========================================================
;        Syntax:pmfutures_multi,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;                         noco=noco,cygx=cygx,help=help,cp=cp,ps=ps
;        =========================================================
;
;   pmfutures_multi - plot where the stars with proper motions in Cyg OB2
;   ---------------    will be in the future for +/-3Myr, +/-2Myr, +/-1Myr
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              cygx - plot full Cyg X complex
;               bar - draw a 50 pc scale bar
;              noco - don't plot the CO
;                cp - use the method of Comeron and Pasquli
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
if Keyword_Set(help) then begin & get_help,'pmfutures_multi' & return & endif 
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
;
;
; Set up to make multiple plots
; ====================================================================
oldpmulti=!p.multi
oldpos=!p.position
olderase=!p.noerase
ptop1=[0.080,0.540,0.340,0.940]
ptop2=[0.385,0.540,0.645,0.940]
ptop3=[0.690,0.540,0.950,0.940]
pbot1=[0.080,0.100,0.340,0.500]
pbot2=[0.385,0.100,0.645,0.500]
pbot3=[0.690,0.100,0.950,0.500]
ppositions=[[ptop1],[ptop2],[ptop3],[pbot1],[pbot2],[pbot3]]
!p.multi=[0,3,2]
!p.noerase=1
;
;
;
;
if ~keyword_set(noco) then begin
; Read in the CO data
; ==================================================================
;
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
   vmin    = -10                ;km/s
   vmax    = 20                 ; kms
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
   xco=2.e20                         ; Value accepted in Heyer & Dame A&A paper
   Nh2=xco*ncfa                      ; N_H2 = X_CO * W_CO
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
endif
;
;
;
;
;
;
; Define some arrays for the later calculations
signs = [-1.,-1.,-1.,1.,1.,1.]
ages  = [ 3., 2., 1.,1.,2.,3.]
;
;
;
;
;
;
; Set plot ranges
if ~keyword_set(xmin) then xmin=79
if ~keyword_set(xmax) then xmax=81
if ~keyword_set(ymin) then ymin=0
if ~keyword_set(ymax) then ymax=2
;
if keyword_set(cygx) then begin
   xmin=72.875
   xmax=86.750
   ymin=-4
   ymax=5
endif
;
; Set the axis titles for the plots
xlab='Galactic Longitude'
ylab='Galactic Latitude'
;title=''
titles=['t = -3 Myr','t = -2 Myr','t = -1 Myr',$
        't = +1 Myr','t = +2 Myr','t = +3 Myr']
;
;
;
;
;
;
; Plot the positions of the stars in the past and future
; =========================================================================\
;
for n=0,5 do begin
;
; Get the plot position from the positions array   
   !p.position=ppositions[n*4:n*4+3]
;
;
; Plot the CO emission
; =========================================================================   
   if ~keyword_set(noco) then begin
      contour,Nh2,glco,gbco,levels=levels,xtitle=xlab,ytitle=ylab,$
              title=titles[n],/xstyle,/ystyle,charsize=2.5,charthick=2.5,$
              xthick=2.5,ythick=2.5,xrange=[xmax,xmin],yrange=[ymin,ymax],$
              /fill,/isotropic,c_colors=colors
;
      axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
           xtitle='',xthick=2.5,/xstyle,color=!white
      axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),$
           xtitle='',xthick=2.5,/xstyle,color=!white
      axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
           ytitle='',ythick=2.5,/ystyle,color=!white
      axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),$
           ytitle='',ythick=2.5,/ystyle,color=!white
   endif else begin
      x=findgen(1)
      y=findgen(1)
      plot,x,y,xtitle=xlab,ytitle=ylab,$
           title=titles[n],/xstyle,/ystyle,charsize=2.5,charthick=2.5,$
           xthick=2.5,ythick=2.5,xrange=[xmax,xmin],yrange=[ymin,ymax],$
           /isotropic
   endelse
;   
;
;
;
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
   symsize=1
   if keyword_set(cygx) then symsize=0.2
   syms,1,symsize,1
;

   if ~keyword_set(cp) then begin
      oplot,gl,gb,psym=8,color=!white
      oplot,gl_future,gb_future,psym=8,color=!red
   endif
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
   U = 7                        ; km/s
   V = 14                       ; km/s
   W = 7                        ; km/s
   A = 12.5                     ; km/s/kpc
   B = -12.5                    ; km/s/kpc
   D = 1.37                     ; kpc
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
   delta_mu_l_cosb = pmgl * cos(gb) + signs[n] * mu_l_cosb0
   delta_mu_b      = pmgb + signs[n] * mu_b0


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
   mas2kms  = 6.49445           ; calculated with vstats procedure
   kmsspeed = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * mas2kms ; km/s
;
; Calculate the angular speed and distance (radians)
   angspeed      = sqrt(delta_mu_l_cosb^2 + delta_mu_b^2) * $
                   mas2as * as2deg / !radeg ; rad/s
;
   dist_pc       = 1.37e+3             ; distance to Cyg OB2 in pc
   dist_trav_rad = angspeed * ages_yr  ; radial distance [rad] 
   dist_trav_pc  = dist_trav_rad* dist_pc ; distance travelled in pc



   ;print,avg(dist_trav_pc)/1.37e+3*!radeg
   ;print,avg(pmgl),avg(pmgb),avg(sqrt(pmgl^2+pmgb^2))
   print,avg(abs(theta))*!radeg
   print,avg(abs(delta_mu_l_cosb)),avg(abs(delta_mu_b))
   print,median(dist_trav_rad)*!radeg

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
;
   if keyword_set(cp) then begin
      oplot,gl,gb,psym=8,color=!white
      oplot,gl_future,gb_future,psym=8,color=!red
   endif


;
;
;
;
;   
; Draw a 50 pc scale bar
; ================================================================
;   
   dist=1.37e+03
   pcs = 50                     ; size of bar in pc
   theta=atan(pcs/dist)         ; angle in radians
   theta=theta*!radeg           ; angle in degrees
   oplotscale,85.5,-3.5,theta,'50 pc',charsize=1.5,charthick=3.0,thick=3.0,$
              color=!white
;
;
endfor

;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
!p.multi=oldpmulti
!p.position=oldpos
!p.noerase=olderase
;
return
end
