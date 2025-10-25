pro rrltrans,help=help,spect=spect,vel=vel,dv=dv,$
             dx=dx,ps=ps,noplot=noplot,$
             clouds=clouds,noclouds=noclouds,$
             lgal=lgal,curve=curve,rmax=rmax,$
             gclouds=gclouds,$
             model=model,expdisk=expdisk,dispgrad=dispgrad,smodel=smodel,$
             err=err,verbose=verbose,cont=cont,$
             sumtau=sumtau,annotate=annotate, $
             vmin=vmin,vmax=vmax,ymin=ymin,ymax=ymax,yscale=yscale
;+
; NAME:
;       RRLTRANS
;
;            =====================================================
;            Syntax: rrltrans,help=help,spect=spect,vel=vel,$
;                             dv=dv,dx=dx,ps=ps,noplot=noplot,$
;                             clouds=clouds,noclouds=noclouds,$
;                             lgal=lgal,curve=curve,rmax=rmax,$
;                             gclouds=gclouds,$
;                             model=model,expdisk=expdisk,$
;                             dispgrad=dispgrad,smodel=smodel,$
;                             err=err,verbose=verbose,cont=cont,$
;                             sumtau=sumtau,annotate=annotate,$
;                             vmin=vmin,vmax=vmax,ymin=ymin,$
;                             ymax=ymax,yscale=yscale
;            =====================================================
;
;             HI radtrans.pro modified by DSB for RRLs
;
;   rrltrans  procedure to calculate synthetic HI spectra 
;   --------  radiative transfer in optically thin limit   
;             based on "pennsyl.pl1" from 1972 by tmb
;             for modelling Galactic HI 
;             
;             part of Synthetic HI Radiative Transfer Modelling Package:
;                 synthlv.pro, radtrans.pro, los.pro, vlos.pro, makegclouds.pro,
;                 pspiral.pro
;
;   INPUTS:   some keywords are required for things to work right...
;
;   KEYWORDS:
;             HELP     = display syntax and documentation
;             SPECT    = where the spectrum goes (ie, the y values)
;             VEL      = where the velocities go (ie, the x values)
;             DV       = velocity resolution of the spectrum [default=0.25 km/s]
;             DX       = line-of-sight step size [kpc] (smaller = better but longer run-time)
;                        - Default is 0.001 kpc aka 1 pc !
;             PS       = plot everything to ps
;             ANNOTATE = annotate this text on to the spectrum plot
;             NOPLOT   = do not make plots (used with synthlv.pro)
;
;             CLOUDS   = can be used to pass in line-of-sight cloud info
;                        *IF EMPTY* it is filled with array of cloud structures 
;                        {cloud,d:0.d,vel:0.d,size:0.d,den:0.d,temp:0.d,sigma:0.d}
;             CONT     = create a background continuum at this temperature [K]
;             SUMTAU   = the total optical depth at different velocities
;             NOCLOUDS = do not make any clouds (when only want spiral)
;
;             LGAL     = make galactic clouds via makegclouds.pro and use
;                        this galactic longitude (degrees) for line of sight
;             CURVE    = assign velocity based on rotation curve (ignores any passed velocity)
;                         value   curve
;                           0       Brandt/Burton - Default
;                           1       Clemens
;                           2       McClure-Griffiths - only valid for 3 < d < 8 kpc
;             RMAX     = maximum line-of-sight or galactocentric distance to be used in plot [kpc]
;                        default is 18 kpc
;
;             GCLOUDS  = can be used to pass in galactic cloud info
;                        *IF EMPTY* it is filled with array of gcloud structures 
;                        {gcloud,x:0.d,y:0.d,size:0.d,den:0.d,temp:0.d,sigma:0.d}
;
;             MODEL    = for single, homogeneous galaxy parameters
;                        creates a single cloud and overwrites CLOUDS
;                        or GCLOUDS
;                                  [spin_temp,density,dispersion]
;                        defaults: [110,      0.4,    5.        ]
;             EXPDISK  = use an exponential disk with density at Ro = model density
;             DISPGRAD = use gradient in disk disp with disp at and beyond Ro = model disp
;             SMODEL   = for overlay spiral galaxy model. Creates a
;                        spiral galaxy with parameters:
;                                  [spin_temp,density,dispersion,narms,r0,   theta0,pitch,nturns]
;                        defaults: [40,       1.0,    5.,        2.,   2.52, 0.,    12.,  1.35  ]          
;
;             ERR      = for synthlv.pro error handling
;
;           VMIN/VMAX  = for adjusting LSR velocity axis. defaults -150 and +150 km/s
;           YMIN/YMAX  = for adjusting Y-axis of the V_lsr vs D_sun (defaults -50,+150 km/s)
;           YSCALE     = gets YMIN/YMAX from the data and sets ymin=ymin-10. and ymax=ymax+10.
;
;
;-
; MODIFICATION HISTORY:
;
; V6.1  tmb 16apr2011
;       tvw 27mar2012 to 23jan2013
;                     - modified in to final version.
;       tvw 25mar2013 - fixed velocity=0 problem not displaying correct
;                       spectrum
;                     - added y-axis buffer to make spectrum look nicer
;       tvw 28mar2013 - added VERBOSE, CONT, SUMTAU
;       tvw 11apr2013 - added EXPDISK
;       tvw 29apr2013 - removed recalculation of dx. dx is given by los.pro
;       tmb  3may2013 - HI spectrum now in TMBIDL graphics screen        
;                       added VMIN,VMAX keywords to make LSR velocity axis flexible 
;                       added DV keyword to set velocity resolution of spectrum
; V8.1  tmb/sji 25jun2021 - changed default los step dx to 1 pc 
;       dsb 05apr2023 - Model RRLs instead of HI
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'radtrans' & return &  endif
;
if ~keyword_set(lgal) then lgal=0.d ; 
;
; handle errors
err=0
;
; Currently we assume the models are for bgal = 0 degrees
;
bgal=0.d
;
;
;los,clouds=clouds,lgal=lgal,curve=curve,rmax=rmax,dx=dx,ps=ps,$
;    homog=homog,isoth=isoth,disp=disp,err=err,gal=gal,noplot=noplot,$
;    spiral=spiral,sparams=sparams
;
;if keyword_set(gclouds) then print,"Found gclouds in radtrans"
;
if keyword_set(verbose) then print,"Setting up clouds..."
los,dx=dx,ps=ps,noplot=noplot,$
    clouds=clouds,noclouds=noclouds,$
    lgal=lgal,curve=curve,rmax=rmax,$
    gclouds=gclouds,$
    model=model,expdisk=expdisk,dispgrad=dispgrad,smodel=smodel,$
    err=err,yscale=yscale
