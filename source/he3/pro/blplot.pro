pro blplot,filename,help=help,ps=ps,print=print
;+
; NAME: BLPLOT
;       
;
; ========================================================
; Syntax: blplot,filename,help=help,ps=ps,print=print
; ========================================================
;
;   plotpn Makes plot for 3He PN paper. Creates baseline 
;   ------ model using preset HISTORY parameters and
;          overplots baseline model. DOES NOT SUBTRCAT.
;          Writes x-axis intensities to a file.
;          'filename' NOT fully qualified
;          hardwired to be plotfile and printfile: 
;          '/home/bania/papers/he3/pne/pnefigs/'+filename+'.ps'
;          '/home/bania/papers/he3/pne/models/'+filename+'.dat'
;  DEFALUT: filename='tmbidl'
;
;   KEYWORDS: /help   gives help
;             /ps     saves .ps plot file
;             /print  saves x-axis intensities to a file
;
;
;-
; MODIFICATION HISTORY:
;
; V8.1 24aug2020 tmb
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'blplot' & return & endif 
;
if n_params() eq 0 then begin 
   filename='tmbidl'
   if KeyWord_Set(ps) or KeyWord_Set(print) then begin  
      print & print,'Default file names "tmbidl" in use !'
   endif
endif
;
plotfile  = '/home/bania/papers/he3/pne/pnefigs/'+filename+'.ps'
printfile = '/home/bania/papers/he3/pne/models/'+filename+'.dat'
;
if Keyword_Set(ps) then printon,plotfile
;
   src=strtrim(!b[0].source,2) 
   hdroff & nroff
   xmin=!nregion[0] & xmax=!nregion[2*!nrset-1]
   setx,xmin,xmax 
   dcsub,xmin,xmax
   sety,-2.0,2.0
   xx & bnosub 
;
   color=!d.name eq 'PS' ? !black : !white
   if ~KeyWord_Set(ps) then size=2.0 else size=3.0
   flagoff & tag,src,0.15,0.75,size=size,thick=2.0,color=color & flagon
;
if Keyword_Set(ps) then printoff
if Keyword_Set(print) then begin
   freq & writespectrum,file=printfile & chan
endif
;
hdron ; leave no tracks 
;
return
end
