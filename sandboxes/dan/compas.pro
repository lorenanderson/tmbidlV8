 pro compas,help=help,ps=ps
;+
; NAME: COMPAS
;       
;        ================================================================
;        Syntax:compas,help=help,ps=ps
;         ================================================================
;
;   compas   plot the positions of OB stars using proper motions from 
;   ------        Wright et al 2016 and the method used in the Comeron &
;                 Pasquali paper   
;
;   KEYWORDS:  help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;     May 2018 drr
; 
; V8.0 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'compas' & return & endif 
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
; Set x and y ranges
if ~keyword_set(xmin) then begin & xmin=82 & endif
if ~keyword_set(xmax) then begin & xmax=82.75 & endif
if ~keyword_set(ymin) then begin & ymin=2 & endif
if ~keyword_set(ymax) then begin & ymax=2.75 & endif
;
imgname='/home/danryb/Cygnus/images/Spitzer/bowshock/compas.tiff'
img=read_tiff(imgname,orientation=a)
img=img[0:2,*,*]
imgxmin=81.9 & imgxmax=83.2 & imgymax=1.4 & imgymin=2.8
;
xlab='Galactic Longitude'
ylab='Galactic Latitude'
size=2.5 & thick=2.5
x=findgen(10) & y=x*x
x=findgen(1) & y=findgen(1)
syms,1,0,0
xtickinterval=0.2
ytickinterval=0.2
plot,x,y,xrange=[xmax,xmin],yrange=[ymin,ymax],$
     /isotropic,/xstyle,/ystyle,$
     xtitle=xlab,ytitle=ylab,charsize=size,charthick=thick,$
     xtickinterval=xtickinterval,ytickinterval=ytickinterval
;
oplotimage,img,imgxrange=[imgxmax,imgxmin],imgyrange=[imgymin,imgymax]
axis,xaxis=0,xrange=[xmax,xmin],$
     xtitle='',/xstyle,color=!white,$
     xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 10)
axis,xaxis=1,xrange=[xmax,xmin],$
     xtitle='',/xstyle,color=!white,$
     xminor=10,xthick=2.0,$
     xtickname=replicate(' ', 10)
axis,yaxis=0,yrange=[ymin,ymax],$
     ytitle='',/xstyle,color=!white,$
     yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 10)
axis,yaxis=1,yrange=[ymin,ymax],$
     ytitle='',/xstyle,color=!white,$
     yminor=10,ythick=2.0,$
     ytickname=replicate(' ', 10)
;   
;
;
mura  = -0.4 ; mura*cos(delta)
mudec = 1.3
ra    = tenv(20,33,36.079)
dec   = tenv(43,59,07.38)
;
glactc_pm,ra,dec,mura,mudec,2000,gl,gb,mugl,mugb,1,/mustar
;
U = 7       ; km/s
V = 14      ; km/s
W = 7       ; km/s
A = 12.5    ; km/s/kpc
B = -12.5   ; km/s/kpc
D = 1.37    ; kpc
;
gl = gl/!radeg
gb = gb/!radeg
;
mu_l_cosb0 = 0.211 * (A * cos(2 * gl) * cos(gb) $
                      + B * cos(gb) + $
                      (U/D) * sin(gl) - $
                      (V/D) * cos(gl))
mu_b0      = 0.211 * (-1. * A * sin(2 * gl) * sin(gb) * cos(gb) + $
                      (U/D) * cos(gl) * sin(gb) + $
                      (V/D) * sin(gl) * sin(gb) - $
                      (W/D) * cos(gb))
;
delta_mu_l_cosb = mugl * cos(gb) -  mu_l_cosb0
delta_mu_b      = mugb - mu_b0
;
;
gl=gl*!radeg
gb=gb*!radeg

syms,1,2,1
oplot,[gl],[gb],color=!black,psym=8

arrowgl=gl+mugl*.06
arrowgb=gb+mugb*.06
arrow,gl,gb,arrowgl,arrowgb,/data,color=!black

arrowglcp=gl+delta_mu_l_cosb*.06
arrowgbcp=gb+delta_mu_b*.06
arrow,gl,gb,arrowglcp,arrowgbcp,/data,color=!black
;
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
