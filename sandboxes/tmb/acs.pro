pro acs,help=help,ps=ps,file=file,graph=graph,smooth=smooth
;+
; NAME: ACS
;       
;
; ====================================================================
; Syntax: acs,help=help,ps=ps,file=file,graph=graph,smooth=smooth
; ====================================================================
;
;   acs examines ACS data for X band Rx for W3 
;   ---  uses contents of the STACK 
;          fits baseline and single gaussian => assumes nregions set
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file 
;             /file   prints to file
;             /graph  plots each spectrum
;             /smooth issues smov,3. command
;
;-
; MODIFICATION HISTORY:
;
; V8.0 06aug2015 tmb
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'acs' & return & endif 
;
if Keyword_Set(ps) then printon
;
oldcursor=!cursor
!cursor=-1        ; turn off cursor 
!deja_vu=0
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
pol=['LL','RR']
;
fname='/home/bania/GBT/VEGAS//W3_14B_431_05.tmb'
;
if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
title=' W3 ACS Tests X band Dec 2014 : AGBT14B_431_05'
label='Bank Pol   Tcal    Ton    Toff  Tsys  Tpeak  sigTpk RMS' 
units='             K      K      K     K      K      K    mK'
fmt='(a3,2x,a2,2x,f7.5,1x,3(f6.2,1x),2(f6.4,1x),f4.1)'
;
clearset
setsrc,'W3'
settype,'ON'
setx,1500,2500
!nfit=5
nrset,4,[1500,1675,1820,1955,2145,2155,2275,2500]
!ngauss=1 & !bgauss=1950 & !egauss=2150
;
; polarization loop 
;
for j=0,1 do begin
    setpol,pol[j] 
    clrstk & select 
;
case pol[j] of
              'LL':begin & LLpeak=dblarr(!acount) & end
              else:begin & RRpeak=dblarr(!acount) & end 
endcase
;
kount=0
; loop through STACK
for i=0,!acount-1 do begin
    fetch,!astack[i] 
    bank=strtrim(string(!b[0].proc_id),2) 
    tagtype,bank    
    if KeyWord_Set(smooth) then smov, 3.0
    dcsub
    bbb,!nfit,/no
    g
    gfits,fitvals
    tpeak=fitvals[0].height
    dsig =fitvals[0].errheight
;
    if pol[j] eq 'LL' then LLpeak[kount]=tpeak 
    if pol[j] eq 'RR' then RRpeak[kount]=tpeak 
;
    rms,sigma,2500,3500
    noise=sigma     ; baseline rms in mK
;
;    tpeak=max(!b[0].data[!x.range[0]:!x.range[1]])
;
    src= strtrim(string(!b[0].source),2) 
    scn=!b[0].scan_num
    lineID=strtrim(string(!b[0].line_id),2)
    freq=!b[0].rest_freq/1.d+6
    polID=strtrim(string(!b[0].pol_id),2)
    type=strtrim(string(!b[0].scan_type),2)
    tcal=!b[0].tcal
    tsysON=!b[0].tsys_on
    tsysOFF=!b[0].tsys_off
    tsys=!b[0].tsys
    elev=!b[0].el 
;
    print & print,label
         if KeyWord_Set(file) and !deja_vu eq 0 then begin
            printf,lun,title & printf,lun,label & printf,lun,units
            !deja_vu=1
         endif
    print,bank,polID,tcal,tsysON,tsysOFF,tsys,tpeak,dsig,noise,format=fmt
    if KeyWord_Set(file) then $
       printf,lun,bank,polID,tcal,tsysON,tsysOFF,tsys,tpeak,dsig,noise,format=fmt
    if KeyWord_Set(graph) then begin
       case 1 of 
              kount eq 1: begin & scaley & xx & rrlflag & 
                                  zline  & hline,4.24 & pause & end
                    else: begin & scaley & xx & rrlflag & 
                                  zline  & hline,4.24 & pause & end
;                    else: reshow
       endcase
    endif
;
 kount=kount+1
 endfor ; i loop
endfor  ; j loop
;
LLmean=mean(LLpeak) & LLsig=stddev(LLpeak)
RRmean=mean(RRpeak) & RRsig=stddev(RRpeak)
LLaverage='LLmean  = '+fstring(LLmean,'(f6.3)')+' +/- '+fstring(LLsig,'(f6.3)')
RRaverage='RRmean  = '+fstring(RRmean,'(f6.3)')+' +/- '+fstring(RRsig,'(f6.3)')
LRratio=  'LRratio = '+fstring(LLmean/RRmean,'(f6.3)')
print,LLaverage & print,RRaverage & print,LRratio
;
if KeyWord_Set(file) then begin
printf,lun,LLaverage & printf,lun,RRaverage & printf,lun,LRratio
endif
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
!cursor=oldcursor
;
return
end
