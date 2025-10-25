pro bam,exclude,auto=auto,semiauto=semiauto,flags=flags,message=message,help=help,offset=offset
;+  
; NAME:
;      BAM
;
;      ===================================================================
;      SYNTAX: bam,exclude,auto=auto,semiauto=semiauto,flags=flags, $
;                  lines=lines,message=message,help=help
;      ===================================================================
;
;   bam   ACCUM and AVE the records in the STACK
;   ---   Displays each scan pair and offers options: 
;         delete from the average (i.e. no ACCUM)              
;         and/or RFI excision
;
;         OUTPUT:  exclude - array of records to ignore
;                            in all further processing
;
;         KEYWORDS:  help     -- gives this help
;                    auto     -- skips queries for each spectrum 
;                                i.e. AUTOmatically averages 
;                                (default is NOT /auto) 
;                    semiauto -- will query if there are multiple
;                                spectra, but will not if there is
;                                only one (default is NOT /semiauto)
;                    message  -- if set asks for reason
;                                that data are bad
;                    flags    -- choose whether and how to show the flags:
;                                0=> NO flags (default) 1=>'rrlflag' 2=> 'flags'
;-
;             RTR adds writes to a message file 505
; V5.0 July 2007
; V7.0 03may2013 tvw - added /help, !debug
;      16jul2013 tmb - added exclude a la lda 
;                      added keywords /message /auto /flags
;      17jul2013 tmb - fixed RFI 'cans' bug
;      29jul2014 lda - added semiauto keyword
;      30jul2014 tmb - tweak and blessed for v8.0
;-   
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
if keyword_set(help) then begin & get_help,'bam' & return & endif
if Keyword_Set(auto) then cans='y'  ; YES include everything in the average
if ~Keyword_Set(flags) then flags=0 
;
flag=!flag     ; force flagon
!flag=1
cursor=!cursor ; force curoff
!cursor=0
bmark=!bmark   ; force nregion display off
!bmark=0
zline=!zline   ; force zline display off
!zline=0
;
tossed=0.0d
exclude=lonarr(!acount>1) ; define exclude array based on STACK
if !acount gt 1 and keyword_set(auto) then semiauto = 0
for i=0,!acount-1 do begin
;   acquire,abs(!astack[i]), offset
; tmb has no idea what 'offset' is used for. does lda?   
      acquire,abs(!astack[i])
   xx
   hdr
   print,'RECORD NUMBER = ' + fstring(!astack[i],'(i6)')
   start=ceil(0.05*!data_points)
   stop =!data_points - start 
   try_again:
   rms,sigma,start,stop         ;  calculate RMS in inner 90% of channels
   recno=abs(!astack[i])
;
;    if Keyword_Set(auto) then goto,auto_mode ; skip the inquiry of /auto set
; sturm und drang over the damn flagging
   case flags of 
      1: rrlflag
      2: flags
      else: 
   endcase
   IF finite(!b[0].tsys) THEN BEGIN ; lda change 16sep12

; Remove rfi
; we have to do this at this after the baselining, so it's a
; bit awkward
      IF ~Keyword_Set(no_rfi) THEN BEGIN
; remove baseline
         !data_points = 8192 ;don't know why this got reset to 4096
          in1 = !data_points*0.1
          in2 = !data_points*0.9
          nfit = 1
          nrset, 1, [in1, in2]
          fitcoeffs=ortho_fit(!xx[in1:in2],!b[0].data[in1:in2],nfit,cfit,rms) ;  John Lyon's fitter 
          !b[0].data[in1:in2]=!b[0].data[in1:in2]-ortho_poly(!xx[in1:in2],fitcoeffs)
          ;setx, in1, in2
          xx
          old_data = !b[0].data

;          unhappy = 1  temporary tmb hack  to figure out lda's wham
           unhappy = 0
          window = 100
          dev = 7
          WHILE unhappy DO BEGIN
             !b[0].data = old_data
             autorfi, window = window, dev = dev, auto = auto
             IF ~Keyword_Set(auto) THEN BEGIN
                print, 'Done with automatic rfi removal? (y/n)'
                pause, ians
             ENDIF ELSE ians = 'Y'
             IF StrUpCase(ians) EQ 'Y' OR byte(ians) EQ 10 THEN unhappy = 0 ELSE BEGIN
                !b[0].data = old_data
                print, 'New RFI window (channels)'
                read, window
                print, 'New RFI deviation: '
                read, dev
                autorfi, window = window, dev = dev, auto = auto
             ENDELSE
          ENDWHILE
          !b[0].data[in1:in2]=!b[0].data[in1:in2]+ortho_poly(!xx[in1:in2],fitcoeffs)

          IF ~Keyword_Set(auto) THEN BEGIN
             print, 'Skip manual rfi editing? (y/n ANYTHING ELSE = "Y")'
             pause, ians
             WHILE StrUpCase(ians) EQ 'N' DO BEGIN
                rfi
                print, 'Skip manual rfi editing? (y/n ANYTHING ELSE = "Y")'
                pause, ians
             ENDWHILE
          ENDIF
       ENDIF
       IF ~Keyword_Set(auto) THEN BEGIN
          print,'Include in average? (y/n ANYTHING ELSE = "Y")'
          pause,cans
       ENDIF
    ENDIF ELSE BEGIN
       cans='n'
       print,'Spectrum is NaNs !!! Excluding from further analysis.'
    ENDELSE
;
auto_mode:
;
    case strupcase(cans) of
                'N': begin
                     print, 'Not averaging rec#'+ $
                             fstring(abs(!astack[i]),'(I10)')
                     exclude[i]=1
                     tossed=tossed+!b[0].tintg 
                     if Keyword_Set(message) then data_tossed,recno,tossed
                     end
              else : accum
    endcase
endfor 
ave 
show
tossed=tossed/60.d
print,fstring(tossed,'(f8.1)')+' Tintg not averaged'
;
!flag=flag         ;  return flag to original state
!cursor=cursor     ;  return cursor to original state
!bmark=bmark       ;  return nregion display mode to original state
!zline=zline       ;  return zline display mode to original state
;
return
end
