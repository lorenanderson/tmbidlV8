pro qqq,help=help,vlsr,spec,rms
;+
; NAME: qqq
;       
;
; ========================================================
; Syntax: qqq,help=help,vlsr,spec,rms 
; ========================================================
;
;   qqq  learn about CSV files 
;   --- 
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; 03nov2021 tmb/sji
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'qqq' & return & endif 
;
;  TMBIDL format output file
;outname='/mnt/drang/data/hi/igps_tmbidl/VGPS_HI.dat'
;openw,lun,outname,/get_lun
;  HI data for input 
fname='/mnt/drang/data/hi/igps_spectra/' ; 32 chars
; 'fname' is the directory with IGPS.  Find all the VGPS data
; 'files' are VGPS aka MOS data with fully qualified file names
; restore cwd status after search
spawn,'pwd',cwd
cd,fname
files=file_search('*MOS*',count=fkount,/fully_qualify_path)
print & print,'There are ',fkount,' VGPS HI files'
cd, cwd 
;   sfile=fname+'G029.000+00.084_MOS_029_cont.Tb.fits.txt'
;   sfile=fname+'G028.656+00.491_MOS_029_cont.Tb.fits.txt'
;

kount=0
;for i=0,fkount-1 do begin
for i=5,5 do begin
kount=kount+1
sfile=files[i]
;
Gname=strmid(sfile,32,15)       ; Gname is 15 chars
gtype=strmid(sfile,32,23)        ; type distinguishes
nameg,Gname,lgal,bgal

;
   data=read_csv(sfile,count=count,header=hdr)
;   help,data,/structure
   vlsr=data.(0) 
   spec=data.(1) 
   npts=n_elements(spec)
   rms =data.(2)
;   
   plot,vlsr,spec
   print,Gname, gtype, lgal, bgal,format='(a,3x,a,f5.2,2x,f5.2)'
   pause,/delay,dt=1
;
endfor                          ; loop on each data file
;
print,kount,' total VGPS files processed'
;
return
end
