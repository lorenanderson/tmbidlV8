;
; Stack G45 alpha transitions data 
;
; load data
ns='/mnt/drang/data/gbt/wim/nsaves/spencer.dat'
nskey='/mnt/drang/data/gbt/wim/nsaves/spencer.key'
attach, 3, ns, nskey
freey
;
; set !lastns if this is the first time.
; *************** MUST SET !LASTNS IF YOU ARE USING /NSAVE
!lastns = 2072

; run interpolation    CRAP BELOW IS NOT FOR THE ALPHA TRANSITION
;                       TMB THE MORON EDITED IT WHILST HE SHODUANOT
; line  pol  nsave comments
; ----- --- ------ --------------------------------------
; H97   xx  2034   reference spectrum
; H97   yy  2035   reference spectrum
; H103  xx  2022   tracking spectrum
; H103  yy  2023   tracking spectrum
; -------------------------------------------------------
;

; pol xx
;nsavelist  = [1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33]+1999
;nsaveref   = 2034
;nsavetrack = 2022
;nsaveout   = 2054
;
; pol yy
;nsavelist  = [1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33]+2000
;nsaveref   = 2034+1
;nsavetrack = 2022+1
;nsaveout   = 2073
;
; Beta transitions.  Must use H103alpha for nsavetrack ? only 1 tracking LO 
;
; line  pol  nsave comments
; ----- --- ------ --------------------------------------
; H122b xx  2244   reference spectrum
; H122b yy  2245   reference spectrum
; H103a xx  23     tracking spectrum
; H103a yy  24     tracking spectrum
; -------------------------------------------------------
; XX pol 
;nsavelist  = [2200,2202,2204,2206,2208,2210,2212,2214,2216,2218,2220,2222,2224]
;nsavelist  =[[nsavelist],2226,2228,2230,2232,2234,2236,2238,2240,2242,2244]
;print,nsavelist
;nsaveref   = 2244 ; H122beta
;nsavetrack = 23
;nsaveout   = 700
;
; YY pol
;
;nsavelist  = [2200,2202,2204,2206,2208,2210,2212,2214,2216,2218,2220,2222,2224]
;nsavelist  =[[nsavelist],2226,2228,2230,2232,2234,2236,2238,2240,2242,2244]+1
;print,nsavelist
;nsaveref   = 2244+1 ; H122beta
;nsavetrack = 23+1
;nsaveout   = 800
;
; run interpolation
interprrl_rvsys, nsavelist, nsaveref, nsavetrack, nsaveOut=nsaveout, chMinus=2500, chPlus=2500, /calcChanAlpha

