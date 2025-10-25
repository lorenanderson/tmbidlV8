pro vegasLook,rec_no
;+
; NAME:
;       VEGASLOOK
;
;            ===========
;            Syntax: VEGASLOOK, Record_number 
;            ===========
;
;   vegaslook  looks at VEGAS TP PS data in record space
;   ---------  assumes all fitting inputs are set
;                
;              setx,2000,6000  !nfit=5 
;              nrset=3,[2000,2550,3140,3740,4445,6000]
;
; MODIFICATION HISTORY:
; V6.1 TMB 12feb2010
;
;-
fetch,rec_no 
mk
dcsub
flagoff & smo,3 & flagon
scaley 
nrset,3,[2000,2550,3140,3740,4445,6000]
bbb,5,/no
zline
!ngauss=1 & !bgauss=3675 & !egauss=4570 
g
;
return
end
