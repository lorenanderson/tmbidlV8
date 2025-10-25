pro doit,help=help,info=info,sigma=sigma
;+
; NAME: DOIT
;       
;
; ========================================================
; Syntax: doit,help=help,info=info,sigma=sigma
; ========================================================
;
;   doit  Takes current !b[0] spectrum with stored HISTORY and 
;   ----  outputs info and line fit parameters 
;   ====> ASSUMES the doit system variable fit(s) are in CHANNELS
;
;   KEYWORDS: /help   gives help
;             /info   if set gives detailed output  
;             /sigma  if set plots +/- 3 sigma horizontal lines
;
;-
; MODIFICATION HISTORY:
;
; V8.0 21jun2019 tmb 
; V8.1 30may2020 tmb tweaked for HII region RRLs 
;                    added 'sigma' keyword 
;                    edited RRL flag stuff to use just rrlflag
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
fmt="(a-10,'H',2x,2F6.2,2x,f5.1,1x,f5.2,2x,f6.3,1x,f5.1,1x,a)"
for i=0,npts-1 do begin
    j=idx[i]
    print,src,Tpk[j],sigTpk[j],Dv[j],sigDv[j],rms,tintg,epoch, $
          format=fmt
endfor 
;
setx,!nregion[0],!nregion[!nrset*2-1]
scaley & xx & zline & g
;
if KeyWord_Set(sigma) then begin
   color=!d.name eq 'PS' ? !black : !white
   hline,3.*rms,color=color & hline,-3.*rms,color=!color
endif 
;
print 
id=strtrim(string(!b[0].line_id))
; now adjust for different line IDs for the flags

case id of 
     'A91': rrlflag,/mono
    'E154': rrlflag,/mono
   'H154e': rrlflag,/mono
     'A92': rrlflag,/mono
    'Z165': rrlflag,/mono
    'B115': rrlflag,/mono 
   'D144b': rrlflag,/mono
    'E155': rrlflag,/mono
    'G131': rrlflag,/mono
   'D144g': rrlflag,/mono
    'Z164': rrlflag,/mono
    'G132': rrlflag,/mono
    'E156': rrlflag,/mono
    'D145': rrlflag,/mono
    'HE3a': rrlflag,/mono
    'HE3b': rrlflag,/mono
     'HE3': rrlflag,/mono
   'HE3ab': rrlflag,/mono,/ignore
   'B114a': rrlflag,/mono
   'B114b': rrlflag,/mono
    'B114': rrlflag,/mono
   'G130a': rrlflag,/mono
   'G130b': rrlflag,/mono
   'N171a': rrlflag,/mono
   'N171b': rrlflag,/mono
    'HE++': HEpp
    'E152': rrlflag,/mono
   'HE++a': rrlflag,/heii,/oii
   'He++a':rrlflag,/heii,/oii
endcase
;
;call_procedure,id
;
!flag=oldflag & batchoff 
;
return
end
