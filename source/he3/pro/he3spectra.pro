;+
;  NAME: he3spectra
;        ----------
;
;  PURPOSE: process he3 spectra from GBT. completely ideosyncratic
;           and is NOT a general purpose .pro  it requires a very
;           specific tuning of the ACS
;
; ================================================================
; SYNTAX: he3spectra,src,band,offset=offset,filename=filename, 
;                    nfit=nfit,vsmo=vsmo,setyval=setyval,help=help
; ================================================================
;
;  INPUTS:  
;
;     -src         source name
;     -band        band name (e.g., he3)
;
;  OPTIONAL KEYWORDS:
;
;     -offset      freq offset
;     -filename    file name
;     -nfit        order of baseline fit
;     -vsmo        km/s to smooth
;     -setyval     use sety to scale y-axis
;     -help        give help on syntax
;
;  EXAMPLE: he3Spectra, src, band, nfit=3
;
;-
;MODIFICATION HISTORY:
;    07 Jun 2016 - Dana S. Balser
;    dsb 10dec2017 - Add sety option
;    dsb 07aug2018 - Add print statement for Tintg
;    tmb 11jul2019 - crafting better documentation...
;
;-

pro he3Spectra, src, band, offset=offset, filename=filename, $
                nfit=nfit, vsmo=vsmo, setyval=setyval, help=help
;
On_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
;
; filter on SDFITS date
;
if Keyword_Set(help) then begin & get_help,'he3spectra' & return & endif
;
if ~Keyword_Set(offset) then offset=0.0
if ~Keyword_Set(filename) then filename='outfile.dat'
if ~Keyword_Set(nfit) then nfit=3
if ~Keyword_Set(vsmo) then vsmo=3.0
if ~Keyword_Set(setyval) then setyval=0

;
; 
if (band eq 'he3') then begin
   ; He3 [3He+, H171(7), H213(14), H222(16), He171(7)]
   chan & freexy
   ; rx 1
   clearstk
   clearset
   setsrc, src
   setline,'rx1'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   he3Time1 = !b[0].tintg/60.
   copy,0,5
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 3
   clearstk
   clearset
   setsrc, src
   setline,'rx3'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   he3Time3 = !b[0].tintg/60.
   copy,0,6
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 5
   clearstk
   clearset
   setsrc, src
   setline,'rx5'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   he3Time5 = !b[0].tintg/60.
   copy,0,7
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 7
   clearstk
   clearset
   setsrc, src
   setline,'rx7'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   he3Time7 = !b[0].tintg/60.
   copy,0,8
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; average 4 3He bands
   he3ShiftAve, [5,6,7,8], /buffer
   ; fit baseline and save
   freq & setx,8661.0+offset,8676.0+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h114') then begin
   ; H114 [H114(2), H203(12), H238(20), H245(22), He114(2)]
   chan & freexy
   ; rx 1
   clearstk
   clearset
   setsrc, src
   setline,'rx1'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   copy,0,5
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 3
   clearstk
   clearset
   setsrc, src
   setline,'rx3'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   copy,0,6
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 5
   clearstk
   clearset
   setsrc, src
   setline,'rx5'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   copy,0,7
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; rx 7
   clearstk
   clearset
   setsrc, src
   setline,'rx7'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   copy,0,8
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; average 4 3He bands
   he3ShiftAve, [5,6,7,8], /buffer
   ; fit baseline and save
   freq & setx,8646.0+offset,8661.0+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h130') then begin
   ; H130 [H130(3), H208(13), H234(19), He130(3)]
   chan & freexy
   ; rx 1
   clearstk
   clearset
   setsrc, src
   setline,'rx1'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8676.0+offset,8686.0+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h91') then begin
   ; H91 [H91(1), H154(5), H179(8), H198(11), H227(17),H231(18), H249(23) 
   ;      He91(1), He154(5)]
   chan & freexy
   ; rx2
   clearstk
   clearset
   setsrc, src
   setline,'rx2'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8579+offset,8599+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h115') then begin
   ; H115 [H115(2), H155(5), H187(9), H210(13), H215(14)
   ;       He115(2), He155(5)]
   chan & freexy
   ; rx4
   clearstk
   clearset
   setsrc, src
   setline,'rx4'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8418+offset,8443+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h144') then begin
   ; H144 [H144(4), H180(8), H247(22), He144(4)]
   chan & freexy
   ; rx4
   clearstk
   clearset
   setsrc, src
   setline,'rx4'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8451.0+offset,8461.0+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h152') then begin
   ; H152 [H152(5), H206(13), H224(17), H228(18), H239(21)
   ;       He152(5)]
   chan & freexy
   ; rx6
   clearstk
   clearset
   setsrc, src
   setline,'rx6'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8915+offset,8930+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else if (band eq 'h131') then begin
   ; H131 [H131(3), H164(6), H193(10), H199(11), H228(17), H232(18), H236(19)
   ;       He131(3), He164(6)]
   chan & freexy
   ; rx8
   clearstk
   clearset
   setsrc, src
   setline,'rx8'
   nshigh = !nshigh
   !nshigh=2000
   selectns
   !nshigh=nshigh
   for i=1,!acount-1 do begin & getns, !astack[i] & accum & endfor & ave
   xx
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   ; fit baseline and save
   freq & setx,8466+offset,8491+offset & xx
   if (setyval eq 1) then begin
      chan & xx & sety & xx
   endif else begin
      chan & xx
   endelse
   rrlflag & rrlflag,dnmax=25,helium=0,carbon=0
   bb,nfit
   smov,vsmo
   mk & freq & xx
   writeSpectrum,fileout=filename
endif else begin
   print, 'band = ', band, ' is not valid'
endelse

he3Time = max([he3Time1, he3Time3, he3Time5, he3Time7])

print, ' '
print, ' '
print, 'Tintg (he3) = ', he3Time, ' min'
print, ' '
print, ' '


return
end
