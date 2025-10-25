pro stromgren,sizes,nes,help=help,ps=ps
;+
; NAME: STROMGREN
;       
;        ===================================================================
;        Syntax:stromgren,sizes,nes,$
;             help=help,ps=ps
;        ===================================================================
;
;   stromgren  calculate the number of ionizing photons from radius and
;   ---------    electron density for HII region
;
;
;   KEYWORDS:   sizes - array of sizes
;                 nes - array of electron densities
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
if Keyword_Set(help) then begin & get_help,'stromgren' & return & endif 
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

sizes     = sizes*3.085677e18
ne2       = nes^2
prefactor = (3./(4.*!pi))              
alpha     = (1e-13)

; S*=alpha(4pi/3)ne^2R^3

logNLy    = alog10(alpha*prefactor) + alog10(ne2) + 3*alog10(sizes)

print,logNLy

;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
