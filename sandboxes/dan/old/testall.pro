pro testall,pmmax=pmmax,pmmin=pmmin,xmin=xmin,xmax=xmax,$
            ymin=ymin,ymax=ymax,cl=cl,help=help,ps=ps
;+
; NAME:
;       TESTALL
;
;            =============================================================
;            Syntax: testall,pmmax=pmmax,pmmin=pmmin,xmin=xmin,xmax=xmax,$
;                     ymin=ymin,ymax=ymax,help=help,ps=ps
;            =============================================================
;
;   testall  plot the relationship between either the 
;   ------    distance or the pm velocity (with keyword v)
;             of the OB stars in Cyg OB2
;
;
;   KEYWORDS:
;             HELP - get syntax help
;               PS - creates .ps file 
;
;
; MODIFICATION HISTORY:
;
; V8.0  02  Aug 2016 drr  
;       04  Aug 2016 drr added keyword /mid
;
;-
;

on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'testall' & return & endif
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsAll.dat'
data=' ' 
read_table, fname, data=data, /silent
pmra=data.pmra
pmdec=data.pmdec
rah=data.rah
ram=data.ram
ras=data.ras
decd=data.decd
decm=data.decm
decs=data.decs
;
pm=sqrt(pmra^2+pmdec^2)
ra=tenv(rah,ram,ras)
dec=tenv(decd,decm,decs)
glactc,ra,dec,2000.,gl,gb,1
;
if ~keyword_set(pmmax) then pmmax = max(pm)
if ~keyword_set(pmmin) then pmmin = min(pm)
;
pmrange=where(pm lt pmmax and pm gt pmmin)
ra=ra[pmrange]
dec=dec[pmrange]
pm=pm[pmrange]
gl=gl[pmrange]
gb=gb[pmrange]
;
syms,1,1,1
xtitle='l'
ytitle='b'
if ~keyword_set(xmin) then xmin=79.95
if ~keyword_set(xmax) then xmax=80.4
if ~keyword_set(ymin) then ymin=.5
if ~keyword_set(ymax) then ymax=1
;
plot,gl,gb,psym=8,$
     xrange=[xmax,xmin],yrange=[ymin,ymax],$
     xtitle=xtitle,ytitle=ytitle,$
     charsize=2,charthick=2,thick=2,$
     /xstyle,/ystyle,/isotropic
;
if keyword_set(cl) then clemensvectors
;
if Keyword_Set(ps) then printoff
;
return
end

