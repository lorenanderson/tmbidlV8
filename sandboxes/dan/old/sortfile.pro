pro sortfile,help=help
;+
; NAME: SORTFILE
;       
;        =========================================================
;        Syntax:sortfile,ps=ps
;        =========================================================
;
;   sortfile - write pm data to a file 
;   ----------  
;
;
;   KEYWORDS:  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 24 Jan 2018
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'sortfile' & return & endif 
;
;
; All stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/tests/bowshocks_25to45.dat'
data=' ' 
read_table, fname, data=data, /silent
name = data.name
nbow = n_elements(name)
rah    = data.rah
ram    = data.ram
ras    = data.ras 
decd   = data.decd
decm   = data.decm
decs   = data.decs

ra=tenv(rah,ram,ras)
order=sort(ra)

name   = name[order]
rah    = rah[order]
ram    = ram[order]
ras    = ras[order] 
decd   = decd[order]
decm   = decm[order]
decs   = decs[order]


fnamenew='/home/danryb/Cygnus/data/tests/bowshocks25to45.dat'
openw,unit,fnamenew,/get_lun
printf,unit,'bowshocks from l=25 to l=45'
headfmt='(a4,1x,a3,1x,a3,1x,a3,1x,a4,1x,a4,1x,a4,1x)'
printf,unit,'name','rah','ram','ras','decd','decm','decs',$
       format=headfmt
;
unitfmt='(a2,3x,a2,2x,a3,1x,a3,1x,a3,2x,a3,2x,a3)'
printf,unit,'id','hr','min','sec','deg','min','sec',format=unitfmt
;
fmt='(a17,1x,i2,1x,i2,1x,f5.2,1x,i3,1x,i2,1x,f5.2)'
;
for i=0,nbow-1 do begin
   printf,unit,name[i],rah[i],ram[i],ras[i],decd[i],decm[i],decs[i],$
          format=fmt
endfor
free_lun,unit
;
;
return
end
