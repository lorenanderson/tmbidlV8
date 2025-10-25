pro minilbcont,help=help,ps=ps
;+
; NAME:
;      CYGWCONT
;
;   minilbcont   Makes contour plot of CO total integrated intensit 
;   ----------   map for Cyg X 1.2m CfA mini CO data set over all 
;                latitudes
;
;     ==================================
;     Syntax: minilbcont,help=help,ps=ps
;     ==================================
;
;     KEYWORDS     help    - gives this help
;                  ps      - creates PostScript file
;                  
;-
; V8.0 13 June 2016  drr
;      15 June 2016  drr added /ps keyword
;       
;                    
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'minilbcont' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
mini=mrdfits(infile,0,hdr,status=status,/silent)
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
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
arr=make_array(121,73)
;
for i=0,120 do begin
    for j =0,72 do begin
       x=mini[*,i,j]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+bzero
       if count ne 0 then spect[idx]=!values.f_nan
       sumspect=total(spect)
       wco=sumspect*dv
       arr[i,j]=wco
     endfor
 endfor
;
min=3.16
lines=8
levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.78 & endfor
colors=[!yellow,!purple,!blue,!green,!orange,!red]
;if keyword_set(ps) then begin & colors=[!black] & endif
c_thick=findgen(lines)*1.5+1 
;
xlab='Galactic Longitude [deg]'
ylab='Galactic Latitude [deg]'
title='Contour Map of Integrated CO Emission in Cygnus X'
thick=2.5
;
contour,arr,gl,gb,min_value=min,levels=levels*min,c_colors=colors,$
    xrange=[87,72.875],/xstyle,/ystyle,xtitle=xlab,ytitle=ylab,title=title,$
    charsize=2.0,c_thick=c_thick,charthick=thick,xthick=thick,ythick=thick
;
if Keyword_Set(ps) then printoff
;
!x.crange=oldxcrange
;
return
end
