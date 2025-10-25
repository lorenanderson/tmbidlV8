pro hico,rec,help=help,covel=covel,codata=codata,grsname=GRSname
;+
; NAME: HICO
;       
;
; =====================================================================
; Syntax: hico,rec#,help=help,covel=covel,codata=codata,grsname=grsname
; =====================================================================
;
;   hico Analyzes HRDS HII regions' HI and CO spectra
;   ---- Searches VGPS HI data file for rec# and plots
;        those data together with nearest GRS 13CO spectrum
;        Modified to output GRS 13CO spectrum located nearest
;        to IGPS line of sight. 
;
;   KEYWORDS: /help   gives help
;             covel   GRS CO LSR velocities for output 
;             codata  GRS CO Tmb intensities for output 
;             grsname string with galactic position embedded
;                     used to generate a Linux file name for this
;                     line of sight 
;
;-
; MODIFICATION HISTORY:
;
; 28aug2021 tmb
; 14oct2021 tmb/sji
; 03nov2021 tmb/sji  added keywords covel,codata,grsname to ouput
;                    GRS CO spectrum associated with this record
;                    grsname is a string with GRS l,b position
;                    will be used for CSV file name: grsname.csv
; 01dec2021 tmb/sji  tweaks.  eliminated hix,hiy keywords not used!
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'hico' & return & endif 
;
;  TMBIDL format HI data file
hifile='/mnt/drang/data/hi/igps_tmbidl/VGPS_HI.dat'
attach,2,hifile
offline
grsoff
;  HI data in TMBIDL format for input
;
if n_params() eq 0 then get,5 else get,rec
;
l=!b[0].l_gal & b=!b[0].b_gal
; flip y-axis
!b[0].data=-!b[0].data
copy,0,15
; store HI spectral values 
;
vmax=166.   ; 165.902 actually
hix=!xx 
idx=where(hix le vmax)
hix=hix[idx] & nptxhix=n_elements(hix)
;
!nrset=2
!nregion=[-113.,-98.,155.,165.]
nroff
velx
smo,3 & zlon 
scaley,/pad
setx,-115.,170.
xx
; now the CO GRS data
beamlb,l,b,found=found
;
if found eq 0 then begin
   print,'Position is NOT in the GRS'
   goto,flush
endif
;
imax=n_elements(!b[0].data) & vaxis=fltarr(imax)
for i=0,imax-1 do vaxis[i]=(i-!grsCenCh)*!grsDeltaV+!grsVcen
xval=vaxis
smo,3
oplot,xval,10.*!b[0].data,color=!red
;
codata=!b[0].data & covel=vaxis

;
GRSname=' '      ; need to define as string 
grsname,l,b,src=GRSname
;print,GRSname
;
;for i=0,imax-1 do begin
;    print,covel[i],10.*codata[i],format='(f7.1,3x,f6.2)'
;endfor
;
flush: 
copy,15,0 & !b[0].data=-!b[0].data
velx & setx,-115.,170.
;
return
end
