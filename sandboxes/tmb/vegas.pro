pro vegas,help=help,ps=ps,file=file,graph=graph,smooth=smooth
;+
; NAME: VEGAS
;       
;
; ====================================================================
; Syntax: vegas,help=help,ps=ps,file=file,graph=graph,smooth=smooth
; ====================================================================
;
;   vegas examines VEGAS data for X band Rx for W3 
;   -----  uses contents of the STACK 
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
; V8.0 09aug2015 tmb based on acs.pro 
;      31aug2015 tmb modified for 14B_431_08 Cband
;                    TP pair scan 11/12 for TMB vs GBT IDL test
;       1sep2015 tmb C band test modifications 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'vegas' & return & endif 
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
pol=['LL','RR','XX','YY']
;
;fname='/data/gbt/vegas/tmbidl/W3_14B_431_05.dat'
;fname='/home/bania/GBT/VEGAS/W3_14B_431_08.tmb'
;fname='/home/bania/GBT/VEGAS/W3_14B_431_08_scn12.tmb'
;fname='/home/bania/GBT/VEGAS/W3_14B_431_08_scn16.tmb'
;fname='/home/bania/GBT/VEGAS/W3_14B_431_08_scn14.tmb'
fname='/home/bania/GBT/VEGAS/W3_14B_431_08_scn18_20.tmb'
;
if KeyWord_Set(file) then openw,lun,fname,/get_lun
;
;title=' W3 VEGAS Tests X band Jun 2015 : AGBT14B_431_08'
title=' W3 VEGAS Tests C band Jun 2015 : AGBT14B_431_08'
label='Bank Pol   Tcal     Ton    Toff  Tsys  Tpeak  sigTpk RMS' 
units='             K       K       K     K      K      K    mK'
fmt='(a4,2x,a2,2x,f7.5,1x,3(f6.2,1x),2(f6.4,1x),f6.1)'
;
clearset
setsrc,'W3'
settype,'ON'
setid,'H107a'
;setscan,14
setrange,18,20
;
;setx,1500,6000
;setx,2500,7000
;setx,2000,5000
setx,2500,5500
!nfit=5
;nrset,4,[1500,2545,3155,3740,4495,4620,5265,6500]
;nrset,4,[2500,3535,4440,4740,5510,5677,6292,7000]
;nrset,4,[2000,2500,2890,3215,3700,3760,4490,5000]
nrset,3,[2500,3083,3485,3890,4360,5500]
!ngauss=1 
;!bgauss=3780 & !egauss=4470
;!bgauss=4800 & !egauss=5482
;
!bgauss=3891 & !egauss=4368
;
; polarization loop 
;
;for j=0,1 do begin  ; X band Rx
for j=2,3 do begin   ; C band Rx
    setpol,pol[j] 
    clrstk & select 
;
case pol[j] of
              'LL':begin & LLpeak=dblarr(!acount) & end
              'RR':begin & RRpeak=dblarr(!acount) & end 
              'XX':begin & XXpeak=dblarr(!acount) & end 
              'YY':begin & YYpeak=dblarr(!acount) & end 
             else: begin & print,'Bad polarization!' & return & end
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
    if pol[j] eq 'XX' then XXpeak[kount]=tpeak 
    if pol[j] eq 'YY' then YYpeak[kount]=tpeak 
;
    rms,sigma,5260,6500
;    noise=sigma     ; baseline rms in mK
    noise=sigma*1.d3     ; baseline rms in mK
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
;                                  zline  & hline,4.24 & pause & end
                                  zline  & hline,4.0 & pause & end
                    else: begin & scaley & xx & rrlflag & 
;                                  zline  & hline,4.24 & pause & end
                                  zline  & hline,4.0 & pause & end
;                    else: reshow
       endcase
    endif
;
 kount=kount+1
 endfor ; i loop
endfor  ; j loop
;
;LLmean=mean(LLpeak) & LLsig=stddev(LLpeak)
;RRmean=mean(RRpeak) & RRsig=stddev(RRpeak)
;LLaverage='LLmean  = '+fstring(LLmean,'(f6.3)')+' +/- '+fstring(LLsig,'(f6.3)')
;RRaverage='RRmean  = '+fstring(RRmean,'(f6.3)')+' +/- '+fstring(RRsig,'(f6.3)')
;LRratio=  'LRratio = '+fstring(LLmean/RRmean,'(f6.3)')
;print,LLaverage & print,XXaverage & print,LRratio
;
XXmean=mean(XXpeak) & XXsig=stddev(XXpeak)
YYmean=mean(YYpeak) & YYsig=stddev(YYpeak)
XXaverage='XXmean  = '+fstring(XXmean,'(f6.3)')+' +/- '+fstring(XXsig,'(f6.3)')
YYaverage='YYmean  = '+fstring(YYmean,'(f6.3)')+' +/- '+fstring(YYsig,'(f6.3)')
XYratio=  'XYratio = '+fstring(XXmean/YYmean,'(f6.3)')
print,XXaverage & print,YYaverage & print,XYratio
;
if KeyWord_Set(file) then begin
;printf,lun,LLaverage & printf,lun,RRaverage & printf,lun,LRratio
printf,lun,XXaverage & printf,lun,YYaverage & printf,lun,XYratio
endif
;
If Keyword_Set(file) then free_lun,lun
If Keyword_Set(ps) then printoff
;
!cursor=oldcursor
;
return
end
