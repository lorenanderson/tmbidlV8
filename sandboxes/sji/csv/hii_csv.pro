pro hii_csv,g20=g20,g45=g45,help=help
;+
; NAME:
;       hii_csv
;
;            ==============================================
;            Syntax: hii_csv,g20=g20,g45=g45,help=help
;            ==============================================
;
;   hii_csv  procedure to display HII table data from LDA's WISE
;            catalog for sources with 120 arcmin separation from
;            G20 & G45. 
;   -------   
;
; KEYWORDS:
;             HELP - if set gives syntax help.
;             G20  - displays sources near G20.
;             G45  - displays sources near G45.
;
;-
; MODIFICATION HISTORY:
;
; YOUR_NAME   CODING_DATE       MODIFICATION:
;  sji        30dec2022         procedure created
;  sji        13jan2023         fully functional      
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'hii_csv' & return & endif
;
   hdr='GNAME              GLON     GLAT       SEP (")     VLSR   E_VLSR'
   hdr=hdr+'  FWHM   E_FWHM'
print
print,hdr
;
if keyword_set(g20) then begin
   file='/mnt/drang/data/gbt/wim/figures/G20_HII.csv'
endif
;
if keyword_set(g45) then begin
   file='/mnt/drang/data/gbt/wim/figures/G45_HII.csv'
endif
;
data=read_csv(file)
col1=data.(0)
col2=data.(1)
col3=data.(2)
col4=data.(3)
col5=data.(4)
col6=data.(5)
col7=data.(6)
col8=data.(7)
;
sorted=sort(col4)
gname=col1[sorted]
glon=strmid(strcompress(string(col2[sorted])),0,8)
glat=strmid(strcompress(string(col3[sorted])),0,8)
sep=strmid(strcompress(string(col4[sorted]*60)),0,9)
vlsr=strmid(strcompress(string(col5[sorted])),0,6)
e_vlsr=strmid(strcompress(string(col6[sorted])),0,5)
fwhm=strmid(strcompress(string(col7[sorted])),0,6)
e_fwhm=strmid(strcompress(string(col8[sorted])),0,5)
;
for i=0,n_elements(sep)-1 do begin
   str=gname[i]+'   '+glon[i]+' '+glat[i]+'   '+sep[i]+'   '+vlsr[i]+' '+e_vlsr[i]
   str=str+'   '+fwhm[i]+' '+e_fwhm[i]
   print,str
endfor
;
return
end
