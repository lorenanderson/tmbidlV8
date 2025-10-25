pro pmfile,help=help
;+
; NAME: PMFILE
;       
;        =========================================================
;        Syntax:pmfile,ps=ps
;        =========================================================
;
;   pmfile - write pm data to a file 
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
if Keyword_Set(help) then begin & get_help,'pmfile' & return & endif 
;
;
; All stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/tests/bowshocks_25to45.dat'
data=' ' 
read_table, fname, data=data, /silent
name = data.name
nbow = n_elements(name)
dance_all=data.dancee
rah    = data.rah
ram    = data.ram
ras    = data.ras 
decd   = data.decd
decm   = data.decm
decs   = data.decs
pmra   = data.pmra
pmdec  = data.pmdec

ra=tenv(rah,ram,ras)
order=sort[ra]

rah    = rah[order]
ram    = ram[order]
ras    = ras[order] 
decd   = decd[order]
decm   = decm[order]
decs   = decs[order]
pmra   = pmra[order]
pmdec  = pmdec[order]


fnamenew='/home/danryb/Cygnus/data/tests/bowshocks25to45.dat'
openw,unit,fnamenew,/get_lun
printf,unit,'bowshocks from l=25 to l=45'
headfmt='(a4,1x,a3,1x,a3,1x,a3,1x,a4,1x,a4,1x,a4,1x)'
printf,unit,'name','rah','ram','ras','decd','decm','decs',$
       format=headfmt
;
format='(a17,1x,i2,1x,i2,1x,f5.2,1x,i3,1x,i2,1x,f5.2)'
;
for i=0,n_bow-1 do begin
   printf,rah[i],ram[i],ras[i],decd[i],decm[i],decs[i],$
          pmra[i],pmdec[i],format=fmt
endfor
free_lun,unit
;
;
return
end
