 pro mt91,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            hii=hii,help=help,ps=ps
;+
; NAME: MT91
;       
;              =========================================================
;              Syntax:mt91,hii=hii,stars=stars,$
;                              xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$   
;                              help=help,ps=ps
;              =========================================================
;
;   mt91    Make a pretty map of Cyg OB2/CygX
;   -------
;
;   KEYWORDS:   hii - plot WISE HII regions
;             stars - plot stars from Wright et al. (2015)
;              xmin - define minimum Galactic longitude (deg)
;              xmax - define maximum Galactic longitude (deg)
;              ymin - define minimum Galactic latitude (deg)
;              ymax - define maximum Galactic latitude (deg)
;              near - only plot the stars near the bowshock
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 28 Aug 2017
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'mt91' & return & endif 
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
if ~keyword_set(xmin) then begin & xmin=79 & endif
if ~keyword_set(xmax) then begin & xmax=81 & endif
if ~keyword_set(ymin) then begin & ymin=0 & endif
if ~keyword_set(ymax) then begin & ymax=2 & endif
;
; Read and plot stars from Wright et al 2015 in MT91
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, fname, data=data, /silent
mt91=data.mt91
nw=n_elements(mt91)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
masses=data.mass
;                             
masses=masses[where(masses gt 0)]
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
;
onplot=where(glongw ge xmin and glongw le xmax and $
             glatw ge ymin and glatw le ymax)
non=n_elements(onplot)
mt91=mt91[onplot]
sptype=sptype[onplot]
masses=masses[onplot]
glongw=glongw[onplot]
glatw=glatw[onplot]
;
print,"There are",non," stars on the plot"
for i=0,non-1 do begin
   fmt='(i4,2x,f7.3,2x,f7.3,2x,a10,2x,f5.2)'
   print,mt91[i],glongw[i],glatw[i],sptype[i],masses[i],format=fmt
endfor
;
syms,1,1,1
plot,glongw,glatw,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
     /xstyle,/ystyle
;
; Read and plot WISE HII regions on contour
if keyword_set(hii) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   if keyword_set(vhiimax) or keyword_set(vhiimin) then begin
      if ~keyword_set(vhiimin) then vhiimin=min(vlsr)
      if ~keyword_set(vhiimax) then vhiimax=max(vlsr)
      v_in=where(vlsr le vhiimax and vlsr ge vhiimin)
      glong=glong[v_in]
      glat=glat[v_in]
      vlsr=vlsr[v_in]
   endif
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg]
   if cyg ge 0 then begin 
      syms, 1, 1.5, 1
      oplot, glong, glat, psym=8, color=!magenta
      syms, 1, 1, 1
      oplot, glong, glat, psym=8, color=!blue
   endif
endif
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
