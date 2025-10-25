;+
; NAME:
;       WHAM
;
;            ==================================
;            Syntax: wham, nrx1, nrx2, pol, cal
;            ==================================
;
;   wham  Make daily average with editing capability.
;         nrx1: first rx to average (1-8; default=1)
;         nrx2: second rx to average (1-8; default=8)
;         pol: polarizations to process (LL, RR, XX, YY, cir, lin, L+R, X+Y)
;              (cir-> both LL,RR; lin-> both XX,RR; default 'cir')
;         cal: calibration filename (including path)
;              (default='none') 
; 
;   Note: the source must be set (e.g., setsrc,'W3')
;
; MODIFICATION HISTORY:
; V5.0 July 2007
;      23Jan08 dsb Change Input parameters with option to avg pols.
;                  Incorporate flags using new flags procedure.
;                  Add calibration.
;      23Feb09 dsb Add GBT 7-alpha (C-band) configuration.
;                  Add linear polarization.
;      16Feb11 dsb Add He3 test configuration.
;      12Dec12 dsb Zero out Tsys and Tintg for excluded data ala LDA
;-
pro wham,nrx1=nrx1,nrx2=nrx2,pol=pol,cal=cal
;
on_error,!debug ? 0 : 2
compile_opt idl2
;
bmark=!bmark            ; turn off nregion display
!bmark=0 
;
; set the defaults
;
if (n_elements(nrx1) eq 0) then nrx1=1
if (n_elements(nrx2) eq 0) then nrx2=8
if (n_elements(pol) eq 0) then pol='cir'
if (n_elements(cal) eq 0) then cal='none'
; check that the rx order is correct
if (nrx2 lt nrx1) then begin
                       print,'nrx2 (second parameter) >= nrx1 (first parameter)'
                       return
                       end
;
; determine the number final averaged spectra
;
nrx=nrx2-nrx1+1
case pol of
            'LL':npol=1
            'RR':npol=1
            'XX':npol=1
            'YY':npol=1
           'cir':npol=2
           'lin':npol=2
           'L+R':npol=1
           'X+Y':npol=1
            else: begin
                  print,'Not a valid polarization'
                  print,'Enter: LL, RR, XX, YY, cir, lin, L+R, or X+Y'
                  return
                  end
endcase

;
; determine the lineid and label
;
lid=['rx1','rx2','rx3','rx4','rx5','rx6','rx7','rx8']
config=!config
;
case config of
           -1: begin
               print
               print,'Need to specify ACS configuration for correct flags!!!'
               print
               print,'!config = 0 for GBT 3-Helium flags'
               print,'!config = 1 for GBT 7-alpha (X-band) flags'
               print,'!config = 2 for GBT 7-alpha (C-band) flags'
               print,'!config = 3 for ARECIBO 3-Helium flags'
               print,'!config = 4 for GBT 3-Helium testm3'
               print,'!config = 5 for GBT 3-Helium version4'
               print
               return
               end
            0: llabel=['HE3a','A91 ','B115','A92 ','HE3b','HE++','G131','G132']
            1: llabel=['H89 ','H88 ','H87 ','HE3 ','H93 ','H92 ','H91 ','H90 ']
            2: llabel=['H107','H104','H105','H106','H108','H109','H110','H112']
            4: llabel=['HE3a','A91 ','HE3b','B115','HE3c','X211','HE3d','G132']
            5: llabel=['HE3a','A91 ','HE3b','B115','HE3c','X211','HE3d','G131']
         else: begin
               print,'ACS CONFIGURATION NOT SUPPORTED!!!! Check !config value'
               return
               end
endcase

;
; loop through different rx's and pol's
;
for irx=nrx1,nrx2 do begin
    for ipol=1,npol do begin
        ; set parameters for select
        settype, 'ON'
        setid, lid[irx-1]
        if (ipol eq 1) then begin
            case pol of
                  'LL':setpol,'LL'
                  'RR':setpol,'RR'
                  'XX':setpol,'XX'
                  'YY':setpol,'YY'
                  'LL':setpol,'LL'
                 'L+R':setpol,'*'
                 'X+Y':setpol,'*'
                 'cir':setpol,'LL'
                 'lin':setpol,'XX'
            endcase
        endif else begin
            case pol of
                'cir':setpol,'RR'
                'lin':setpol,'YY'
            endcase
        endelse
        ; select records from the stack
        clrstk
        select
        ; run bam to look at data
        bam,exclude,cal=cal
        ; reset header parameters
        tagid, llabel[irx-1]
        foo1=strtrim(string(!this_epoch),2)
        foo2=strtrim(string(!data_type),2)
        tagtype, foo2 + ':' + foo1
        !b[0].obsid=byte(!obs_config)
        ; change header if averaging over polarizations
        if (pol eq 'L+R') then tagpol, 'L+R'
        if (pol eq 'X+Y') then tagpol, 'X+Y'
        xx
        flags
        !lastns=!lastns+1
        lastns=!lastns
        print,'To be saved in NSAVE= '+fstring(lastns,'(i4)')+' '  
        ans=get_kbrd(1)
        ; Put new data in nsave IF spectrum not composed of NaNs
        IF finite(!b[0].tsys) EQ 1 AND total(exclude EQ 0) NE 0 THEN BEGIN
           putavns,lastns
        ENDIF ELSE BEGIN
           !b[0].tintg = 0
           IF ~finite(!b[0].tsys) THEN BEGIN
              !b[0].data = 0
              !b[0].tsys = 999
              !b[0].tsys_on = 999
              !b[0].tsys_off = 999
           ENDIF
           putavns,lastns
        ENDELSE
;        print,'Save in NSAVE= '+fstring(lastns,'(i4)')+' ? (y or n)'  
;        ans=get_kbrd(1)
;        case ans of
;                'y': begin
;                     putavns,lastns
;                     end
;              else : begin
;                     print, 'Enter new NSAVE location (0 aborts)'
;                     read,lastns
;                     if (lastns le 0) then begin
;                                           print,'Data NOT saved!'
;                                           goto, loop
;                                           end
;                     putavns,lastns
;                     !lastns=lastns
;                     end
;        endcase
;
;    loop:
    end
end
;
clearset         ;  clear the SELECT search parameters
!bmark=bmark     ;  restore bmark flag to initial state
;
return
end

