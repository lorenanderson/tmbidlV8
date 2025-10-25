;
; batch file to produce nice plot of WIM source G45
; this code plots three spectra: RRL WIM, Arecibo HI, and GRS 13CO
;
; load sji data
ns=   '/mnt/drang/data/gbt/wim/nsaves/spencer.dat'
nskey='/mnt/drang/data/gbt/wim/nsaves/spencer.key'
attach,3,ns,nskey 
;
flagstate=!flag    ; need to supress reshow with using smov
flagoff
;
getns,2094         ; G20 X+Y smoothed average
copy,0,5           ; copy to new buffer for comparison
freexy
velo
setx,-75,200
sety,-2,10
hdroff
;
figname='/mnt/drang/idl/tmbidlV8/sandboxes/sji/wim/G45_Halpha.ps'
printon,figname
bw 
xx,charsize=2.
zline
;
tag,'SJI G45', 0.825,0.70,size=3.5,thick=3.5,align='C'
msg='<Hn'+textoIDL("\alpha")+'>'
tag,msg,0.825,0.65,size=3.,thick=3.,align='C'
msg=textoidl("T_A in mK")
tag,msg,0.825,0.60,size=1.5,thick=2.,align='C'
;
clr 
;
; load tmb data
;
ns=   '/mnt/drang/data/gbt/wim/nsaves/bania.dat'
nskey='/mnt/drang/data/gbt/wim/nsaves/bania.key'
attach,3,ns,nskey
;
getns,667
reshow,color=!red
;
tag,'TMB G45',0.825,0.5,size=3.,thick=2.,align='C',color=!red
msg=textoidl("T_A in mK")
tag,msg,0.825,0.47,size=1.5,thick=2.,align='C',color=!red
;
; get difference between two X+Y smoothed averages
;
minus,5,0
reshow,color=!magenta
;
tag,'MINUS',0.825,0.37,size=3.,thick=2.,align='C',color=!magenta
msg=textoidl("\delta T_A in mK")
tag,msg,0.825,0.34,size=1.5,thick=2.,align='C',color=!magenta 
;
; flag 0 km/s LSR
clr=!white
if !d.name eq 'PS' then clr=!black 
flag,0.,/no,color=clr
; flag terminal velocity: 67.7 km/s, avg of wbb,dpc,nmg curves
;flag,67.7,/no,color=clr
;
printoff
;
!flag=flagstate
