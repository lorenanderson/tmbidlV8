pro csvgrs,help=help,covel=covel,codata=codata,grsname=GRSname
;+
; NAME: CSVGRS
;       
;
; ==================================================================
; Syntax: csvgrs,help=help,covel=covel,codata=codata,grsname=grsname
; ==================================================================
;
;   csvgrs Creates CSV file for GRS 13CO spectra associate
;   ------ with IGPS HI data (VGPS here)
;
;   KEYWORDS: /help   gives help
;             covel   GRS CO LSR velocities for output 
;             codata  GRS CO Tmb intensities for output 
;             grsname string with galactic position embedded
;                     used to generate a Linux file name for this
;                     line of sight 
;
;-
; MODIFICATION HISTORY:
;
; nov2021 tmb/sji creation 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'csvgrs' & return & endif 
;
; Test for one record
rec=123
;
hico,rec,grsname=grsname,covel=covel,codata=codata
;
; use souce position for CO spectrum file name
dir='/mnt/drang/grs/data/vgps/'
fname=dir+grsname+'.csv'        
;
header=['lsrCO','TmbCO']
write_csv,fname,covel,codata,header=header
;
vgpsco=read_csv(fname,header=header,count=kount)
;
print,fname,kount
print,header
print,covel,codata
;
return
end
