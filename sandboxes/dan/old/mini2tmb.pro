pro mini2tmb,help=help
;+
; NAME:
;      mini2tmb
;
;  mini2tmb   Reads CygX 1.2m CfA mini CO SDFITS spectral line data file and 
;  --------   converts data into {tmbidl_data} records stored to a
;             file:  '../data/line/Ldata.tmbidl'
;
;     ==========================
;     Syntax: mini2tmb,help=help
;     ==========================
;
;     OUTPUT   {tmbidl_data} file '/data/co/mini/DHT10_Cygnus_interp.tmbidl'
;
;     KEYWORDS     help    - gives this help
;                  
;-
; V8.0 10 June 2016  drr
;       
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'mini2tmb' & return & endif
;
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
outfile='/data/co/mini/DHT10_Cygnus_interp.tmbidl'
mini=mrdfits(infile,0,hdr,status=status,/silent)
;
openw,outlun,outfile,/get_lun
;
v0  = -1.128982E+02 & dv =  6.501820E-01 
gl0 = 8.700000E+01  & dl = -1.250000E-01
gb0 = -4.000000     & db = +1.250000E-01
vlsr=fltarr(256) & gl=fltarr(121) & gb=fltarr(73)
for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;
; define galactic longitude
;
for j=0,120 do begin 
    gl[j]=gl0+float(j)*dl 
    for k=0,72 do begin
        gb[k]=gb0+float(k)*db       
     endfor ; k loop
endfor     ; j loop 
;
!b[0].delta_x = dv
!b[0].ref_ch = 0
!b[0].vel = vlsr[0]
;
offset=0.
!b[0].beamxoff=offset
;
id='12_CO(1-0)'
!b[0].line_id=byte(id)
;
src=' '
gname,src=src
!b[0].source=byte(src)
;
out={tmbidl_data}
;
l=findgen(121)*.125 + 72.
b=findgen(73)*.125 - 4.
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
for i=0,120 do begin
    for j =0,72 do begin
       long=gl[i] & lat=gb[j]
       x=mini[*,i,j]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+bzero
       if count ne 0 then spect[idx]=!values.f_nan
       !b[0].data=spect
       !b[0].l_gal=long & !b[0].hor_offset=long
       !b[0].b_gal=lat & !b[0].ver_offset=lat
       out=!b[0]
       writeu,outlun,out
     endfor
 endfor
;
close,outlun
free_lun,outlun
;
return
end
