pro wiseOSC,help=help,gname=gname,glong=glong,glat=glat, $
            vlsr=vlsr,info=info
;+
; NAME: WISECAT
;       
;
; =============================================================
; Syntax: wiseOSC,help=help,gname=gname,glong=glong,glat=glat, $
;                 vlsr=vlsr,info=info
; =============================================================
;
;   wiseOSC  Reasd WISE HII Region Catalog CSV file 
;   -------  Uses read_csv_pp
;                 
;
;   KEYWORDS: /help   - gives help
;             /info   - prints out info on catalog 
;             gname   - source name
;             glong   - Galactic longitude in degrees
;             glat    - Galactic latitude  in degrees
;             vlsr    - LSR velocity       in km/sec
;
;-
; MODIFICATION HISTORY:
;
; modified from wiseCat.pro tmb 07jul17
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'wiseOSC' & return & endif 
;
; WISE Catalog as of 9 Feb 2017
;
fname='/home/bania/papers/structure/data/wise_hii_V1.5_hrds.csv'
;
wise=read_csv_pp(fname,n_table_header=0,header=h,/transp)
;
gname=wise.GName & glong=wise.GLong & glat=wise.Glat 
size=wise.size & vlsr=wise.vlsr & class=wise.catalog
;
; first chose OSC longitude and latitude range 
;
idx=where(glong ge 325.0 and glong le 350.0 $
          and abs(glat) le 1.0)

gname=gname[idx] & lgal=glong[idx] & bgal=glat[idx]
size=size[idx]  & vlsr=vlsr[idx] & class=class[idx]
;print,n_elements(lgal)
;
; now the size and class
;
idx=where(size le 60.0 and class eq 'C')
gname=gname[idx] & lgal=lgal[idx] & bgal=bgal[idx]
size=size[idx] & vlsr=vlsr[idx] & class=class[idx]
n=n_elements(lgal)
print,n
;
fmt='(a15,1x,f8.3,1x,f7.3,1x,f5.1,1x,a,1x,f6.1)'
print
fname='/home/bania/SHRDS/osc/OSCtargREV.txt'
openw,lun,fname,/get_lun
print,'      NAME         Lgal     Bgal  Size Type '
printf,lun,'      NAME         Lgal     Bgal  Size Type '
for i=0,n-1 do begin
   print,gname[i],lgal[i],bgal[i],size[i],class[i],vlsr[i], $
         format=fmt
   printf,lun,gname[i],lgal[i],bgal[i],size[i],class[i], $
         format=fmt
endfor

;
if Keyword_Set(info) then begin
   print & print,fname
   print & print,'# targets with an LSR velocity is = ',n
   print
   print,'# targets with multiple LSR velocities = ',n_elements(multi)
   print
   print,'# targets with one LSR velocity = ',n_elements(cat)
endif
;
free_lun,lun
return
end
