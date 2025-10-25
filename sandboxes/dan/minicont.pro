pro minicont,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,cob2=cob2,help=help,ps=ps
;+
; NAME:
;      MINICONT
;
;   minicont   Makes contour plot of CO total integrated intensity 
;   --------   map for Cyg X 1.2m CfA mini CO data set over all 
;              latitudes
;
;     ==================================================================================
;     Syntax: minicont,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,cob2=cob2,help=help,ps=ps
;     ==================================================================================
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees 
;              xmax - maximum desired Galactic Longitude in degrees                
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              cob2 - plot only Cyg OB2 range, with Cyg OB2 stars
;                        and WISE HII regions
;              help - gives this help
;              ps   - creates PostScript file
;                  
;-
; V8.0 13 June 2016  drr
;      15 June 2016  drr added /ps keyword
;      28 June 2016  drr added xmin,xmax,ymin,ymax,cob2 keywords
;       
;                    
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'minicont' & return & endif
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
lines=40
levels=findgen(lines)
colors=fltarr(lines)
colors[0]=!purple & colors[1]=!blue & colors[2]=!cyan
colors[3:6]=!green & colors[7:10]=!yellow & colors[11:15]=!orange & colors[16:39]=!red
thick=levels*.05
;
xlab='Galactic Longitude [deg]'
ylab='Galactic Latitude [deg]'
title='Contour Map of Integrated CO Emission in Cygnus X'
thick=2.5
;
xmin=72.875 & xmax=86.750 & ymin=-4.000 & ymax=5.000 ; Default range
fill=0 ; Default no fill
;
if keyword_set(cob2) then begin 
    xmin=79.5 & xmax=81.0 & ymin=-1d-8 & ymax=1.5 
    colors=(findgen(lines)+5)*8
    fill=1
endif
;
print,min(arr[where(finite(arr))])/1.22
print,max(arr[where(finite(arr))])
print,avg(arr[where(finite(arr))])
print,max(arr[where(finite(arr))])/1.22 ; see if this matches the actual graphs.
;                     see page 270 (pg4) of paper
;
contour,arr,gl,gb,min_value=min,levels=levels*min,c_colors=colors,$
    xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle,xtitle=xlab,$
    ytitle=ylab,title=title,charsize=2.5,c_thick=c_thick,charthick=thick,$
    xthick=thick,ythick=thick,fill=fill,c_labels=(arr gt 60)
;
if keyword_set(cob2) then begin
    fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
    read_table, fname, data=data, /silent
    rah = data.rah & ram = data.ram & ras = data.ras
    decd = data.decd & decm = data.decm & decs = data.decs
    sptype = data.sptype
    num = n_elements(rah)
    ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
    glong = fltarr(num) & glat = fltarr(num)
    glactc, ra, dec, 2000., glong, glat, 1
    ;
    ; Plot Cyg OB2 stars (read above)
    ;
    sort=['W*','D', 'A', 'N','O3*','O4*','O5*','O6*','O7*','O8*','O9*','I',$
          'B0*','E','L','R','B1*','Y','B','A','B2*','B3*','B4*','B5*']
    ;
    for i=0,5 do begin
       case i of 
       0: begin & type='W'         & end
       1: begin & type='O3 to O6'  & end
       2: begin & type='O7 to O9'  & end
       3: begin & type='B1'        & end
       4: begin & type='B2'        & end
       5: begin & type='B3 to B5'  & end
       else: begin & end
       endcase
       w=where(strmatch(sptype,sort[4*i]) or strmatch(sptype,sort[4*i+1]) $
               or strmatch(sptype,sort[4*i+2]) or strmatch(sptype,sort[4*i+3]))
       clr=!red
       syms,1,1,1
       oplot,glong[w],glat[w],color=clr,psym=8
    endfor
    ;
    ; Read and plot WISE HII regions on contour
    ; 
    fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
    read_table, fname, data=data, /silent
    glong=data.glong
    glat=data.glat
    valid=where(data.vlsr gt -900.) & glong=glong[valid] & glat=glat[valid]
    neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
    ;
    syms, 1, 1, 1
    cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
    oplot, glong[cyg], glat[cyg], psym=8, color=!blue
    ;
endif
;
if Keyword_Set(ps) then printoff
;
!x.crange=oldxcrange
;
return
end
