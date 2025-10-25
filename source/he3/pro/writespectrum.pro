;+
;  NAME: writespectrum

;
;  PURPOSE: write spectrum data values in the 0-array to a file.
;       ==> JUST the data points. NO header info is written.
;           Uses current value of !xx.
;   
; ===============================================
; SYNTAX: writespectrum,fileout=fileout,help=help
; ===============================================
;
;
;      KEYWORDS:
;
;     -help        give help on syntax
;     -fileout     specifies the output filename
;                  DEFAULT is 'outfile.dat'
;
;
;EXAMPLE: writeSpectrum, fileout='s206.dat'
;
;-
;MODIFICATION HISTORY:
; 14Jan2016 Dana S. Balser
;  8aug2019 tmb - cleaned up documentation 
;
;-
pro writeSpectrum,fileout=fileout,help=help
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
if keyword_set(help) then begin & get_help,'writespectrum' & return & endif
if ~keyword_set(fileout) then fileout='outfile.dat'
;
; get lun, open file
get_lun,lun
openw,lun,fileout
; loop through the array
for i=0,(n_elements(!xx)-1) do begin
  printf,lun,!xx[i],!b[0].data[i], format = '(f10.3,1x,f10.3)'
endfor
close,lun
;
return
end
