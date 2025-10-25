pro eot,help=help,spect=spect,vel=vel,dv=dv,dx=dx,$
             ps=ps,noplot=noplot,clouds=clouds,$
             noclouds=noclouds,lgal=lgal,curve=curve,$
             rmax=rmax,gclouds=gclouds,$
             vmin=vmin,vmax=vmax,ymin=ymin,ymax=ymax,yscale=yscale
;+
; NAME:
;      eot
;
;            ==================================================================
;            Syntax: eot,help=help,spect=spect,vel=vel,dv=dv,dx=dx,ps=ps,
;                        noplot=noplot,clouds=clouds,noclouds=noclouds,
;                        lgal=lgal,curve=curve,rmax=rmax,gclouds=gclouds,
;                        vmin=vmin,vmax=vmax,ymin=ymin,ymax=ymax,yscale=yscale
;            ==================================================================
;
;   eot      procedure to calculate the observed temperature in the optically
;   ---      thin limit using the equation of radiative transfer.
;         
;  
; INPUTS:    MUST enter parameters for TWO clouds...
;            The first cloud is furtherest from observer, the second closest.
;            If using a cloud structure, check distances.
;
;
; KEYWORDS:
;            HELP      = if set gives syntax help.
;            SPECT     = where the spectrum goes (y values).
;            VEL       = where the velocities go (x values).
;            DV        = velocity resolution of the spectrum.
;            DX        = LoS step size (default is 1pc).
;            PS        = print to postscript file.
;            NOPLOT    = do not plot.
;            CLOUDS    = used to pass cloud structures into eot.pro.
;            NOCLOUDS  = do not ask to make any clouds.
;            LGAL      = make gclouds and assign them to this LoS.
;            CURVE     = assign rotation curve for velocities:
;                        value  curve
;                          0      Brandt/Burton (default)
;                          1      Clemens
;                          2      McClure-Griffiths  valid for 3 < d < 8 kpc
;            RMAX      = maximum LoS
;            GCLOUDS   = used to pass galactic cloud structures into eot.pro.
;            VMIN/VMAX = for adjusting LSR velocity axis.
;            YMIN/YMAX = for adjusting Y-axis.
;            YSCALE    = gets YMIN/YMAX from data and sets standard Y-axis
;            
;
;-
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE               MODIFICATION:
;  sji        06jul2021  to 23jul2021   Procedure Created
;  sji        04aug2021  to 06aug2021   Converted Code to RJ Limit
;  sji        20sept2021 to             Current Code
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'eot' & return & endif
;
; Background Source:
   read,tempbg,prompt='Enter temperature of background source [K]  = '   
;
; Create clouds:
   newcloud={cloud,d:0.d,vel:0.d,size:0.d,den:0.d,temp:0.d,sigma:0.d}
   cld1={cloud}
   cld2={cloud}
;
; Lgal Keyword:
if Keyword_Set(lgal) then begin
   noclouds=1
endif
;
; Dx Ketword:
if Keyword_Set(dx) then begin
   dx=dx
endif
if ~Keyword_Set(dx) then begin
   dx=1
endif
;
; Clouds Keyword:  (For cloud structures)
if Keyword_Set(clouds) then begin
   d1=clouds[0].d & vel1=clouds[0].vel & size1=clouds[0].size  $
     & den1=clouds[0].den & temp1=clouds[0].temp & sigma1=clouds[0].sigma
   d2=clouds[1].d & vel2=clouds[1].vel & size2=clouds[1].size  $
     & den2=clouds[1].den & temp2=clouds[1].temp & sigma2=clouds[1].sigma

   tau1=dx*den1*972D/(temp1*sigma1) & opt1=fstring(tau1,format='(f20.2)')
   print,'Optical depth for the first cloud =     '+opt1
   print
   tau2=dx*den2*972D/(temp2*sigma2) & opt2=fstring(tau2,format='(f20.2)')
   print,'Optical depth for the second cloud =    '+opt2
endif else begin
;
; Parameters of Clouds: (Two slab system):
   print,'Enter parameters for the first cloud:'
   read,d1,     prompt='  LOS distance [kpc]     = '
   read,vel1,   prompt='  LOS velocity [km/s]    = '
   read,size1,  prompt='  Cloud diameter [pc]    = '
   read,den1,   prompt='  Cloud density [#/cm^3] = '
   read,temp1,  prompt='  Cloud temperature [K]  = '
   read,sigma1, prompt='  Dispersion [km/s]      = '
   tau1=dx*den1*972D/(temp1*sigma1) & opt1=fstring(tau1,format='(f20.2)')
   print,'Optical depth for the first cloud =     '+opt1

   print,'Enter parameters for the second cloud:'
   read,d2,     prompt='  LOS distance [kpc]     = '
   read,vel2,   prompt='  LOS velocity [km/s]    = '
   read,size2,  prompt='  Cloud diameter [pc]    = '
   read,den2,   prompt='  Cloud density [#/cm^3] = '
   read,temp2,  prompt='  Cloud temperature [K]  = '
   read,sigma2, prompt='  Dispersion [km/s]      = '
   tau2=dx*den2*972D/(temp2*sigma2) & opt2=fstring(tau2,format='(f20.2)')
   print,'Optical depth for the second cloud =    '+opt2

   cld1.d=d1 & cld1.vel=vel1 & cld1.size=size1 & cld1.den=den1 $
      & cld1.temp=temp1 & cld1.sigma=sigma1
   cld2.d=d2 & cld2.vel=vel2 & cld2.size=size2 & cld2.den=den2 $
      & cld2.temp=temp2 & cld2.sigma=sigma2
   clouds=[cld1,cld2] & noclouds=noclouds
endelse
;
; Call in radtrans.pro:
  radtrans,spect=spect,vel=vel,dv=dv,dx=dx,$
             ps=ps,noplot=noplot,clouds=clouds,$
             noclouds=noclouds,lgal=lgal,curve=curve,$
             rmax=rmax,gclouds=gclouds,$
             vmin=vmin,vmax=vmax,ymin=ymin,ymax=ymax,yscale=yscale
; 
; LTE in RJ limit:
   pt1=tempbg*exp(-(tau1+tau2))
   pt2=temp1*(1-exp(-tau1))*exp(-tau2)
   pt3=temp2*(1-exp(-tau2))
   
   lte=pt1+pt2+pt3
   temp=fstring(lte,format='(f20.2)') & units=' [K]'
   print
   print,'Observed Temperature =                  '+temp+units
;
;
return
end
