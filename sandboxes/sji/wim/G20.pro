;
; Stack G20 alpha transitions data 
;
; load data
ns='/mnt/drang/data/gbt/wim/nsaves/spencer.dat'
nskey='/mnt/drang/data/gbt/wim/nsaves/spencer.key'
attach,3,ns,nskey
freey
setx,2000,6000

;.compile /mnt/drang/idl/tmbidlV8/sandboxes/sji/wim/wimlook
;
; set !lastns if this is the first time.
; *************** MUST SET !LASTNS IF YOU ARE USING /NSAVE
;!lastns = 1591

; run interpolation
;
; line  pol  nsave comments
; ----- --- ------ --------------------------------------
;  H97  xx  1534   reference spectrum
;  H97  yy  1535   reference spectrum
; H103  xx  1522   tracking spectrum
; H103  yy  1523   tracking spectrum
; -------------------------------------------------------
;
; pol xx
;nsavelist  = [1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33]+1499
;nsaveref   = 1534
;nsavetrack = 1522
;nsaveout   = 1554
;
; pol yy
;nsavelist  = [1,3,5,7,9,11,13,15,17,19,21,23,25,27,29,31,33]+1499
;nsaveref   = 1535
;nsavetrack = 1523
;nsaveout   = 1573
;
; Now do Beta transtions: there are 22 : H145b to H122b 
; 
; Only 1 tracking LO so must use H103alpha
;
; line  pol  nsave comments
; ----- --- ------ --------------------------------------
; H122b xx  1244   reference spectrum H122beta
; H122b yy  1245   reference spectrum
; H103  xx  23     tracking spectrum  H103alpha 
; H103  yy  24     tracking spectrum
; -------------------------------------------------------
;
; XX pol
;nsavelist  = [1200,1202,1204,1206,1208,1210,1212,1214,1216,1218,1220,1222,1224]
;nsavelist  = [[nsavelist],1226,1228,1230,1232,1234,1236,1238,1240,1242]+1000
;print,nsavelist
;nsaveref   = 2244 ; H122beta 
;nsavetrack = 23
;nsaveout   = 2272
;
; YY pol
;nsavelist  = [1201,1203,1205,1207,1209,1211,1213,1215,1217,1219,1221,1223,1225]
;nsavelist  = [[nsavelist],1227,1229,1231,1233,1235,1237,1239,1241,1243]+1000
;print,nsavelist
;nsaveref   = 2244+1 ; H122beta 
;nsavetrack = 23+1
;nsaveout   = 2296
;
; run interpolation
;interprrl_rvsys, nsavelist, nsaveref, nsavetrack, nsaveOut=nsaveout, $
;   chMinus=2500, chPlus=2500, /calcChanAlpha

