pro wiseCat,help=help,gname=gname,glong=glong,glat=glat, $
            vlsr=vlsr,info=info
;+
; NAME: WISECAT
;       
;
; =============================================================
; Syntax: wiseCat,help=help,gname=gname,glong=glong,glat=glat, $
;                 vlsr=vlsr,info=info
; =============================================================
;
;   wiseCat  Reasd WISE HII Region Catalog CSV file 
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
; V8.0 09feb2017 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'wiseCat' & return & endif 
;
; WISE Catalog as of 9 Feb 2017
;
fname='/home/bania/papers/structure/data/wise_hii_V1.5_hrds.csv'
;
wise=read_csv_pp(fname,n_table_header=0,header=h,/transp)
;
gname=wise.GName & glong=wise.GLong & glat=wise.Glat & vlsr=wise.vlsr 
;
; first eliminate sources without LSR velocities
;
idx=where(vlsr ne '')
gname=gname[idx] & glong=glong[idx] & glat=glat[idx] & vlsr=vlsr[idx]
n=n_elements(vlsr) & idx=intarr(n)
;
; now find the multiple velocity sources
for i=0,n-1 do begin & t=strsplit(vlsr[i],';',count=k) & idx[i]=k & endfor
multi=where(idx gt 1) & cat=where(idx lt 2)
;
gname=gname[cat] & glong=glong[cat] & glat=glat[cat]
vlsr=double(vlsr[cat])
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
return
end
