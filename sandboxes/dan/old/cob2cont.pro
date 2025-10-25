pro cob2cont,stars=stars,hii=hii,bar=bar,legend=legend,help=help,ps=ps
;+
; NAME:
;      COB2CONT
;
;   cob2cont   Canadian Galactic Plane Survey contour over 
;   --------   three color IR image from WISE
;
;     ==================================================================
;     Syntax: cob2cont,stars=stars,hii=hii,legend=legend,help=help,ps=ps
;     ==================================================================
;
;     KEYWORDS     stars  -  plot OB stars from Kiminki et al. (2007)
;                            and Wright, Drew & Mohr-Smith (2015)
;                  hii    -  plot HII regions from HRDS, summarized in 
;                            WISE catalog of Galactic HII regions 
;                  bar    -  draw a 50pc scale bar
;                  legend -  insert a legend on the plot
;                  help   -  gives this help
;                  ps     -  creates a PostScript file
;
;                  
;-
; V8.0 20 July 2016  drr  
;      25 July 2016  drr added stars and hii keywords
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'cob2cont' & return & endif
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
file1 = '/data/dan/CGPS/l74-79_b0-5.fits'
file2 = '/data/dan/CGPS/l74-79_b-3-1.fits'
file3 = '/data/dan/CGPS/l78-83_b0-5.fits'
file4 = '/data/dan/CGPS/l78-83_b-3-1.fits'
reg1 = mrdfits(file1,0,hdr,status=status,/silent)
reg2 = mrdfits(file2,0,hdr,status=status,/silent)
reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
;
dl=-4.9999994e-03 & db=4.9999994e-03
def_l=(findgen(1024)-513)*dl & def_b=(findgen(1024)-513)*db ; to simplify typing
l1=def_l+7.675e+01 & b1=def_b + 3.000
l2=def_l+7.675e+01 & b2=def_b - 1.000
l3=def_l+8.075e+01 & b3=def_b + 3.00
l4=def_l+8.075e+01 & b4=def_b - 1.000
;
;levels=findgen(50)*14+5
;labels=findgen(50)+1
levels=19
labels=1
xlab='Galactic longitude' & ylab='Galactic Latitude' & size=2.5 & thick=2.5
contour,reg1,l1,b1,xrange=[81.5,79.5],yrange=[0,2],/xstyle,/ystyle,/isotropic,$
    levels=levels,xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick,$
    ythick=thick,xthick=thick,/noerase,thick=2.0,c_color=!white,c_thick=2.0,$
    c_labels=labels
contour,reg2,l2,b2,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0,$
    c_labels=labels
contour,reg3,l3,b3,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0,$
    c_labels=labels
contour,reg4,l4,b4,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0,$
    c_labels=labels
;
;infile ='/data/co/mini/DHT10_Cygnus_interp.fits'
;mini=mrdfits(infile,0,hdr,status=status,/silent)
;;
;v0  = -1.128982E+02 & dv =  6.501820E-01 
;gl0 = 8.700000E+01  & dl = -1.250000E-01
;gb0 = -4.000000     & db = +1.250000E-01
;vlsr=fltarr(256) & gl=fltarr(121) & gb=fltarr(73)
;for i=0,255 do begin & vlsr[i]=v0+float(i)*dv & endfor
;;
;; define galactic longitude
;;
;for j=0,120 do begin 
;    gl[j]=gl0+float(j)*dl 
;    for k=0,72 do begin
;        gb[k]=gb0+float(k)*db       
;     endfor ; k loop
;endfor     ; j loop 
;;
;bzero  = 5.839462E+00 & bscale = 2.109709E-04
;;
;arr=make_array(121,73)
;;
;; Set velocity range. Default is entire range
;vimin=0
;vimax=255
;if keyword_set(vmin) then begin 
;    vimin=min(where(abs(vlsr - vmin) eq min(abs(vlsr - vmin))))
; endif
;if keyword_set(vmax) then begin
;    vimax=min(where(abs(vlsr - vmax) eq min(abs(vlsr - vmax))))
; endif
;;
;for i=0,120 do begin
;    for j =0,72 do begin
;       x=mini[*,i,j] ; grab velocities
;       idx=where(x eq -32768, count) ; identify invalid values
;       spect=float(x)*bscale+bzero ; convert to km/s
;       if count ne 0 then spect[idx]=0 ; set invalid values to 0 (i.e. not on contour) 
;       spect=spect[vimin:vimax] ; select desired velocity range
;       sumspect=total(spect) ; integrate
;       wco=sumspect*dv
;       arr[i,j]=wco
;     endfor
; endfor
;;
;z=where(arr lt 0.000) & arr[z] = 0 ; remove negative values
;mn=min(arr) & mx=max(arr) ; gradient color based only on velocities on plot
;lines=1. & spacing=(mx-mn)/(lines-3.)
;;levels=(mn-spacing)+findgen(lines)*spacing
;levels=40+findgen(lines)*1.5
;colors=findgen(lines)*2.45
;;
;xlab='Galactic Longitude [deg]'
;ylab='Galactic Latitude [deg]'
;;title='Harvard CfA 1.2m Integrated CO'
;title=''
;thick=2.5
;;
;contour,arr,gl,gb,min_value=min,levels=levels,$
;    xrange=[82,78],yrange=[-1.5,2],/xstyle,/ystyle,xtitle=xlab,$
;    ytitle=ylab,title=title,charsize=2.5,charthick=thick,$
;    xthick=thick,ythick=thick,/isotropic,c_colors=!yellow
;
; Add a 50pc scale bar if keyword is passed
if keyword_set(bar) then begin
;   dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012))
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   theta=atan(50./dist)         ; angle in radians
   theta=theta*!radeg ; angle in degrees
   oplotscale,81.75,-1.75,theta,'50 pc',charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
;
; Draw a legend if keyword is passed
;if keyword_set(legend) then begin
;   syms,1,1,1
;   names=['Radio Continuum'] & psym=[0] & colors=[255] & thick=[3]
;   if keyword_set(stars) then begin 
;      names=[[names],'OB stars'] & psym=[[psym],8] & colors=[[colors],!yellow]
;      thick=[[thick],1]
;      redpos=[77.5,-1.74] ; al_legend only plots yellow point. Use this to plot red point
;   endif
;   if keyword_set(hii) then begin 
;      names=[[names],'HII Regions'] & psym=[[psym],8] & colors=[[colors],!blue]
;      thick=[[thick],1]
;      redpos=[77.5,-1.59] 
 ;  endif
 ;  al_legend,names,psym=psym,textcolors=[255],colors=colors,/bottom,$
 ;  background_color=!black,thick=thick,charsize=1.5,charthick=1.5,/right_legend
 ;  syms,1,1.1,1
 ;;  if keyword_set(stars) then begin & plots,redpos,psym=8,color=!red & endif
;endif
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
