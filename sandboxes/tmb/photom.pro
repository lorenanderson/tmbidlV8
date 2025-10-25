pro photom,help=help,file=file
;+
; NAME: PHOTOM
;       
;
; ====================================================================
; Syntax: photom,help=help,file=file,fname=fname
; ====================================================================
;
;   photom fits a single Gaussian to a spectrum. Uses STACK
;   ------ expects NREGIONs and Gaussian fit regions to be set 
;
;   KEYWORDS: /help   gives help
;             /file   prints to file  ../data/scratch.dat 
;             /fname  prints to file FNAME
;                     needs to be fully qualified file name
;
;-
; MODIFICATION HISTORY:
;
; V8.0 24feb2016 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'photom' & return & endif 
if ~Keyword_Set(fname) then fname='../data/scratch.dat'
;
fmt1='(a5,1x,a4,1x,f6.1,1x,a2,1x,f6.1,1x,f4.1,1x,f5.3,'
fmt2='1x,f5.2,1x,f6.1,1x,i4)'
fmt=fmt1+fmt2
;
    g
    gfits,info,/noinfo,/nohdr
    tpk=info.height
    mask,rms
;
    scn=!b[0].scan_num
    id=string(!b[0].line_id)
    tsys=!b[0].tsys
    toff=!b[0].tsys_off  
    tcal=!b[0].tcal
    pol=string(!b[0].pol_id)
    freq=!b[0].rest_freq/1.e+6
    bank=string(!b[0].proc_id)
;
    print,' RRL  Bank  Freq Pol  Tsys  Tcal  RMS   Tpk  TsysOFF Scn#'
    print,id,bank,freq,pol,tsys,tcal,rms,tpk,toff,scn, $
          format=fmt


if KeyWord_Set(file) then begin
   openw,lun,fname,/get_lun,/append
   printf,lun,id,bank,freq,pol,tsys,tcal,rms,tpk,toff,scn, $
          format=fmt
endif
;                           ;
If Keyword_Set(file) then free_lun,lun
;
return
end
