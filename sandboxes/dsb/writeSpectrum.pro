;+
;NAME: writeSpectrum.pro
;
;PURPOSE: write spectrum in 0-array to a file.
;         Uses current value of !xx.
;   
;CALLING SEQUENCE: 
; ===============================================
; SYNTAX: writeSpectrum,fileout=fileout,help=help
; ===============================================
;
;INPUTS:  
;
;OPTIONAL KEYWORDS:
;
;     -help        give help on syntax
;     -fileout     specifies the output filename
;
;OUTPUTS:
;
;EXAMPLE: writeSpectrum, fileout='s206.dat'
;
;MODIFICATION HISTORY:
;    14 Jan 2016 - Dana S. Balser
;
;-
pro writeSpectrum,fileout=fileout,help=help
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
if keyword_set(help) then begin & get_help,'ave' & return & endif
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
