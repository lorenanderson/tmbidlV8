;+
;NAME: readFitsGBT.pro 
;
;PURPOSE: 
; Read GBT raw fits files and return results
;
;CALLING SEQUENCE: readFitsGBT, file, fdata, table=table, ifPath=ifPath
;
;INPUTS:  
;     -file:       FITS file to read (including path)
;
;OPTIONAL KEYWORDS:
;     -table:      table number (default = 1)
;     -ifPath:     print IF path
;
;OUTPUTS:
;     -fdata:      Fits data (structure)
;
;EXAMPLE: readFitsGBT, file, fdata, /ifPath
;
;MODIFICATION HISTORY:
;    31 July 2009 - Dana S. Balser 
;
;-
pro readFitsGBT, file, fdata, table=table, ifPath=ifPath

;set defaults
if (n_elements(table) eq 0) then table=1
if (n_elements(ifPath) eq 0) then ifPath=0

; open file and read data
openr, lun, file, /get_lun
fdata = mrdfits(lun, table, hdr, status=status)
close, lun
free_lun,lun

; if ifPath is set then parse IF fits file and 
; print the transforms parameter
if ifPath then begin
    b = fdata.backend
    t = fdata.transforms
    for i = 0,n_elements(b)-1 do begin
        foo = strsplit(t[i],';',/extract)
        print, b[i]
        print, ' '
        for j = 0,n_elements(foo)-1 do begin
            print, foo[j]
        endfor
    endfor
endif


return
end
