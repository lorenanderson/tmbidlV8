pro mini,help=help,ps=ps,file=file
;+
; NAME: MINI
;       
;
; ====================================================================
; Syntax: mini,help=help,ps=ps,file=file
; ====================================================================
;
;   mini  Cyg X 1.2m CfA mini CO survey ananlysis
;   ----  
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;
;-
; MODIFICATION HISTORY:
;
; V8.0 07jun16 tmb+drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'mini' & return & endif 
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
fname='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(fname,0,hdr,status=status)
;
; trap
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
; define galactic longitude
for j=0,120 do begin 
    gl[j]=gl0+float(j)*dl 
    for k=0,72 do begin
        gb[k]=gb0+float(k)*db       
;        print,gl[j],gb[k]
     endfor ; k loop
endfor     ; j loop 
;
lmax=max(gl,min=lmin) & bmax=max(gb,min=bmin)
print & print, lmax, lmin, bmax, bmin
;
; capture a spectrum
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
il=0 & ib=0
x=mini[*,il,ib]
idx=where(x eq -32768, count)
spect=float(x)*bscale+bzero
if count ne 0 then spect[idx]=!values.f_nan
;
!b[0].data=spect
;
lgal=fstring(gl[il],'(f6.3)')
bgal=fstring(gb[ib],'(f6.3)')
!b[0].source=byte(lgal+' '+bgal)
;
If Keyword_Set(ps) then printoff
;
return
end
