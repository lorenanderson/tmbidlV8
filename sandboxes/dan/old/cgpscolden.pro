pro cgpscolden,bar=bar,help=help,ps=ps
;+
; NAME:
;      CGPSCOLDEN
;
;   cgpscolden   Proton density of ionized plasma using
;   ----------   Canadian Galactic Plane Survey continuum emission 
;
;     ==================================================================
;     Syntax: cgpscolden,bar=bar,help=help,ps=ps
;     ==================================================================
;
;     KEYWORDS     bar    -  plot 50pc scale bar
;                  help   -  gives this help
;                  ps     -  creates a PostScript file
;
;                  
;-
; V8.0 28 Oct 2016  drr  
;                    
;-
;
on_error,!debug ? 0 : 2
if keyword_set(help) then begin & get_help,'cgpscob2' & return & endif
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
levels=findgen(75)*13.34+5
;
xlab='Galactic longitude' & ylab='Galactic Latitude' & size=2.5 & thick=2.5
contour,reg1,l1,b1,xrange=[83,77],yrange=[-2,2],/xstyle,/ystyle,/isotropic,$
    levels=levels,xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick,$
    ythick=thick,xthick=thick,thick=2.0,c_color=!white,c_thick=2.0
contour,reg2,l2,b2,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0
contour,reg3,l3,b3,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0
contour,reg4,l4,b4,levels=levels,/overplot,thick=2.0,c_color=!white,c_thick=2.0
;
; Draw visible (white) axes if printed to a postscript file
if keyword_set(ps) then begin
  axis,xaxis=0,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,xaxis=1,xrange=[-2,2],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,yaxis=0,xrange=[83,77],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
  axis,yaxis=1,xrange=[-2,2],xtitle='',/xstyle,color=!white,xminor=10,$
       xtickname=replicate(' ', 7)
endif
;
;lidx1=where(l1 gt 77 and l1 lt 78) & lmin1=min(lidx1) & l1=l1[lidx1] & ln1=n_elements(l1)
;bidx1=where(b1 gt 0. and b1 lt 2.) & bmin1=min(bidx1) & b1=b1[bidx1] & bn1=n_elements(b1)
;lidx2=where(l2 gt 77 and l2 lt 78) & lmin2=min(lidx2) & l2=l2[lidx2] & ln2=n_elements(l2)
;bidx2=where(b2 gt -2 and b2 lt 0.) & bmin2=min(bidx2) & b2=b2[bidx2] & bn2=n_elements(b2)
;lidx3=where(l3 gt 78 and l3 lt 83) & lmin3=min(lidx3) & l3=l3[lidx3] & ln3=n_elements(l3)
;bidx3=where(b3 gt 0. and b3 lt 2.) & bmin3=min(bidx3) & b3=b3[bidx3] & bn3=n_elements(b3)
;lidx4=where(l4 gt 78 and l4 lt 83) & lmin4=min(lidx4) & l4=l4[lidx4] & ln4=n_elements(l4)
;bidx4=where(b4 gt -2 and b4 lt 0.) & bmin4=min(bidx4) & b4=b4[bidx4] & bn4=n_elements(b4)
;

; Assume pure Hydrogen, i.e. n_p=n_e 
; Also assume optically thin case, i.e. tau << 1
; Use T_e=10^4 K as approximate electron temperature of HII regions
T_e=1e4


; Add a 50pc scale bar if keyword is passed
if keyword_set(bar) then begin
;   dist=1.4e+03 ; distance to Cyg OB2 in pc (Rygl et al. (2012))
;   dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
   dist=1.37e+03
   bar=bar/!radeg
   pc=dist*tan(bar) ; angle in radians
   pclab=strtrim(string(pc,format='(f5.2)'),1)
   bar=bar*!radeg ; angle in degrees
   oplotscale,81.75,-1.75,bar,pclab,charsize=1.5,charthick=2.0,thick=2.0,color=!white
endif
;
;
if Keyword_Set(ps) then printoff
;  
!x.crange=oldxcrange
;
return        
end
