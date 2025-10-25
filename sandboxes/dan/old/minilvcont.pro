pro minilvcont,cob2=cob2,help=help,ps=ps
;+
; NAME:
;      MINILVCONT
;
;   minilvcont   Makes longitude-velocity contour of CO total integrated  
;   ----------   intensity map for Cyg X 1.2m CfA mini CO data set 
;
;     ==================================
;     Syntax: minilvcont,help=help,ps=ps
;     ==================================
;
;     KEYWORDS     help    - gives this help
;                  ps      - creates a PostScript file
;
;                  
;-
; V8.0 13 June 2016  drr
;      15 June 2016  drr added /ps keyword
;      19 July 2016  drr added cob2 keyword  
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'minilvcont' & return & endif
;
oldxcrange=!x.crange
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
arr=make_array(121,256)
;
for i=0,120 do begin
     for j=0,255 do begin
       x=mini[j,i,*]
       idx=where(x eq -32768, count)
       spect=float(x)*bscale+bzero
       if count ne 0 then spect[idx]=0;!values.f_nan
;      doesn't plot when spect[idx] set to NaN, but works for 0    
       sumspect=total(spect)
       intco=sumspect*db
       arr[i,j]=intco
   endfor
  endfor
;
; max(arr)=15.115 
;
min=0.38
lines=14 & levels=fltarr(lines)+1
for i=0,lines-2 do begin & levels[i+1]=levels[i]*1.33 & endfor
colors=fltarr(lines) & int=lines/6 & x=indgen(6)*int
colors[x[0]:x[1]]=!purple & colors[x[1]+1:x[2]]=!blue & colors[x[2]+1:x[3]]=!cyan
colors[x[3]+1:x[4]]=!green & colors[x[4]+1:x[5]]=!orange
colors[x[5]+1:lines-1]=!red
;if keyword_set(ps) then begin & colors=[!black] & endif
c_thick=findgen(lines)*.65+1 
;
xlab='Galactic Longitude [deg]'
ylab='VLSR [km/s]' 
title='Longitude-Velocity Contour of CO Emission in Cygnus X'
thick=2.5
;
xmin=72.875 & xmax=87.0 
if keyword_set(cob2) then begin & xmin=77. & xmax=83. & endif
contour,arr,gl,vlsr,/xstyle,/ystyle,min_value=min,levels=levels*min, $
   c_colors=colors,xrange=[xmax,xmin],yrange=[-50,20],xtitle=xlab,ytitle=ylab,$
   title=title,charsize=2.0,c_thick=c_thick,charthick=thick,xthick=thick,$
   ythick=thick,xminor=5
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