;
if err then return
;
common lineofsight,dlos,vlos,denlos,tlos,siglos,intensity
npoints=n_elements(dlos)
;print,dlos
;print,vlos
;print,denlos
;
;dx=(max(dlos)-min(dlos))/npoints ; get dlos point width in kpc
;
if ~Keyword_Set(vmax) then vmax=+150.d
if ~Keyword_Set(vmin) then vmin=-150.d
if ~Keyword_Set(dv)   then dv  =0.25d 
n_vel=(double(vmax)-double(vmin))/double(dv)
vel=dindgen(n_vel)*double(dv) + double(vmin) ; velocities to plot
spect=dblarr(n_vel)  ; intensity vs. velocity
;
sumtau=dblarr(n_vel)    ; sum of optical depth at each velocity
tau = 0.d               ; running tau
;
if keyword_set(verbose) then print,"Evaluating equations of radiative transfer..."
for i=0,npoints-1 do begin             ; start at farthest distance and come in
;
    dsun=dlos[i]
    rgal,lgal,dsun,rgal,/no     ; calculate rgal [kpc] for this lgal and dsun[kpc]
                                ; here is where we fetch density from n vs Rgal model
    peak=0.35d                   ; density scaling factor at KDE peak
;    peak=0.30d                   ; density scaling factor at KDE peak 
    density,rgal,density,nemax=peak,/no  ; input rgal return density
    den=density
