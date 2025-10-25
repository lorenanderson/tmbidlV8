pro lvmapb,help=help,ps=ps
;+
; NAME: lvmapb
;       
;
; ====================================================================
; Syntax: lvmapb,help=help,ps=ps
; ====================================================================
;
;   lvmapb  Wrapper for 'lvplot' that generates l-v diagrams
;   ------  for ranges of Galactic latitude
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21dec2018 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'lvmapb' & return & endif 
;
if Keyword_Set(ps) then printon
;
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
bmin0=-10.0 & incr=0.5
for i=0,10 do begin
   bmin=bmin0+float(i)*incr
   bmax=bmin+incr
   lvplot,bmin=bmin,bmax=bmax
   pause
endfor
;
If Keyword_Set(ps) then printoff
;
return
end
