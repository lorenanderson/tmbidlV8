pro vrms,help=help,file=file,silent=silent,rfi=rfi
;+
; NAME: VRMS
;       
;
; ====================================================================
; Syntax: vrms,help=help,file=file,silent=silent,rfi=rfi
; ====================================================================
;
;   vrms  examines VEGAS data regarding radiometer equation
;   ----  assumes STACK contains correct records
;         currently hardwired for C band XX/YY data                  
;
;   KEYWORDS: /help   if set gives help
;             /file   if set writes averages to file
;             /silent if set blasts through STACK w/o pausing
;             /rfi    if set invokes autorfi.pro when calling
;                     vegasrec.pro 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 12mar2016 tmb 
;      23mar2016 tmb added rfi keyword to call autorfi.pro 
;                    via vegasrec,rec#,/rfi
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'vrms' & return & endif 
;
ALL =         keyword_set(file) and $
              keyword_set(rfi)  and $ 
              keyword_set(silent)  
OnlyRFI =     keyword_set(rfi) and $
              ~keyword_set(file) and $
              ~keyword_set(silent) 
OnlyFILE =    keyword_set(file) and $
              ~keyword_set(rfi) and $ 
              ~keyword_set(silent)
OnlySILENT =  keyword_set(silent) and $
              ~keyword_set(file) and $
              ~keyword_set(rfi)
FILEnRFI  =   keyword_set(file) and $
              keyword_set(rfi)  and $ 
              ~keyword_set(silent) 
FILEnSILENT = keyword_set(file) and $
              ~keyword_set(rfi) and $ 
              keyword_set(silent)  
RFInSILENT =  ~keyword_set(file) and $
              keyword_set(rfi) and $ 
              keyword_set(silent)  
;
oldcursor=!cursor
oldbatch=!batch
if keyword_set(silent) then batchon ; turn on batch mode 
!cursor=-1        ; turn off cursor 
!deja_vu=0
; below is default table name
fname='/home/bania/GBT/VEGAS/mar16/vegasrec.dat'
;
; create the table
openu,lun,fname,/get_lun,/append
;
for i=0,!acount-1 do begin
    rec=!astack[i]
    case 1 of
           ALL:         vegasrec,rec,/file,/rfi,/silent
           OnlyRFI:     vegasrec,rec,/rfi
           OnlyFILE:    vegasrec,rec,/file
           OnlySILENT:  vegasrec,rec,/silent
           FILEnRFI:    vegasrec,rec,/file,/rfi
           FILEnSILENT: vegasrec,rec,/file,/silent
           RFInSILENT:  vegasrec,rec,/rfi,/silent
                 else:  vegasrec,rec
    endcase
endfor
;
free_lun,lun
;
;  now get the tabular statistics 
;
data=' '
read_table,fname,data=data,/silent
;
kount=n_elements(data)
print
print,'number of data points is ',kount
;
tsys=data.tsys
rms=data.rms
pol=data.pol
tintg=data.tintg
ipol=['XX','YY']
pm=' +/- '
;
if KeyWord_Set(file) then begin
   openu,lun,fname,/get_lun,/append
   printf,lun
   printf,lun,'Polarization averages for these data:'
   printf,lun,'Pol      Tsys (K)       RMS (mK)      Tintg (sec)'
endif
;
print
print,'Polarization averages for these data:'
print,'Pol      Tsys (K)       RMS (mK)      Tintg (sec)'
;
for i=0,1 do begin  ; XX/YY loop 
    idx=where(pol eq ipol[i]) 
    t=tsys[idx] 
    r=rms[idx]
    tim=tintg[idx]
    mtsys=mean(t)   & sigtsys=stddev(t)
    mrms=mean(r)     & sigrms=stddev(r)
    mtintg=mean(tim) & sigtintg=stddev(tim)
;
    stsys=strtrim(fstring(mtsys,'(f7.2)'),2)
    srms=strtrim(fstring(mrms,'(f6.2)'),2)
    stintg=strtrim(fstring(mtintg,'(f13.2)'),2)
    sigtsys=strtrim(fstring(sigtsys,'(f7.2)'),2)
    sigrms=strtrim(fstring(sigrms,'(f6.2)'),2)
    sigtintg=strtrim(fstring(sigtintg,'(f13.2)'),2)
;
    label=ipol[i]+'   '
    label=label+stsys+pm+sigtsys+'  '
    label=label+srms+pm+sigrms+'  '
    label=label+stintg+pm+sigtintg
    print,label
;
    if keyword_set(file) then printf,lun,label
;
endfor
;
If Keyword_Set(file) then free_lun,lun
;
!cursor=oldcursor ; return cursor to original state
!batch=oldbatch   ; return batch mode flag to original state
;
return
end
