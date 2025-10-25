pro copycdata, csave, help=help
;+
; NAME:
;       copyCdata
;
;            ==============================================
;            Syntax: copyCdata, tmbidl_Cdata_filename
;            ==============================================
;
;   copyCdata  procedure to copy tmbidl data from default
;   ---------  file produced by Cmake to another place
;              This filename passed by argument:
;              tmbidl_Cdata_filename  
;          ==> MUST be a fully qualified file name <==
;
;    KEYWORDS: \help if set gives help 
;
;-
; MODIFICATION HISTORY:
;
;  v6.1 04mar2011 tmb for 11A034 book keeping
;       21mar2011 tmb added print info for sanity
;  V8.1 03jun2020 tmb added /help tweaked line 36
;                     for V8.1 installation
;-

;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if n_params() eq 0 or KeyWord_Set(help) then  begin
   print & get_help,'copyCdata'
   print
   return
endif
;
Cdata='../data/continuum/Cdata.tmbidl'
;
cmd='cp '+Cdata+' '+csave
spawn,cmd
;
print,'Copied '+Cdata+' to '+csave
;
return
end
