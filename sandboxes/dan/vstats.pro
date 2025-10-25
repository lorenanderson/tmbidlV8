pro vstats,k07=k07,dance=dance,twod=twod,threed=threed,$
           v_avg=v_avg,origins=origins,mult=mult,help=help,ps=ps
;+
; NAME: VSTATS
;       
;        ===================================================
;        Syntax:vstats,k07=k07,dance=dance,twod=twod,$
;                threed=threed,v_avg=v_avg,origins=origins,$
;                mult=mult,help=help,ps=pshelp=help,ps=ps
;        ===================================================
;
;   vstats  
;   -------------      
;
;
;   KEYWORDS:   k07 - print statistics for Kiminki et al. (2007)
;                      radial velocity survey
;             v_avg - use v_avg instead of v_mid for k07 stats  
;             dance - print statistics for Wright et al. (2015)
;                      DANCe proper motion survey
;              twod - print statistics for two-dimensional velocites
;            threed - print statistics for three-dimensional
;                      Space Velocities
;           origins - print stats about OB stars' origins
;              mult - print mas/yr to km/s conversion factor  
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
if Keyword_Set(help) then begin & get_help,'vstats' & return & endif 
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
if keyword_set(mult) then begin
   ; Now convert the proper motions to velocities
   mas2as=1e-3                   ; convert mas to as
   as2deg=0.000277778            ; convert as to degrees
   deg2rad=1/!radeg              ; convert degrees to radians
   degconv=mas2as*as2deg*deg2rad ; combine: as -> radians
   yr2sec=1./31557600.           ; convert years to seconds
   timeconv = yr2sec             ; yr -> s
   ;dist=1.33e+03                 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   pc2km=3.08567758149137e13    ; convert pc to km
   distconv= dist*pc2km          ; combine -> distance to Cyg OB2 in km
   totalconv=degconv*timeconv*distconv
   multphrase1="The conversion from mas/yr to km/s for Cyg OB2 is 1 mas/yr ="
   multphrase2="km/s"
   fmt='(a60,f8.5,1x,a4)'
   print,multphrase1,totalconv,multphrase2,format=fmt
endif
;
;
;
if keyword_set(k07) then begin
   ; Read in and plot Cyg OB2 stars in 2007 Kiminki et al paper, with positions 
   ;   as listed in Wright et al 2015
   fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
   read_table, fname, data=data, /silent
   mt91k=data.mt91
   nk=n_elements(mt91k)
   vavg=data.vavg
   vmid=data.vmid
   error=data.e_vavg
   low=vavg-error
   high=vavg+error
   rahk07 = data.rah
   ramk07 = data.ram
   rask07 = data.ras 
   decdk07 = data.decd
   decmk07 = data.decm
   decsk07 = data.decs
   sptype = data.sptype
   rak07 = tenv(rahk07, ramk07, rask07)
   deck07 = tenv(decdk07, decmk07, decsk07)
   radecimal=15.*rahk07 + .25*ramk07 + (1./240.)*rask07
   glactc, rak07, deck07, 2000., glong, glat, 1
   ; convert Vhelio to VLSR
   vel_frame,vavg,radecimal,deck07,vlsr,inframe='HELIO',outframe='LSR'
   vel_frame,vmid,radecimal,deck07,vlsr_mid,inframe='HELIO',outframe='LSR'
   vel_frame,low,radecimal,deck07,lo_vlsr,inframe='HELIO',outframe='LSR'
   vel_frame,high,radecimal,deck07,hi_vlsr,inframe='HELIO',outframe='LSR'
   e_vlsr=hi_vlsr-vlsr
   if ~keyword_set(v_avg) then vlsr=vlsr_mid
   errors=fltarr(n_elements(lo_vlsr)+n_elements(hi_vlsr))
   errors[0:n_elements(lo_vlsr)-1]=abs(vlsr-lo_vlsr)
   errors[n_elements(lo_vlsr):n_elements(errors)-1]=abs(vlsr-hi_vlsr)
   sorterr=errors[sort(errors)]
   fmt='(a18,2x,f11.7,1x,a5)'
   print,"Radial velocities measured by Kiminki et al. (2007):"
   print,'Mean VLSR:',avg(vlsr),'km/s',format=fmt
   print,'Median VLSR:',vlsr[n_elements(vlsr)/2],'km/s',format=fmt
   print,'St Dev VLSR:',stddev(vlsr),'km/s',format=fmt
   print,'Max VLSR:',max(vlsr),'km/s',format=fmt
   print,'Min VLSR:',min(vlsr),'km/s',format=fmt
   print,'Mean VLSR Error:',avg(errors),'km/s',format=fmt
   print,'Median VLSR Error:',sorterr[n_elements(errors)/2],'km/s',format=fmt
   print,'St Dev VLSR Error:',stddev(errors),'km/s',format=fmt
   print,'Max VLSR Error:',max(errors),'km/s',format=fmt
   print,'Min VLSR Error:',min(errors),'km/s',format=fmt
