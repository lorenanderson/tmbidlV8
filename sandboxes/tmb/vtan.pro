pro vtan,curve=curve,color=color,help=help
;+
; NAME:
;       VTAN
;
;       ==============================================
;       Syntax: vtan,curve=curve,color=color,help=help
;       ==============================================
;
;   vtan  Calculates tangent point velocites for selected 
;   ----  rotation curve and plots it on currently displayed
;         L-V map.  DEFAULT curve is Brandt curve. 
;
;  KEYWORDS   help   - if set gives help 
;             CURVE  - if set chooses which curve to use 
;                      Brandt rotation curve by default. 
;                      curve= 0 Brandt
;                             1 Clemens
;                             2 McClure-Griffiths BEWARE 
;                               valid only for 3 < Rgal < 8kpc
;                             3 Reid 2014 flat curve 
;                               valid for 5 < Rgal < 16 kpc
;                               Ro=8.34 kpc @o=240. km/sec
;             COLOR  - if set sets color of curve.  Use system variables,
;                       e.g. !orange => Default is !cyan
;          
;-
; MODIFICATION HISTORY:
; V6.1 8Feb2010 TMB 
; v7,1 18jun2014 tmb brought up to v7.1 standard
;                    trapped for |Lgal| gt 90.  Added Reid 2014 curve. 
;      22jun2014 tmb added color support
;-

;
on_error,!debug ? 0 : 2
compile_opt idl2
@CT_IN
;
if KeyWord_Set(help)  then begin & get_help,'vtan' & return & endif
color=!white
if ~Keyword_Set(curve) then curve=0
; default colors for curves
case curve of 
           0: color=!magenta
           1: color=!magenta
           2: color=!blue
           3: color=!red
        else:
endcase
; override default colors if keyword passed
if KeyWord_Set(color) then color=color
;color=!d.name eq 'PS' ? !black : !white  ; sets color for PostScript
;                                          and graphics Xterm correctly 

;
R0=8.5d & Theta0=220.d & Omega0=Theta0/R0
if curve eq 3 then begin & R0=8.34d & Theta0=240.d & Omega0=Theta0/R0 & endif ; Reid's new values 
;
; get current plot axes info
;
xmin = !x.crange[0] & ymin=!y.crange[0]
xmax = !x.crange[1] & ymax=!y.crange[1]
;
deja_vu=0
incr=0.1
i=0
for l=ymin,ymax,incr do begin
    lgal=abs(l) & if lgal gt 90. then goto,skip
    RT=R0*sin(lgal*!dtor)
;   pick the rotation curve
    case curve of
                 0: rotcurv_wbb,RT,Theta
                 1: rotcurv_dpc,RT,Theta
                 2: rotcurv_nmg,RT,Theta ; BEWARE valid only for 3<Rgal<8kpc
                 3: rotcurv_flat,RT,Theta
    endcase
    Omega=Theta/RT          
    VT=RT*(Omega-Omega0)
    if l le 0. then VT=-VT
;
    case deja_vu of
                 0: begin & plots,VT,l & deja_vu=1 & end
              else: begin
                    if l ge ymin and l le ymax and VT ge xmin and VT le xmax then $
                    plots,VT,l,color=color,/continue else deja_vu=0
                    end
    endcase
    i=i+1   
skip:
endfor
;
out:
;
@CT_OUT
return
end
