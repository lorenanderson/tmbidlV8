pro wimlook,nrec,help=help
;+
;
; NAME:
;       WIMLOOK
;
;            ==============================================
;            Syntax: WIMODEL,x,y,help=help
;            ==============================================
;
;   wimodel  calculates pseuo WIM spectrum specified Lgal los 
;   -------  using Wenger's HI modelling code.
;        
;            Currently hardwired for G45 
;
;   KEYWORDS:
;             HELP switch if set returns Command Syntax and help 
;             PS   switch if set generates PostScript output file
;
;-
; MODIFICATION HISTORY:
; 4nov2022 tmb 
;
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
; is help KeyWord set then give help and return to command line
;
if Keyword_Set(help) then begin & get_help,'wimlook' & return & endif 
;


   
   getns,nrec & accum & getns,nrec+1 & accum
   ave
   tagpol,'X+Y'
;                            ;
   setx,1000,7000 & dcsub
   smo,5
   xx
   rrlflag
;
return
end
