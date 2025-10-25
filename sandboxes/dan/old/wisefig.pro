pro wisefig,stars=stars,hii=hii,log=log,$
         xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
         lines=lines,temp=temp,help=help,ps=ps
;+
; NAME: WISEFIG
;       
;        ===================================================================
;        Syntax:wisefig,colden=colden,stars=stars,hii=hii,log=log,$
;                      xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$  
;                      temp=temp,help,ps=ps
;        ===================================================================
;
;   wisefig  try to find column density from WISEFIG continuum
;   ----- 
;
;
;   KEYWORDS:  colden - plot the column density (same as colden.pro)
;               stars - plot stars from Kiminki and Wright surveys
;                 hii - plot HII regions  
;                temp - plot brightness temperature instead of column
;                       density
;                 log - plot using logarithmic spacing 
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 12 July 2016 drr
;      13 July 2016 drr added keywords hi, h2, and whii
;      10 July 2017 drr added keyword log   
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'wisefig' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff
;
; Plot IR measurements from Spitzer
;
file1 = '/data/dan/Spitzer/I1_cygnus_2.4.fits' ; 3.6um
file2 = '/data/dan/Spitzer/I2_cygnus_2.4.fits' ; 4.5um
file3 = '/data/dan/Spitzer/I3_cygnus_2.4.fits' ; 5.8um
file4 = '/data/dan/Spitzer/I4_cygnus_2.4.fits' ; 8.0um
file5 = '/data/dan/Spitzer/M1_cygnus_2.4.fits' ; 24um
i1 = mrdfits(file1,0,hdr,status=status,/silent)
i2 = mrdfits(file2,0,hdr,status=status,/silent)
i3 = mrdfits(file3,0,hdr,status=status,/silent)
i4 = mrdfits(file4,0,hdr,status=status,/silent)
m1 = mrdfits(file5,0,hdr,status=status,/silent)
;
l=findgen(9447)
b=findgen(9684)
l0=308.0
b0=40.5
dl=-0.001333333333333
db=0.001333333333333
l=l*dl+l0
b=b*db+b0
;
contour,i1,l,b,/fill
;contour,i2,l,b,/overplot,/fill
;contour,i3,l,b,/overplot,/fill
;contour,i4,l,b,/overplot,/fill
;contour,m1,l,b,/overplot,/fill
;   
;
;
; Fix axes
;axis,xaxis=0,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
;axis,xaxis=1,xrange=[xmax,xmin],xtickname=replicate(' ', 7),xtitle='',xthick=2.5,/xstyle
;axis,yaxis=0,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle
;axis,yaxis=1,xrange=[ymax,ymin],ytickname=replicate(' ', 7),ytitle='',ythick=2.5,/ystyle

;

if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
