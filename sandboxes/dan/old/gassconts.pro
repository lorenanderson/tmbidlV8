pro gassconts,help=help;,glong,glat,help=help,ps=ps
;+
; NAME: GASSCONTS
;       
;        =================================
;        Syntax: gassconts,help=help,ps=ps
;        =================================
;
;   gassconts      HI GASS survey hown in a ZEA projection 
;                  centered on the south celestial pole
;   ---------      
;
;   KEYWORDS:      /help   gives help
;                  /ps     creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21 June 2016 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;

if Keyword_Set(help) then begin & get_help,'gassconts' & return & endif 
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
fname='/data/hi/gass/GASS_1st_release_rms.fits'
gass=mrdfits(fname,0,hdr,status=status,/silent)
; 
; define ra and dec
;
delta_ra=-6.666666666667e-02 
ra=findgen(2502)*delta_ra
delta_dec=-6.666666666667e-02 & dec0=-9e01
dec=findgen(2501)*delta_dec + dec0
;
idx=where(finite(gass) ne 1) & gass[idx]=0
;
levels=findgen(24)*0.004
colors=fltarr(24)
colors[0:4]=!yellow & colors[5:8]=!purple
colors[9:12]=!blue & colors[13:16]=!green
colors[17:20]=!orange & colors[21:23]=!red
contour,gass,ra,dec,levels=levels,c_colors=colors,/xstyle,/ystyle
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
