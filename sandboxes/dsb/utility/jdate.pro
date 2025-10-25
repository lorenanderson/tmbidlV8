;+
; NAME:
;       JDATE
;
;            ===================
;            Syntax: JDATE.jdate
;            ===================
;
;   JDATE      procedure to return modified Julian Date from !b[0] header
;   -----   
;
; MODIFICATION HISTORY:
;
; V6.1 08feb2011 tmb 
;
;-
pro jdate,jdate
;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
obsdate=string(!b[0].date)
year=long(strmid(obsdate,0,4))
month=long(strmid(obsdate,5,2))
day=long(strmid(obsdate,8,2))
juldate,[year,month,day],jdate
;
return
end
