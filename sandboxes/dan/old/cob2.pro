pro cob2,stars=stars,wise=wise,multi=multi,xmin=xmin,xmax=xmax,$
         ymin=ymin,ymax=ymax,ptsize=ptsize,id=id,help=help,ps=ps
;+
; NAME:
;       COB2
;
;            ====================================================================
;            Syntax: cob2,stars=stars,wise=wise,multi=multi,xmin=xmin,xmax=xmax,$
;                  ymin=ymin,ymax=ymax,ptsize=ptsize,help=help,ps=ps
;            ====================================================================
;
;   cob2  procedure to plot stars in the CygOB2 region
;   ----   
;
;   KEYWORDS:
;             HELP   - get syntax help
;             PS     - create a postscript file
;             XMIN   - set minimum Galactic longitude
;             XMAX   - set maximum Galactic longitude
;             YMIN   - set minimum Galactic latitude
;             YMAX   - set maximum Galactic latitude
;             PTSIZE - set size of points
;             WISE   - plot WISE_HII_V1.3_HRDS points 
;             STARS  - plot CygOB2 stars
;             MULTI  - plot both stars and WISE HII regions
;
; MODIFICATION HISTORY:
;
; Daniel Rybarczyk  11/15/2015
; Daniel Rybarczyk  02/02/2016
; Daniel Rybarczyk  02/06/2016
; Daniel Rybarczyk  02/12/2016
; Daniel Rybarczyk  02/16/2016
;-
;

on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'cob2' & return & endif

;fname = '/as312/idl/data/cygnusOB2.dat' & data = ' '
;fname='/home/danryb/Cygnus/data/cygnusOB2.dat' & data=' '
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '   
read_table, fname, data=data, /silent
mt91=data.mt91
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
num = n_elements(rah)
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glong = fltarr(num) & glat = fltarr(num)
glactc, ra, dec, 2000., glong, glat, 1

if ~keyword_set(xmin) then begin & xmin=min(glong)-.05 & endif
if ~keyword_set(xmax) then begin & xmax=max(glong)+0.05 & endif
if ~keyword_set(ymin) then begin & ymin=min(glat)-0.05 & endif
if ~keyword_set(ymax) then begin & ymax=max(glat)+0.05 & endif 
if ~keyword_set(ptsize) then begin & ptsize=0.8 & endif

oldpmulti=!p.multi
oldpos=!p.position
olderase=!p.noerase
pos_stars=[0.10,0.60,0.90,0.90] & pos_wise=[0.10,0.10,0.90,0.40]

ylab = 'Galactic Latitude'
xlab = 'Galactic Longitude'
title = 'CygOB2 Galactic Latitude and Longitude'

w=where(strmatch(sptype, '*W*') eq 1)
syms, 1, ptsize, 1

;set axes so !x and !y are valid
;erase axes, later to replace with identical axes using AXIS procedure

plot, glong[w], glat[w], xrange = [xmax, xmin], yrange = [ymin, ymax]
erase

;use keyword_set(ps) after initial plot is erased
;only plot using AXIS procedure will produce a postscript file 'CygOB2plot'

if Keyword_Set(ps) then printon 
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase

;set axes identical to initial plot procedure

axis, xaxis=0, xrange=[xmax,xmin], xtitle=xlab, $
      charsize=1.25,charthick=1.75, /xstyle
axis, xaxis=1, xrange=[xmax,xmin], xtickname=replicate(' ', 7),$
    xtitle=title, charsize=1.75, charthick=2.25, /xstyle
axis, yaxis=0, yrange=[ymin,ymax], ytitle=ylab, charsize=1.25,$
      charthick=1.75, /ystyle
axis, yaxis=1, yrange=[ymin,ymax], ytickname=replicate(' ', 7), /ystyle

if keyword_set(multi) then begin 
   erase 
   !p.multi=[0,1,2]
   !p.position=pos_stars
   !p.noerase=1
   syms, 1, ptsize, 0
   plot, glong[w], glat[w], xrange=[xmax, xmin], yrange=[ymin, ymax],$
         title=title, ytitle=ylab, xtitle=xlab, charsize=1.25, psym=8
endif
   

x='There are '
y= ' stars on the stars plot'
z=0
fmt='(a9,1x,i4,2x,a8,1x,a26)'

if keyword_set(stars) or keyword_set(multi) then begin
sort=['W*','D', 'A', 'N','O3*','O4*','O5*','O6*','O7*','O8*','O9*','I',$
      'B0*','E','L','R','B1*','Y','B','A','B2*','B3*','B4*','B5*']
for i=0,5 do begin
 case i of 
    0: begin & clr=!red   & syms, 1, ptsize, 0 & type='W'        & end
    1: begin & clr=!green & syms, 2, ptsize, 0 & type='O3 to O6' & end
    2: begin & clr=!blue  & syms, 3, ptsize, 0 & type='O7 to O9' & end
    3: begin & clr=!red   & syms, 1, ptsize, 1 & type='B1'       & end
    4: begin & clr=!blue  & syms, 2, ptsize, 1 & type='B2'       & end
    5: begin & clr=!green & syms, 3, ptsize, 1 & type='B3 to B5' & end
    else: begin & end
    endcase
 w=where(strmatch(sptype,sort[4*i]) or strmatch(sptype,sort[4*i+1]) $
    or strmatch(sptype,sort[4*i+2]) or strmatch(sptype,sort[4*i+3]) $
    and glong gt xmin and glong lt xmax and glat gt ymin AND glat lt ymax) 
 n=n_elements(w)
 z=z+n
 print,x,n,type,y,format=fmt
 plots,glong[w],glat[w],psym=8,color=clr
endfor
endif

type=' total'
print, x,z,type,y,format=fmt

if keyword_set(multi) then begin
   !p.position=[0.1,0.1,0.9,0.45]
endif


if keyword_set(id) then begin
   onplot=where(glong gt xmin and glong lt xmax and $
                glat gt ymin and glat lt ymax)
   print,mt91[onplot]
endif

;fname= '~/idl/data/WISE_hii_V1.3_hrds.dat' & data = ' '
fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
read_table, fname, data=data, /silent
glong=data.glong
glat=data.glat
vlsr=data.vlsr
valid=where(data.vlsr gt -900.) & glong=glong[valid] & glat=glat[valid] & vlsr=vlsr[valid]
neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
vlsr=vlsr[cyg]
num=n_elements(cyg)
if keyword_set(multi) then begin 
   plot, glong[w], glat[w], xrange=[xmax, xmin], yrange=[ymin, ymax],$
         title=title, ytitle=ylab, xtitle=xlab, charsize=1.25
endif
;
if keyword_set(wise) or keyword_set(multi) then begin
   syms, 1, ptsize, 1
   plots, glong[cyg], glat[cyg], psym=8, color=!magenta
   z=' HII Regions on the WISE  plot'
   fmt='(a9,1x,i4,a37)'
   print,x,num,z,format=fmt
   n=n_elements(vlsr)
   for i=0,n-1 do begin
       print,'VLSR='+strtrim(string(vlsr[i]),1)+'km/s'
   endfor
endif
if Keyword_Set(ps) then printoff
;
!p.multi=oldpmulti
!p.position=oldpos
!p.noerase=olderase
;
!x.crange=oldxcrange
;
return
end

