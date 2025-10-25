pro plotpn,filename,help=help,ps=ps,print=print,red=red
;+
; NAME: PLOTPN
;       
;
; ========================================================
; Syntax: plotpn,filename,help=help,ps=ps,print=print
; ========================================================
;
;   plotpn Makes plot for 3He PN paper. Writes x-axis 
;   ------ intensities to a file.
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
; V8.1 25may2020 tmb
;      29may2020 tmb  added filename
;      24aug2020 tmb  tweaked anent dsb request anent flags 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'plotPN' & return & endif 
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
   rehash,/reset,paramvals=fitinfo
   width,/info,fits=fitinfo
   mask,dsig & print,'RMS in NREGIONS =',dsig,' mK'
;
   hdroff & nroff
   xmin=!nregion[0] & xmax=!nregion[2*!nrset-1]
   setx,xmin,xmax & sety,-1.50,2.5
   src=strtrim(!b[0].source,2) 
   zz
;   rrlflag,dnmax=15,/ignore,/mono,carbon=0,charsize=1.25
;   rrlflag,dnmax=6,/ignore,/mono,carbon=0,charsize=1.25
;   rrlflag,dnmax=3,/mono,charsize=2.0,/ignore,carbon=0
;   rrlflag,dnmax=5,/mono,helium=0,carbon=0,charsize=2.0,/ignore
   rrlflag,dnmax=25,/mono,/red,helium=0,carbon=0,charsize=1.6,/ignore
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
