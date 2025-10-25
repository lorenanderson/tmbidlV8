pro qradiom,help=help,norestore=norestore
;+
; NAME:
;       QRADIOM
;
;            ==============================================
;            Syntax: qradiom,help=help,norestore=norestore
;            ==============================================
;
;   qradiom  procedure to write Q factor for a spectrum stored
;   -------  with HISTORY info.  Will use Q to evaluate ACS
;            performance.  First just analyze the He3 SPW subband
;             
;   ASSUMES:  correct spectrum in !b[0]
;
;   KEYWORDS:
;             HELP if set returns Command Syntax 
;        NORESTORE if set does not rehash,/reset
;                  instead assumes HISTORY params already restored
;                  and paramfits=fits structure is packed
;
;-
; MODIFICATION HISTORY:
; 28aug2020  TMB 
; 15sep2020  TMB fixed /norestore bug 
;-
;
on_error,2        ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if Keyword_Set(help) then begin & get_help,'qradiom' & return & end
;
;  fname is output file for writing... 
;
fname='/home/bania/papers/he3/pne/data/qradiom.dat'
;
; Set up the spectrum. 
;
if ~KeyWord_Set(norestore) then $
    rehash,/reset,paramvals=fits    ; pack fits in structure
if KeyWord_Set(norestore) then getfit,fits ; assume fits in HISTORY
;
width,fits=fits                 ; fwhm in km/s now in structure
;print,fits
tpk=max(fits.height,idx) & errtpk= fits.errheight[idx]
fwhm=fits.width[idx]     & errfwhm=fits.errwidth[idx]
print,tpk,errtpk,fwhm,errfwhm
;
src=  string(!b[0].source)    & src= strmid(strtrim(src,2),0,7)
scn=  !b[0].scan_num
id=   string(!b[0].line_id)   & id=  strmid(strtrim(id,2),0,4)
type= string(!b[0].scan_type) & type=strmid(strtrim(type,2),0,8)
tsys= !b[0].tsys                ; average of TsysOFF + TsysON
tsysmk=tsys/1000.d
tintg=!b[0].tintg            ; integration time in seconds
tintghr=tintg/3600.  & tintgmin=tintg/60.
;
setx,!nregion[0],!nregion[2.*!nrset-1]
xx
;
mask,dsig
;
;print
;print,'Tintg = ',tintg,tintg/60.,tintg/3600.,tintghr
;print
;print,'Tsys = ',tsys,' K'
;print
;
q=sqrt(tintghr)*dsig
q=q/tsysmk
;
print,'RMS =',dsig,' mK','  Q = ',q
print
;
fmt='(a7,1x,a4,1x,a8,1x,f7.2,1x,f5.2,1x,f5.1,f5.1,'
fmt=fmt+'f6.1,1x,f6.1,1x,f7.4,1x,f7.3,i5)'
msg=' Source  ID     Type     Tpk  errTpk FWHM errFW '
msg=msg+'Tsys  Tintg    RMS     Q     NS#'
print,msg
print,src,id,type,tpk,errtpk,fwhm,errfwhm,tsys,tintghr, $
      dsig,q,scn,format=fmt
;
print,'Print data to file '+fname+' (y/n) ?' & pause,char
if char eq 'y' then begin
   print,'Printed data to file '
   openu,lun,fname,/get_lun,/append
   printf,lun,src,id,type,tpk,errtpk,fwhm,errfwhm,tsys,tintghr, $
          dsig,q,scn,format=fmt
   free_lun,lun
end   
;
return
end
