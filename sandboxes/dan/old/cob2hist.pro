pro cob2hist,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,box=box,vmin=vmin,vmax=vmax,$
             vel=vel,help=help,ps=ps
;+
; NAME:
;      COB2HIST
;
;   cob2hist   Create a histogram showing the velocity distribution of 
;   --------   OB stars and HRDS HII regions (from WISE catalog) in
;              Cygnus OB2
;
;
;
;     ================================
;     Syntax: cob2hist,help=help,ps=ps
;     ================================
;
;
;   KEYWORDS:  help - gives this help
;              ps   - creates .ps file 
;
;-
; V8.0 25 July 2016  drr
;    
;                    
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
oldxcrange=!x.crange
;
if keyword_set(help) then begin & get_help,'cob2hist' & return & endif
;
if Keyword_Set(ps) then printon
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
vels=[]
;
; Table of velocities for stars in Kiminki paper, with positions 
;   as listed in Wright et al 2015
fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91=data.mt91
n=n_elements(mt91)
vavg=data.vavg 
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glong, glat, 1
;
vels=[[vels],vavg]
;
; Read and plot WISE HII regions on contour
fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
read_table, fname, data=data, /silent
glong=data.glong
glat=data.glat
vlsr=data.vlsr
neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
;
cyg=where(glong gt 77.000 and glong lt 83.000 and glat gt -2.000 and glat lt 2.000)
glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg] 
real=where(vlsr gt -900) & vlsr=vlsr[real]
;
;vels=[[vels],vlsr]
;
plothist,vels,bin=5.0
cghistoplot,vels
;
if Keyword_Set(ps) then printoff
;
!x.crange=oldxcrange
;
return
end
