pro minilvb,gb,help=help,ps=ps
;+
; NAME:
;      MINILVB
;
;   minilvb   Makes longitude-velocity contour of CO total integrated intensity 
;   -------   map for Cyg X 1.2m CfA mini CO data set for a given Galactic
;             latitude gb [deg]
;
;     ==================================
;     Syntax: minilvb,gb,help=help,ps=ps
;     ==================================
;
;     KEYWORDS    gb      - Galactic latitude in degrees
;                           in range [-4,5] 
;                 help    - gives this help
;                 ps      - creates a PostScript file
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
npar=n_params()
gberr="Please enter a single value for Galactic latitude between "+$
      "-4 degrees and 5 degrees"
case npar of
          1: if gb lt -4. or gb gt 5. then begin & print, gberr & return & endif
          else: print, gberr
endcase
if keyword_set(help) or npar ne 1 then begin & get_help,'minilvb' & return & endif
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
vlsr=fltarr(256) & glong=fltarr(121) & glat=fltarr(73)
for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;
; define galactic longitude
;
for j=0,120 do begin 
    glong[j]=gl0+float(j)*dl 
    for k=0,72 do begin
       glat[k]=gb0+float(k)*db       
     endfor ; k loop
endfor     ; j loop 
;
bzero  = 5.839462E+00 & bscale = 2.109709E-04
;
arr=make_array(121,256)
;
bdiff=abs(glat-gb)
ib=where(bdiff eq min(bdiff))
;
for i=0,120 do begin
     for j=0,255 do begin
       x=mini[j,i,ib]
       spect=float(x)*bscale+bzero
       if x eq -32768 then spect=0;!values.f_nan
       intco=spect*db
       arr[i,j]=intco
   endfor
  endfor
;
min=0.1
lines=15
levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.33 & endfor
colors=[!yellow,!purple,!magenta,!blue,!cyan,!green,!orange,!red]
;
;if keyword_set(ps) then begin & colors=[!black] & endif
c_thick=findgen(lines)*.25+1 
;
xlab='Galactic Longitude [deg]'
ylab='VLSR [km/s]' 
fmt='(a59,f4.2)'
title='L-V Contour of CO Emission in Cygnus X at b='+strtrim(string(gb),1)+' degrees'
thick=2.5
;
contour,arr,glong,vlsr,/xstyle,/ystyle,min_value=min,levels=levels*min, $
    c_colors=colors,xrange=[87,72.875],yrange=[-50,20],xtitle=xlab,ytitle=ylab,$
    title=title,charsize=2.0,c_thick=c_thick,charthick=thick,xthick=thick,ythick=thick
;contour,arr,glong,vlsr,max_value=min,levels=min*findgen(20)/20,$
;    c_colors=!white,c_thick=5,/overplot
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
