pro ebhiscont,help=help,ps=ps
;+
; NAME: EBHISCONT
;       
;        =================================
;        Syntax: ebhiscont,help=help,ps=ps
;        =================================
;
;   ebhiscont  HI EBHIS full sky ananlysis: produces an RA-DEC map of 
;   ---------  HI for approximately a 20x20 degree region of sky
;              centered at ra=310 deg, dec=40 deg, thus covering the
;              Cygnus X region, centered near Cyg OB2
;
;
;   KEYWORDS:  help - gives this help
;              ps   - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 24 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ebhiscont' & return & endif 
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
;
fname='/data/hi/ebhis/CAR_C16.fit'
ebhis=mrdfits(fname,0,hdr,status=status,/silent)
; 
; define ra, dec, and velocity arrays
;

ra0=310. & dra=.0542733333333333 & ra=findgen(407)-202.5 & ra=reverse(ra) & ra=ra*dra+ra0
dec0=29.0 & ddec=.0542733333333333 & dec=findgen(407) & dec=dec0+dec*ddec
v=findgen(945) & v=v-741.921630003202 & dv=1288.21496912415 & v=v*dv
;
whi=make_array(407,407)
;
for i=0,406 do begin ; ra loop
    for j=0,406 do begin; dec loop
        int=ebhis[i,j,*] ; grab intensity at point
        int=total(int) ; integrate
        whi[i,j]=int ; store integrated HI intensity in whi
    endfor ; close dec loop 
endfor ; close ra loop
;
lines=60 & spacing=120
levels=findgen(lines)*spacing -30
colors=fltarr(lines)
colors[0:5]=!purple & colors[5:12]=!blue & colors[13:20]=!green
colors[21:29]=!yellow & colors[30:39]=!orange & colors[40:59]=!red
;
xlab='RA [deg]' & ylab='Dec [deg]'
title='EBHIS Integrated HI Emission Contour'
ra=reverse(ra)
contour,whi,ra,dec,levels=levels,c_colors=colors,xtitle=xlab,ytitle=ylab,$
   title=title,/xstyle,/ystyle,charsize=2.5,charthick=2.5,xthick=2.5,ythick=2.5
;
If Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
