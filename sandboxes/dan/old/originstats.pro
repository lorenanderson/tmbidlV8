pro originstats,old=old,help=help,ps=ps
;+
; NAME: ORIGINSTATS
;       
;        ===================================================
;        Syntax:originstats,old=old,help=help,ps=ps
;        ===================================================
;
;   originstats  
;   -------------      
;
;
;   KEYWORDS:   old - print using the old calculations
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
if Keyword_Set(help) then begin & get_help,'originstats' & return & endif 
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
;fname='/home/danryb/Cygnus/data/ProperMotions/pmoriginsUPDATED.dat'
fname='/home/danryb/Cygnus/data/ProperMotions/pmoriginsUPDATED2.dat'
data=' '
read_table, fname, data=data, /silent
mt91=data.mt91
pmra=data.pmra
pmdec=data.pmdec
pm=data.pm
vpmra=data.vpmra
vpmdec=data.vpmdec
vpm=data.vpm
age=data.age
distance=data.distance
angle=data.angle
gl=data.gl
gb=data.gb
gl_origin=data.gl_origin
gb_origin=data.gb_origin
;
maxpmra=pmra[where(abs(pmra) eq max(abs(pmra)))]
minpmra=pmra[where(abs(pmra) eq min(abs(pmra)))]
maxpmdec=pmdec[where(abs(pmdec) eq max(abs(pmdec)))]
minpmdec=pmdec[where(abs(pmdec) eq min(abs(pmdec)))]
maxpm=pm[where(abs(pm) eq max(abs(pm)))]
minpm=pm[where(abs(pm) eq min(abs(pm)))]
;
maxvpmra=vpmra[where(abs(vpmra) eq max(abs(vpmra)))]
minvpmra=vpmra[where(abs(vpmra) eq min(abs(vpmra)))]
maxvpmdec=vpmdec[where(abs(vpmdec) eq max(abs(vpmdec)))]
minvpmdec=vpmdec[where(abs(vpmdec) eq min(abs(vpmdec)))]
maxvpm=vpm[where(abs(vpm) eq max(abs(vpm)))]
minvpm=vpm[where(abs(vpm) eq min(abs(vpm)))]
;
fmt='(a18,2x,f11.7,1x,a7)'
print,"Proper motions for 55 OB stars in Cyg OB2:"
print,'Mean pmra:',avg(pmra),'mas/yr',format=fmt
print,'Mean pmdec:',avg(pmdec),'mas/yr',format=fmt
print,'Mean pm:',avg(pm),'mas/yr',format=fmt
print,'Max pmra:',maxpmra,'mas/yr',format=fmt
print,'Max pmdec:',maxpmdec,'mas/yr',format=fmt
print,'Max pm:',maxpm,'mas/yr',format=fmt
print,'Min pmra:',minpmra,'mas/yr',format=fmt
print,'Min pmdec:',minpmdec,'mas/yr',format=fmt
print,'Min pm:',minpm,'mas/yr',format=fmt
print,'Mean pmra:',avg(vpmra),'km/s',format=fmt
print,'Mean pmdec:',avg(vpmdec),'km/s',format=fmt
print,'Mean pm:',avg(vpm),'km/s',format=fmt
print,'Max pmra:',maxvpmra,'km/s',format=fmt
print,'Max pmdec:',maxvpmdec,'km/s',format=fmt
print,'Max pm:',maxvpm,'km/s',format=fmt
print,'Min pmra:',minvpmra,'km/s',format=fmt
print,'Min pmdec:',minvpmdec,'km/s',format=fmt
print,'Min pm:',minvpm,'km/s',format=fmt
print,'Mean age:',avg(age),'Myr',format=fmt
print,'Mean distance:',avg(distance),'pc',format=fmt
print,'Mean angle:',avg(angle),'deg',format=fmt
;
if keyword_set(old) then begin
   ; Read in stars from Wright et al 2016 proper motion survey
   fname='/home/danryb/Cygnus/data/ProperMotions/pmorigins_stats.dat'
   data=' '
   read_table, fname, data=data, /silent
   pmraorigin=data.pmra
   pmdecorigin=data.pmdec
   pmorigin=sqrt(pmraorigin^2+pmdecorigin^2)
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
   ;
   fmt='(a18,2x,f11.7,1x,a7)'
   print,"Old calculations of origins and paths of stars:"
   print,'Mean pmra:',avg(pmraorigin),'mas/yr',format=fmt
   print,'Mean pmdec:',avg(pmdecorigin),'mas/yr',format=fmt
   print,'Mean pm:',avg(pm),'mas/yr',format=fmt
   print,'Mean pmra:',avg(pmraorigin)*6.30483,'km/s',format=fmt
   print,'Mean pmdec:',avg(pmdecorigin)*6.30483,'km/s',format=fmt
   print,'Mean pm:',avg(pm)*6.30483,'km/s',format=fmt
   print,'Mean age:',avg(ageorigin),'Myr',format=fmt
   print,'Mean distance:',avg(distance),'pc',format=fmt
   print,'Mean angle:',avg(angle),'deg',format=fmt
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
