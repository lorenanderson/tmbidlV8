pro bigstrom,radius=radius,help=help,ps=ps
;+
; NAME: BIGSTROM
;       
;        ===================================================================
;        Syntax:bigstrom,radius=radius,help=help,ps=ps
;        ===================================================================
;
;   bigstrom  Show log(S*) vs ne
;   -------- 
;
;
;   KEYWORDS:   strom - make calculation using S*, assuming Stromgren sphere
;                  em - make calculation using EM, from CGPS data
;           cygcenter - define the (gl,gb) center as ~ (80.22,0.78),
;                          the nominal center
;          pathlength - set the path length, in pc
;                file - print stars in cavity to file
;                vary - make a plot of ne for various path lengths  
;                help - gives this help
;                  ps - make a PostScript file (only for vary keyword)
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
if Keyword_Set(help) then begin & get_help,'bigstrom' & return & endif 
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
if ~keyword_set(radius) then radius=80.
pc2cm   = 3.08560e+18
radius  = radius * pc2cm
;
alpha   = 3e-13
log_rhs = alog10(4*!pi*alpha/3) + 3 * alog10(radius)
;
n_e     = findgen(200)+1
logS    = alog10(n_e) * 2 + log_rhs
;
xtitle=textoidl('n_e')
ytitle=textoidl('log S_{total}')
;
plot,n_e,logS,xrange=[0,200],/xstyle,/ystyle,$
     xtitle=xtitle,ytitle=ytitle,thick=2.5,charsize=2.5,$
     charthick=2.0
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
