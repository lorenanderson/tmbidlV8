pro wimlook,nrec,nsave=nsave,help=help
;+
;
; NAME:
;       WIMLOOK
;
;            ==============================================
;            Syntax: WIMLOOK,nrec,nsave=nsave,help=help
;            ==============================================
;
;   wimlook  procedure to average together the XX and YY pols 
;   -------  for individual transitions in the WIM project.
;        
;            currently written to be used with sji nsaves
;            files in /mnt/drang/data/gbt/wim/nsaves
;
;
;   KEYWORDS:
;             HELP   switch if set returns Command Syntax and help 
;             NSAVE  if set will prompt which nsave slot
;                    goes to !lastns by default, can specify slot
;
;-
; MODIFICATION HISTORY:
; 04nov2022  tmb - created
; 09nov2022  sji - added nsave keyword to save X+Y ave & cleaned up
; 15june2023 sji - changed x-axis, y-axis, and use zz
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
; fetches specific XX & YY rec from sji nsave to average together
getns,nrec & accum
getns,nrec+1 & accum
ave
tagpol,'X+Y'
; show the average and rrl flags
freey
setx,2000,6000
smo,5
zz
rrlflag,dnmax=3
;
; save the X+Y averaged scans in sji nsaves
if Keyword_Set(nsave) then begin
   print
   cans=''
   read,cans, prompt='Use !lastns to save? (y/n) '
   if cans eq 'y' then begin
      !lastns=!lastns+1
      putns,!lastns
      print
   endif else begin
      read,cans2, prompt='Which nsave slot would you like to save to? '
      putns,cans2
      !lastns=cans2
      print
   endelse
endif
;
;
return
end
