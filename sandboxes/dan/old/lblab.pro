pro lblab,glong,glat,help=help,ps=ps,file=file
;+
; NAME: LBLAB
;       
;        ========================================
;        Syntax: lblab,glong,glat,help=help,ps=ps
;        ========================================
;
;   lblab  LAB HI full sky survey ananlysis; produces HI 
;   -----  profile for a given Galactic position (glong,glat)
;
;   **NOTE** This procedure uses !b[0].data . In order to properly
;            plot these data, !b[0].data must be an array of 781
;            elements. To set this, you must start TMBIDL with
;            the start_USER procedure:
;            TMBIDL-->start_USER,data_points=781    
;
;
;   PARAMETERS:  glong is  Galactic Longitude in
;                   degrees in range [0,360]
;                glat  is  Galactic Latitude in 
;                   degrees in range [-90, 90]
;
;   KEYWORDS:    /help   gives help
;                /ps     creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 23 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
; Check for glong, glat parameters. Print help if not provided, print
; error if out of range
;
npar=n_params()
case npar of
          0: print, "Please enter values for Galactic Longitude and Latitude"
          1: print, "Please enter a value for Galactic Latitude"
          2:
       else: print, "Please enter only one value for Galactic Longitude and Latitude"
endcase
;
if Keyword_Set(help) or npar ne 2 then begin & get_help,'lblab' & return & endif 
;
glerror='Please enter a longitude between 0 and 360 degrees'
gberror='Please enter a latitude between -90 and 90 degrees'
if glong lt 0. or glong gt 360. then begin & print,glerror & return & endif
if glat lt -90. or glat gt 90. then begin   & print,gberror & return & endif
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
;
; read in data from FITS file
;
fname='/data/hi/lab/lab.fit'
lab=mrdfits(fname,0,hdr,status=status,/silent)
; 
hdroff
;
; define longitude, latitude, and velocity arrays
;
gl0=1.800e2 & d_gl=-5.000e-1 & gl=findgen(721) & gl=gl0+gl*d_gl
gb0=-9.000e1 & d_gb=5.000e-1 & gb=findgen(361) & gb=gb0+gb*d_gb
vlsr0=-4.586045262155e2 & d_vlsr=1.030571969000 & vlsr=findgen(891) 
vlsr=vlsr*d_vlsr+vlsr0 
;
vrange= where(abs(vlsr) le 402.); use only velocity range (approximately 
;                                  -400 km/s to 400 km/s 
;
; The size of vrange is 781, thus the !b[0].data size is selected to
; be 781, as listed in the above **NOTE**
;
; set relevant !b[0] variables
;
!b[0].delta_x = d_vlsr
!b[0].ref_ch = 1
!b[0].vel = vlsr[min(vrange)]
;
; find closest spectrum to (glong,glat) and calculate offset
;
ldiff=abs(gl-glong) & bdiff=abs(gb-glat)
closel=min(ldiff) & closeb=min(bdiff)
il=min(where(abs(ldiff) eq closel)) & ib=min(where(abs(bdiff) eq closeb))
; min takes care of double values, rounding down
;
offset=sqrt(closel^2.+closeb^2.)*3600.
!b[0].beamxoff=offset
;
lmax=max(gl,min=lmin) & bmax=max(gb,min=bmin)
;
; capture a spectrum
;
b0=7.000e1 & bscale=2.500e-3 ; scaling given in header
;
long=gl[il] & lat=gb[ib] ; closest longitude and latitude to (glong,glat)
spect=fltarr(891)
idx=where(spect eq -32768, count)
if count ne 0 then spect[idx]=!values.f_nan
for i=0,890 do begin & spect[i]=lab[il,ib,i] & endfor 
spect=spect*bscale+b0;  array of velocities at (long,lat)
;
spect=spect[vrange] ; gets only values for the velocity range defined above
;
; set relevant !b[0] variables
;
!b[0].data=spect
;
!b[0].l_gal=glong
!b[0].b_gal=glat
;
!b[0].hor_offset=long
!b[0].ver_offset=lat
;
velx
xx
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
chan
;
return
end
