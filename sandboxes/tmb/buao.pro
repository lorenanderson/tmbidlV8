pro buao,help=help
;+
; NAME: BUAO
;       
;
; ======================
; Syntax: buao,help=help
; ======================
;
;   buao  Convert BUAO 32 bit data file to IDL 64 bit 
;   ----  TMB finally discovers /rawio keyword for open/close
;         this allows for a FORTRAN bufferin/bufferout functionality
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 31oct2022 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'buao' & return & endif 
;
   infile ='/mnt/drang/data/buao/buao_survey.tmbidl'
   outfile='/mnt/drang/data/buao/buao_survey.test'
                                ;
   print,'in  data file',infile
   print,'out data file',outfile
;
   indata=bytarr(3748) & outdata=bytarr(3752)
;
   openr,lun0,infile, /get_lun,/rawio
   openw,lun1,outfile,/get_lun,/rawio
;
   kount=0
for i=0,26099 do begin
   readu,lun0,indata
   outdata[0:3747]=indata
   writeu,lun1,outdata
   kount=kount+1
;
endfor
;
print,kount,' records processed'
free_lun,lun0 & free_lun,lun1
;
return
end
