pro acsLook,rec_no
;+
; NAME:
;       ACSLOOK
;
;            ==============================
;            Syntax: ACSLOOK, Record_number 
;            ==============================
;
;   acslook  looks at ACS TP PS data in record space
;   -------  currently hardwired to look at H91alpha 
;                
;              setx,1500,2500  !nfit=5 
;              nrset=3,[2000,2550,3140,3740,4445,6000]
;
; MODIFICATION HISTORY:
; V8.0 TMB 06aug2015
;
;-
fetch,rec_no 
sampler=string(!b[0].proc_id)
tsys=!b[0].tsys_off
;
dcsub
flagoff & smo,3 & flagon
scaley 
nrset,4,[1500,1675,1820,1955,2145,2155,2275,2500]
bbb,5,/no
zline
!ngauss=1 & !bgauss=1950 & !egauss=2150
g
;
print,sampler,tsys
;
return
end
