pro lbmini,glong,glat,help=help,ps=ps
;+
; NAME: LBMINI
;       
;        =========================================
;        Syntax: lbmini,glong,glat,help=help,ps=ps
;        =========================================
;
;   mini  Cyg X 1.2m CfA mini CO survey ananlysis
;   ----  glong is  Galactic Longitude 
;                   degrees in range [72.000,87.000]
;         glat  is  Galactic Latitude  
;                   degrees in range [-4.000, 5.000]
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 08jun16 tmb+drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
npar=n_params()
case npar of
          0: print, "Please enter values for Galactic Longitude and Latitude"
          1: print, "Please enter a value for Galactic Latitude"
          2:
       else: print, "Please enter only one value for Galactic Longitude and Latitude"
endcase
;
if Keyword_Set(help) or npar ne 2 then begin & get_help,'lbmini' & return & endif 
;
; Is position available?
;
glerror='Please enter a longitude between 72.000 and 87.000'
gberror='Please enter a latitude between -4.000 and 5.000'
if glong lt 72. or glong gt 87 then begin & print,glerror & return & endif
if glat lt -4. or glat gt 5. then begin   & print,gberror & return & endif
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
fname='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(fname,0,hdr,status=status,/silent)
; 
hdroff
;
; define velocity axis
;
v0 = -1.128982E+02 & dv =  6.501820E-01 
gl0 = 8.700000E+01 & dl = -1.250000E-01
gb0 = -4.000000    & db = +1.250000E-01
;
vlsr=fltarr(256) & gl=fltarr(121) & gb=fltarr(73)
for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;
!b[0].delta_x = dv
!b[0].ref_ch = 0
!b[0].vel = vlsr[0]
;
; define galactic longitude
for j=0,120 do begin 
    gl[j]=gl0+float(j)*dl 
    for k=0,72 do begin
        gb[k]=gb0+float(k)*db       
     endfor ; k loop
endfor     ; j loop 
;
ldiff=abs(gl-glong) & bdiff=abs(gb-glat)
closel=min(ldiff) & closeb=min(bdiff)
;il=where(abs(ldiff) eq min(ldiff)) & ib=where(abs(bdiff) eq min(bdiff))
il=where(abs(ldiff) eq closel) & ib=where(abs(bdiff) eq closeb)
;
offset=sqrt(closel^2.+closeb^2.)*3600.
!b[0].beamxoff=offset
;
lmax=max(gl,min=lmin) & bmax=max(gb,min=bmin)
;
; capture a spectrum
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
long=gl[il] & lat=gb[ib]
x=mini[*,il,ib]
idx=where(x eq -32768, count)
spect=float(x)*bscale+bzero
if count ne 0 then spect[idx]=!values.f_nan
!b[0].data=spect
;
!b[0].l_gal=glong
!b[0].b_gal=glat
;
!b[0].hor_offset=long
!b[0].ver_offset=lat
;
src=' '
gname,src=src
!b[0].source=byte(src)
;
id='12_CO(1-0)'
!b[0].line_id=byte(id)
;
scaley
velx
xx
plt_cfahdr
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
chan
;
return
end
