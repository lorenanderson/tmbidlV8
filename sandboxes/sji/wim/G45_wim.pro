;
; batch file to produce nice plot of loren's reductin of WIM source G45
;
; load data
ns=   '/mnt/drang/data/gbt/wim/nsaves/spencer.dat'
nskey='/mnt/drang/data/gbt/wim/nsaves/spencer.key'
attach,3,ns,nskey 
;
flagstate=!flag                 ; need to supress reshow with using smov
flagoff
;
figname='/mnt/drang/data/gbt/wim/figures/G45_wim_sji'
printon,figname
bw 
getns,2094                     ; TMB reduction
time=!b[0].tintg/3600. &
print,'TMB tintg',time         ; integration time in hours = 183.3
smov,1
velo 
setx,-50,200 & sety,-1,5
hdroff
xx,charsize=2.
zline 
;
tag,'G45', 0.825,0.7,size=3.5,thick=3.5,align='C'
;tag,'GBT VEGAS',0.75,0.65,size=2.,thick=2.,align='C'
msg='<Hn'+textoIDL("\alpha")+'>'
tag,msg,0.825,0.6,size=2.5,thick=3.,align='C'
;
; flag 0 km/s LSR
clr=!white
if !d.name eq 'PS' then clr=!black 
flag,0.,/no,color=clr
printoff
clr
