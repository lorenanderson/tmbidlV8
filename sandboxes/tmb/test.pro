pro test,help=help
;+
; NAME: TEST
;       
;
; ========================================================
; Syntax: test,help=help
; ========================================================
;
;   test screed to parse the transition string in PNe RRL data table
;   ---- and turn it into floating point variable for plotting 
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; 29 april 2020 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'test' & return & endif 
;
   fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N3242.dat'
   data=' '
   read_table,fname,data=data
;  ignore the He entries
   idx=where(strmid(data.trans,0,2) ne 'He') 
   n=data.trans & n=n[idx]  ; have to do it this way for some reason
   n=strmid(n,1,3) & fn=float(n)
   print,idx & print & print,fn
   
;
return
end