;    if (dlos[i] le 1.5) or (dlos[i] ge 14.5) then den=0.d
;    if (dlos[i] le 1.0) or (dlos[i] ge 15.0) then den=0.d
;     if (dlos[i] le 0.5) or (dlos[i] ge 11.5) then den=0.d
     if (dlos[i] le 1.5) or (dlos[i] ge 10.5) then den=0.d
;   den=denlos[i]
    denlos[i]=den
;    temperature,rgal,te         ; input rgal return electron temp
;    temp=te
    temp=tlos[i]
;    tlos[i]=temp  
    slabV=vlos[i]
;    sigma=siglos[i]
;    sigma=10.6                  ; corresponds to FWHM=25.0
;    sigma=8.5                   ; corresponds to FWHM=20.0
    sigma=7.5                   ; corresponds to FWHM=17.7 from Gaussian fit
;
    if (~den || ~temp || ~sigma) then continue
    ;
    ;print,den,temp,slabV,sigma
    ;
    for j=0,n_vel-1 do begin               ; calculate the velocity spectrum
        ; Model RRL: see Condon & Ransom (2016)
        ;                Balser et al. (2021, ApJ, 921, 176)    
        ;
        ; N.B.,  den --> electron density (cm-3)
        ;        temp --> electron temperature (K)
        ;        sigma --> FWHM/2.35 (km/s)
        ;
        ; ---------------------------------------------
        ; NEBULA Model Test: S206 for H91alpha with GBT
        ;                    Single-component HM LTE
        ;   Rsun = 3.3kpc
        ;   Diameter = 6pc
        ;   Te = 9000 K
        ;   ne = 120 cm-3
        ;
        ;   ---> NEBULA:   TA = 207mK; FWHM=29.0 km/s
        ;                  TB = 214mK
        ;   ---> radtrans: TB = 362mK; FWHM=29.0 km/s
        ; 
        ; RRL parameters (3He)
        ;rrl_n = 91.0
        ;rrl_freq = 8584.82d6
        ; -----------------------------------------------
        ; RRL parameters (GDIGS)
        rrl_n = 109.0
        rrl_freq = 5008.92d6
        ; constants from astropy (cgs)
        c_c = 2.99792458d+10
        c_h = 6.62607015d-27
        c_k = 1.380649d-16
        c_e = 4.803204d-10
        c_me = 9.1093837d-28
        ; ratio of statistical weights
        gratio = (rrl_n+1.0)^2/rrl_n^2
        ;  Saha equation, assuming exp(ionization_potential/kT) ~ 1.0
        Nn = rrl_n^2*den^2
        Nn *= (c_h^2/(2.0*!pi*c_me*c_k*temp))^(1.5)
        ; spontaneous emission rate
        An = 64.0*!pi^6*c_me*c_e^10/(3.0*c_c^3*c_h^6*rrl_n^5)
        ; line profile: assume Gaussian (convert sigma from km/s to Hz)
        sigma_hz = (sigma/(c_c/1d5))*rrl_freq
        line_profile = (1/(sigma_hz*sqrt(2*!pi)))*exp(-0.5d*((vel[j]-slabV)/sigma)^2.d)
        ; RRL absorption coefficient
        rrlabscoeff = c_c^2/(8.0*!pi*rrl_freq^2) * gratio*Nn*An*line_profile
        rrlabscoeff *= (1.0-exp(-c_h*rrl_freq/(c_k*temp)))
        ; Radiative transfer (convert cm to kpc)
        tau=rrlabscoeff*3.086d18*1.d3*dx
        spect[j]=spect[j]+temp*(1.0d - exp(-tau))*exp(-sumtau[j])
        sumtau[j]=tau+sumtau[j] ; sumtau is total optical depth for j-th slab
        ;
        ;  HI Code  (used ";dsb" to comment out original code)
        ;
        ;kon=den*33.52d/temp/sigma
        ;
        ; equation for HI: 
        ; Column Density [cm-2] = den[cm -3] * dx[kpc] * 3.09d21[cm/kpc] = 
        ; = 3.18d18 * temp[K] * tau * dispersion[km/s]
        ;
        ;dsb tau=exp(-0.5d*((vel[j]-slabV)/sigma)^2.d)
        ;dsb tau=tau*den*dx*972.d/temp/sigma
        ;tau=kon*(dx/0.05d) ; Burton's tau is for 50pc slab
        ;                   ; tau is optical depth for k-th slab
        ;dsb spect[j]=spect[j]+temp*(1.0d - exp(-tau))*exp(-sumtau[j])
        ;
        ;dsb sumtau[j]=tau+sumtau[j] ; sumtau is total optical depth for j-th slab
        ;if j eq n_vel/2. then begin
        ;   print,tau,sumtau[j],spect[j]
        ;endif
    endfor
