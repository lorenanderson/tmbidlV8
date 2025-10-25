pro lbvtest,cgps=cgps,np=np,$
            xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            help=help,ps=ps
;+
; NAME: LBVTEST
;       
;        ===================================================================
;        Syntax:lbvtest,colden=colden,stars=stars,hii=hii,log=log,$
;                      xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$  
;                      temp=temp,reverse=reverse,cl=cl,help,ps=ps
;        ===================================================================
;
;   lbvtest  try to find column density from CGPS continuum
;   ----- 
;
;
;   KEYWORDS:  colden - plot the column density (same as colden.pro)
;               stars - plot stars from Kiminki and Wright surveys
;                 hii - plot HII regions  
;                temp - plot brightness temperature instead of column
;                       density
;                 log - plot using logarithmic spacing
;             reverse - draw contours in reverse
;                  cl - use oclstars.pro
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
if Keyword_Set(help) then begin & get_help,'lbvtest' & return & endif 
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
;
dist=1.37e+03
if ~keyword_set(xmin) then xmin=79.200
if ~keyword_set(xmax) then xmax=79.400
if ~keyword_set(ymin) then ymin=0.400
if ~keyword_set(ymax) then ymax=0.550
xlab='Galactic Longitude' & ylab='Galactic Latitude'
;
;
if keyword_set(cgps) then begin
;
   cgps,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,nlevels=100
;
endif
;
if keyword_set(np) then begin
;
   np,xmin=79.25,xmax=80,ymin=.25,ymax=.75
;
endif
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
