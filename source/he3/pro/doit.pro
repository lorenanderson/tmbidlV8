pro doit,help=help,info=info
;+
; NAME: DOIT
;       
;
; ========================================================
; Syntax: doit,help=help,info=info
; ========================================================
;
;   doit  Takes current !b[0] spectrum with stored HISTORY and 
;   ----  outputs info and line fit parameters 
;   ====> ASSUMES the doit system variable fit(s) are in CHANNELS
;
;   KEYWORDS: /help   gives help
;             /info   if set gives detailed output  
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21jun2019 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'doit' & return & endif 
;
oldflag=!flag & !flag=0 & batchon
;
;  Restore Gaussian fit parameters from stored by HISTORY.pro
rehash,/reset,paramvals=fits
epoch=strtrim(string(!b[0].scan_type),2)
src=strcompress(string(!b[0].source))
tintg=!b[0].tintg/3600.
if KeyWord_Set(info) then $
   print,tintg,format="('Integration Time = ',f5.1,' hrs')"
; convert to km/s
width,fits=fits      ; calculate fwhm in km/s
mask,rms             ; calculate rms inside NREGIONs
;
npts=fits.ngauss
Tpk=fits.height & sigTpk=fits.errheight
Dv =fits.width  & sigDv =fits.errwidth 
;
hdr
;
; sort by line intensity
;
idx=reverse(sort(Tpk))
;
fmt="(a-10,'H',2x,2F5.2,2x,f5.1,1x,f5.2,2x,f6.3,1x,f5.1,1x,a)"
for i=0,npts-1 do begin
    j=idx[i]
    print,src,Tpk[j],sigTpk[j],Dv[j],sigDv[j],rms,tintg,epoch, $
          format=fmt
endfor 
;
setx,!nregion[0],!nregion[!nrset*2-1]
scaley & xx & zline & g
hline,3.*rms,color=!yellow & hline,-3.*rms,color=!yellow
;
print 
id=strtrim(string(!b[0].line_id))
; now adjust for different line IDs for the flags
if id eq 'A91'  or id eq 'E154'  or id eq 'H154e' then A91
if id eq 'A92'  or id eq 'Z165'  then A92
if id eq 'B115' or id eq 'D144b' or id eq 'E155'  then B115
if id eq 'G131' or id eq 'D144g' or id eq 'Z164'  then G131
if id eq 'G132' or id eq 'E156'  or id eq 'D145'  then G132
;
if id eq 'HE3a'  or id eq 'HE3b'  then HE3
if id eq 'HE3'   or id eq 'HE3ab' then rrlflag,/ignore
if id eq 'B114a' or id eq 'B114b' or id eq 'B114' then rrlflag
if id eq 'G130a' or id eq 'G130b' then HE3
if id eq 'N171a' or id eq 'N171b' then HE3
;
if id eq 'HE++'  then HEpp
if id eq 'E152'  then rrlflag
if id eq 'HE++a' then rrlflag,/heii,/oii
if id eq 'He++a' then rrlflag,/heii,/oii
;
;call_procedure,id
;
!flag=oldflag & batchoff 
;
return
end