endfor
if keyword_set(cont) then begin
   spect=spect+cont*exp(-sumtau)
endif
;
; Plot the spectrum, putting it in the TMBIDL !line_win graphics window
;
if keyword_set(verbose) then print,"Plotting spectrum..."
;       now make the plot
if ~keyword_set(noplot) then begin
   if ~keyword_set(ps) then begin
      device,window_state=win_state
      if win_state[21] eq 1 then wset,21 else window,21,title="Spectrum",xsize=600,ysize=400
   endif else printon,'spectrum'
   ;
   xtitle='LSR Velocity '+textoidl('[km s^{-1}]')
   ytitle='Brightness Temperature [K]' 
   ;
   xrange=[vmin,vmax]
   yrange=[0,max(spect)*1.1]
   ;
   plot,vel,spect,xtitle=xtitle,ytitle=ytitle,$
        xrange=xrange,yrange=yrange,/xstyle,/ystyle,charsize=1.5
   ;  annotate
   title='RRL Velocity Spectrum'
   xyouts,0.15,0.85,title,/normal,charsize=2.
   ;
   ;time=systime()
   ;xyouts,0.7,0.025,time,/normal,charsize=1.5
   ;
   if keyword_set(lgal) then begin
      llabel='lgal = '+fstring(lgal,'(f6.1)')+' degrees'
      xyouts,0.72,0.85,llabel,/normal,charsize=1.5
   endif
   ;
   if Keyword_Set(lgal) then begin
      if ~keyword_set(curve) then curve=0
      case curve of
         0: clabel='Brandt Rotation Curve'
         1: clabel='Clemens Rotation Curve'
         2: clabel='McClure-Griffiths Rotation Curve'
         else: clabel='You should never see this'
      endcase
      xyouts,0.72,0.82,clabel,/normal,charsize=1.5
   endif
   ;
   if keyword_set(annotate) then begin
      if keyword_set(ps) then color=!black else color=!white
      tag,annotate,0.05,0.925,align="B",color=color,size=1.8,thick=2.0
   endif
   ;
;
;  Transfer spectrum to TMBIDL structure
;
;@/idl/tmbidl/v7.0/HI_Models/pro/trey2tom.pro
@/mnt/drang/idl/tmbidlV8/source/HI_Models/pro/trey2tom.pro
;
   if Keyword_Set(ps) then begin & clr & printoff & endif
endif
;
; Display and annotate in uniform manner with TMBIDL graphics
;
;pause
wset,!line_win   ; switch to TMBIDL graphics window 
;wreset
velo             ; switch to velocity axis
setx,vmin,vmax
xx
zline
flag,0.  ; flag LSR 0 km/sec 
;
return
end
