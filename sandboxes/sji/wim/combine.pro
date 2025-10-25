pro combine,xx,yy,nsave=nsave,help=help
;+
;
; NAME:
;       COMBINE
;
;            ================================================
;            Syntax: COMBINE,xx,yy,nsave=nsave,help=help
;            ================================================
;
;   combine  procedure to obtain the Hn alpha XX and YY
;   -------  pols for transitions n-1, n, &  n+1, then
;            average the six spectra and fit gaussians.
;        
;            currently written to be used with sji's nsaves
;            file: /mnt/drang/data/gbt/wim/nsaves/spencer.dat
;
;
;   KEYWORDS:
;             HELP   switch if set returns Command Syntax and help 
;             NSAVE  if set will prompt which nsave slot
;                    goes to !lastns by default, can specify slot
;
;-
; MODIFICATION HISTORY:
; 24may2023  sji - created, using wimlook.pro as template
; 01june2023 sji - fit gaussian using velo axis
; 16june2023 sji - added n+2 & n-2 for X&Y, averages ten
;
;
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
; is help KeyWord set then give help and return to command line
;
if Keyword_Set(help) then begin & get_help,'combine' & return & endif 
;
; fetches specific XX & YY rec from sji's nsave to average together
getns,xx   & accum
getns,xx+1 & accum
getns,xx+2 & accum
;getns,1554 & accum
;getns,2054 & accum
getns,xx-1 & accum
getns,xx-2 & accum
getns,yy   & accum
getns,yy+1 & accum
getns,yy+2 & accum
;getns,1573 & accum
;getns,2073 & accum
getns,yy-1 & accum
getns,yy-2 & accum
ave
tagpol,'X+Y'
;
; show the average smoothed to 5 km/s
freexy
mk
chan
setx,2000,4000
smov,5
xx
;
; set nregions, remove baseline
read,nreg, prompt='How many nregions are needed? '
zline
mrset,nreg
print
read,base, prompt='What nfit will be used? '
zline
bbb,base
print
; change to velo
;velo
;setx,-100,300
;xx
; now fit gaussian
read,gauss, prompt='How many Gaussians to be fit? '
zline
gg,gauss
print
;
; save the X+Y averaged scans in sji nsaves
if Keyword_Set(nsave) then begin
   print
   cans=''
   read,cans, prompt='Use !lastns to save? (y/n) '
   if cans eq 'y' then begin
      !lastns=!lastns+1
      history & putns,!lastns
      print
   endif else begin
      read,cans2, prompt='Which nsave slot would you like to save to? '
      history & putns,cans2
      !lastns=cans2
      print
   endelse
endif
;
;
return
end
