pro he3copy,help=help
;+
; NAME: HE3COPY
;       
;
; ========================================================
; Syntax: he3copy,help=help 
; ========================================================
;
;   he3copy Copies He3 data from ONLINE/OFFLINE file
;   ------- to the NSAVE files.
;
;   ====> ASSUMES the correct data files are ATTACHed
;
;   KEYWORDS: /help   gives help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 15july2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'he3copy' & return & endif 
;
clearset
src='NGC3242'
setsrc,src
select
;
epav='EPAV'
fmt='(a8,2x,a3,2x,a5,2x,f6.1,2x,a5,2x,a12)'
;
for i=0,600 do begin
;
get,!astack[i]
;
source=string(!b[0].source) & pol=string(!b[0].pol_id)
line=string(!b[0].line_id)  & time=!b[0].tintg/3600.
epoch=string(!b[0].scan_type) & epic=strmid(epoch,0,4)
;
if epic ne epav then $
print,source,pol,line,time,epic,epoch,format=fmt
;
endfor
;
return
end