endif
;
;
;
if keyword_set(dance) then begin
   ; Read in stars from Wright et al. (2016) proper motion survey
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat'
   data=' ' 
   read_table, fname, data=data, /silent
   mt91pm=data.idmt91
   npm=n_elements(mt91pm)
   rah = data.rah & ram = data.ram & ras = data.ras 
   decd = data.decd & decm = data.decm & decs = data.decs
   pmra = data.pmra & pmdec = data.pmdec
   e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1
   pmv=sqrt(pmra^2+pmdec^2)
   pmvs=pmv[sort(pmv)]
   pmvel=pmv*6.49445
   pmvels=pmvel[sort(pmvel)]
   pmras=pmra[sort(pmra)]
   pmdecs=pmdec[sort(pmdec)]
   fmt='(a18,2x,f11.7,1x,a6)'
   print,"Proper motions measured by Wright et al. (2015):"
   print,'Mean pmra:',avg(pmra),'mas/yr',format=fmt
   print,'Median pmra:',pmras[n_elements(pmras)/2],'mas/yr',format=fmt
   print,'St Dev pmra:',stddev(pmra),'mas/yr',format=fmt
   print,'Mean pmdec:',avg(pmra),'mas/yr',format=fmt
   print,'Median pmdec:',pmdecs[n_elements(pmdecs)/2],'mas/yr',format=fmt
   print,'St Dev pmdec:',stddev(pmra),'mas/yr',format=fmt
   print,'Mean pm:',avg(pmv),'mas/yr',format=fmt
   print,'Median pm:',pmvs[n_elements(pmvs)/2],'mas/yr',format=fmt
   print,'St Dev pm:',stddev(pmv),'mas/yr',format=fmt
   print,'Mean pm:',avg(pmvel),'km/s',format=fmt
   print,'Median pm:',pmvels[n_elements(pmvels)/2],'km/s',format=fmt
   print,'St Dev pm:',stddev(pmvel),'km/s',format=fmt
   print,'Max pm:',max(pmvel),'km/s',format=fmt
   print,'Min pm:',min(pmvel),'km/s',format=fmt
endif
;
;
;
if keyword_set(twod) then begin
   ; Read in stars from Wright et al 2016 proper motion survey
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotions2D_wVtotal.dat'
   data=' ' 
   read_table, fname, data=data, /silent
   mt912d=data.mt91_id
   n2d=n_elements(mt912d)
   gl2d=data.gl
   gb2d=data.gb
   v2d=data.v_total
   ev2d=data.e_v_total
   vra2d=data.v_ra
   evra2d=data.e_v_ra
   vdec2d=data.v_dec
   evdec2d=data.e_v_dec
   d2d=data.distance
   ;
   v2ds=v2d[sort(v2d)]
   fmt='(a18,2x,f11.7,1x,a6)'
   print,"Two dimensional proper motion velocities from Wright et al. (2016)"
   print,'Mean v2d:',avg(v2d),'km/s',format=fmt
   print,'Median v2d:',v2d[n_elements(v2d)/2],'km/s',format=fmt
   print,'St Dev v2d:',stddev(v2d),'km/s',format=fmt
   print,'Max v2d:',max(abs(v2d)),'km/s',format=fmt
   print,'Min v2d:',min(abs(v2d)),'km/s',format=fmt
   print,'Mean v2d Error:',avg(ev2d),'km/s',format=fmt
endif
;
;
;
if keyword_set(threed) then begin
   ; Read in stars from Wright et al 2016 proper motion survey
