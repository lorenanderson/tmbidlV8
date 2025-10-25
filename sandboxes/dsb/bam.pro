;+  
; NAME:
;      BAM
;
;             -------------------------
;             Syntax: bam, exclude, cal
;             -------------------------
;
;   bam.pro   ACCUM and AVE the records in the STACK
;   -------   Displays each scan pair and offers options: 
;             delete from the average (i.e. no ACCUM)              
;             and/or RFI excision
;             cal: calibration filename (including path)
;                  (default is NOT to calibrate)
;
;             RTR adds writes to a message file 505
;
; V5.0 July 2007
;      25Jan08 dsb add calibration 
;      23Feb09 dsb add linear polarization.
;      12Dec12 dsb add exclude parameter to handle bad data ala LDA
;-   
pro bam,exclude,cal=cal
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
; set defaults
; 
if (n_elements(cal) eq 0) then cal='none'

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

;
; import calibration from a file
;
if (cal ne 'none') then begin
    cf = fltarr(8,2)
    a=' '
    hdr1=' ' & hdr2=' ' ; file starts with 2 header lines
    ; open filename cal
    openr,lun,cal,/get_lun  
    ; read header
    readf,lun,hdr1 & readf,lun,hdr2 &
    ; read CF
    while not eof(lun) do begin
        readf,lun,a
        xa=strsplit(a,' ',count=cols,/extract)
        irx = float(xa[0])
        ipol = float(xa[1])
        cf[irx-1,ipol-1] = float(xa[2])
    endwhile
    free_lun,lun
endif

;
; loop through the stack
;
tossed=0.0d
exclude = lonarr(!acount)
for i=0,!acount-1 do begin 
    acquire,abs(!astack[i])

    ; calibrate
    if (cal ne 'none') then begin
        ; find the calibration factor index
        irx = 0L
        ipol = 0L
        line_id = strtrim(!b[0].line_id,2)
        reads, line_id, irx, format='(2x,i1)'
        pol_id = strtrim(!b[0].pol_id,2)
        case pol_id of
                  'XX': ipol=1
                  'LL': ipol=1
                 'LCP': ipol=1
                  'YY': ipol=2
                  'RR': ipol=2
                 'RCP': ipol=2
                  else: begin
                        print, 'Not a valid polarization: ', pol_id
                        return
                        end
        endcase
        print, irx, ipol, cf[irx-1,ipol-1]
        ; scale the data, tsys, and tcal
        !b[0].data=cf[irx-1,ipol-1]*!b[0].data
        !b[0].tsys_on = cf[irx-1,ipol-1]*!b[0].tsys_on
        !b[0].tsys_off = cf[irx-1,ipol-1]*!b[0].tsys_off
        !b[0].tsys = cf[irx-1,ipol-1]*!b[0].tsys
        !b[0].tcal = cf[irx-1,ipol-1]*!b[0].tcal
    endif

    xx
    hdr
    print,'RECORD NUMBER = ' + fstring(!astack[i],'(i6)')
    start=ceil(0.05*!data_points)
    stop =!data_points - start 
    try_again:
    rms,sigma,start,stop             ;  calculate RMS in inner 90% of channels
    recno=abs(!astack[i])
    IF finite(!b[0].tsys) THEN BEGIN
        print,'Include in average? (y=yes x=enter RFI excision mode anything else means NO)'
        ans=get_kbrd(1)
    ENDIF ELSE BEGIN
        ans = 'n'
        print, 'Spectrum is NaNs - excluding from further analysis.'
    ENDELSE
    case ans of
                'y': accum
                'x': begin
                     cursor=!cursor
                     !cursor=1         ; force cursor on
                     print,'Is RFI simple (s) or complex (c) ?'
                     ians=get_kbrd(1)
                     case ians of 
                                  's': begin
                                       print,'Set xrange with cursor:'
                                       setx & xx &
                                       rfi                 
                                       data_edited,recno,'simple'
                                       end
                                  'c': begin
                                       print,'Set xrange with cursor:'
                                       setx & xx &
                                       print,'Input # NREGIONs for MRSET'
                                       nreg=0
                                       read,nreg,prompt='Input # nregs: '
                                       mrset,nreg
                                       print,'Input order of baseline fit: '  
                                       read,nreg,prompt='Input baseline nfit'        
                                       nrfi,nreg
                                       data_edited,recno,'complex'
                                       end
                                 else: begin
                                       print,'Not trying RFI excision'
                                       goto, try_again
                                       end 
                                   endcase
                     print,'<CR> to return'
                     ians=get_kbrd(1)  ; the pause that refreshes
                     xroll & xx &
                     !cursor=cursor
                     goto, try_again
                     end
              else : begin
                     print, 'Not averaging rec#'+ $
                             fstring(abs(!astack[i]),'(I10)')
                     exclude[i] = 1
                     ;tossed=tossed+!b[0].tintg 
                     ;data_tossed,recno,tossed
                     end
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
