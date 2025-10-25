pro cygwham,help=help,ps=ps
;+
; NAME: CYGWHAM
;       
;        ===================================================================
;        Syntax:cygwham,colden=colden,stars=stars,hii=hii,log=log,$
;                      xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$  
;                      temp=temp,reverse=reverse,cl=cl,help,ps=ps
;        ===================================================================
;
;   cygwham  try to find column density from CGPS continuum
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
if Keyword_Set(help) then begin & get_help,'cygwham' & return & endif 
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
fname = '/home/danryb/Cygnus/data/WHAM/wham-ss-DR1-v161116-170912-grid.fits'
wham  = mrdfits(fname,0,hdr,status=status,/silent)
;
dl   = -0.25
gl   = (findgen(1440)-720)*dl
ngl  = n_elements(gl)
;
db   = 0.25
gb   = (findgen(720)-360)*db 
ngb  = n_elements(gb)
;
dv   = 2027.58
v    = (findgen(162) - 81)*dv
nv   = n_elements(v)
vkms = v / 1000
;
vrange = where(vkms ge -20 and vkms le 20)
vlo    = min(vrange)
vhi    = max(vrange)
;
;
;
em = make_array(ngl,ngb)
;
for i=0,ngl-1 do begin
   for j=0,ngb-1 do begin
      int     = wham[i,j,vlo:vhi]
      nans    = where(~finite(int))
      nonans  = where(finite(int))
      if n_elements(nans) gt 1 then begin
         int=int[nonans]
      endif else begin
         if nans eq -1 then int=int[nonans]
      endelse
      int     = total(int) * dv
      em[i,j] = int 
   endfor
endfor

print,min(em)
print,max(em)
print,avg(em)
x=em[sort(em)]
print,x[n_elements(x)*95/100]


nlevels = 1000.
spacing = 1.5e+6 / nlevels
levels  = findgen(nlevels) * spacing



contour,em,gl,gb,levels=levels,/fill,$
        xrange=[90,70],yrange=[-10,10],/isotropic,$
        c_colors=findgen(1000)*2/10.










;
; Make a scale bar by creating a contour of levels
;scl=make_array(2,n_elements(em_levels))
;hst=n_elements(em_levels) - 1; highest index
;for i=0,hst do begin & scl[0,i]=em_levels[i] & scl[1,i]=em_levels[i] & endfor
;lab=textoidl('n_{e} [cm^{-3}]')
;;if keyword_set(temp) then begin & lab=textoidl("T_{B} ")+ "[K]" & endif   
;;
;; Plot the scale bar
;position=[.935,.15,.96,.80]
;if (xmin-xmax)-(ymin-ymax) lt 0.1 then position=[.685,.15,.71,.80]
;;if keyword_set(temp) then begin
;;   scl=scl*636.695
;;   em_levels_ne=em_levels*636.695
;;endif
;contour,scl,findgen(2),em_levels,/noerase,title='',xtitle='',ytitle='',$
;        position=position,c_colors=em_colors,levels=em_levels,xticks=1,$
;        xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle;,$
;        yticks=4,yrange=[min(em_levels),max(em_levels)];,ytickv=ticks
;;
;; Write label for scale bar
;xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$;
;       /normal,orientation=270
;;;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;;
return
end