;   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotions3D.dat'
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotions3D_updated.dat'
   data=' ' 
   read_table, fname, data=data, /silent
   mt913d=data.mt91_id
   n3d=n_elements(mt913d)
   gl3d=data.gl
   gb3d=data.gb
   ;vavg3d=data.v_total_vavg
   vmid3d=data.v_total_vmid
   ev3d=data.e_v_total
   vrad3d=data.v_rad
   evrad3d=data.e_v_rad
   vra3d=data.v_ra
   evra3d=data.e_v_ra
   vdec3d=data.v_dec
   evdec3d=data.e_v_dec
   if ~keyword_set(v_avg) then vavg3d=vmid3d
   vavg3ds=vavg3d[sort(vavg3d)]
   fmt='(a18,2x,f11.7,1x,a6)'
   print,"Space velocities, from Wright et al. (2015) and Kiminki et al. (2007):"
   print,'Mean v3d:',avg(vavg3d),'km/s',format=fmt
   print,'Median v3d:',vavg3ds[n_elements(vavg3ds)/2],'km/s',format=fmt
   print,'St Dev v3d:',stddev(vavg3d),'km/s',format=fmt
   print,'Max v3d:',max(vavg3d),'km/s',format=fmt
   print,'Min v3d:',min(vavg3d),'km/s',format=fmt
   print,'Mean v3d Error:',avg(ev3d),'km/s',format=fmt
endif
;
;
;
if keyword_set(stars) then begin
   ; Read in stars from Wright et al 2016 proper motion survey
   fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsCygOB2StarsTest2.dat' & data=' ' 
   read_table, fname, data=data, /silent
   rahstars = data.rah
   ramstars = data.ram
   rasstars = data.ras 
   decdstars = data.decd
   decmstars = data.decm
   decsstars = data.decs
   pmrastars = data.pmra
   pmdecstars = data.pmdec
   e_pmrastars = data.e_pmra
   e_pmdecstars = data.e_pmdec
   rastars = tenv(rahstars, ramstars, rasstars)
   decstars = tenv(decdstars, decmstars, decsstars)
   glactc, ra, dec, 2000., glstars, gbstars, 1
endif
;
;
;
if keyword_set(origins) then begin
   ; Read in stars from Wright et al 2016 proper motion survey
   fname='/home/danryb/Cygnus/data/ProperMotions/pmorigins_stats.dat' & data=' '
   read_table, fname, data=data, /silent
   ;mt91origin=data.mt91
   pmraorigin=data.pmra
   pmdecorigin=data.pmdec
   ageorigin=data.age
   deltaraorigin=data.deltara
   deltadecorigin=data.deltadec
   glorigin=data.gl
   gborigin=data.gb
   gloriginorigin=data.glorigin
   gboriginorigin=data.gborigin
   raorigin=data.ra
   raoriginorigin=data.raorigin
   decorigin=data.dec
   decoriginorigin=data.decorigin
   mas2as=1e-3                   ; convert mas to as
   as2deg=0.000277778            ; convert as to degrees
   deg2rad=1/!radeg              ; convert degrees to radians
   degconv=mas2as*as2deg*deg2rad ; combine: as -> radians
   ;dist=1.33e+03                 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   distconv= dist               ; combine -> distance to Cyg OB2 in km
   ageconv=1e6                   ; used to convert ages to Myr
   totalconv=degconv*distconv*ageconv
   speed=sqrt(pmraorigin^2+pmdecorigin^2)
   distance=speed*ageorigin*totalconv
;   angle=sqrt((glorigin-gloriginorigin)^2+(gborigin-gboriginorigin)^2)
;   print,angle
;   print,(distance/dist)*!radeg
;   print,avg(abs(angle-(distance/dist)*!radeg))
   fmt='(a25,2x,f11.7,1x,a4)'
   print,"Origins and paths of stars:"
   print,'Mean distance travelled:',avg(distance),'pc',format=fmt
;   print,'Mean angle travelled:',avg(angle),'deg',format=fmt
   print,'Mean 2D speed:',avg(speed)*6.30483,'deg',format=fmt
   print,'Mean age of stars:',avg(ageorigin),'Myr',format=fmt
endif
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
