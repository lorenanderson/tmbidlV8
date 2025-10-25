PRO avgrrl, name, lineOffset = lineOffset, lastns = lastns, $
                  no_wham = no_wham, no_interp = no_interp, $
                  no_baseline = no_baseline, no_rfi = no_rfi, no_gauss=no_gauss, gauss = gauss, $
                  smoothing = smoothing,recmin=recmin,recmax=recmax, $
                  transition = transition,chPlus=chPlus,chMinus=chMinus, $
                  lines = lines, pol=pol, refnsave = refnsave, help=help, $
                  auto = auto, offset = offset, outfile=outfile
;+
; NAME: AVGRRL
;
;            ===============================================================
;            Syntax: avgrrl, name, lineoffset = lineoffset, lastns = lastns, 
;               nowham = nowham, nointerp = nointerp, smoothing =
;               smoothing, recmin=recmin, recmax=recmax, $
;               transition = transition,chPlus=chPlus,chMinus=chMinus, 
;               lines=lines, pol=pol, help=help
;            ===============================================================
;
;   avgrrl -- Average the 7-alpha ACS configuration and measure source
;   ------    velocity and FWHM.  Based on LDA's "quickline"
;
;                name ==> source name, e.g. LA002
;                gauss ==> set to just fit a gaussian.  This is
;                          the same as setting no_wham, no_interp,
;                          no_baseline and no smoothing = 0
;                lineoffset ==> for negative velocity sources, it is
;                               better to offset the lines so they 
;                               fit within the 1000 or 5000 channels used
;                               by processRRL_rvsys.  Input for this
;                               keyword is in channels
;                lastns ==> set this to the last ns slot used.  If
;                           nowham or nointerp keywords are set,
;                           lastns is the first in the ns source
;                           group.  For example, if the LA002 nsaves
;                           start at 1800 and no_wham is set, the
;                           interpolated lines will be saved in 1816
;                           and 1817.
;                no_baseline ==> if set, will not do baseline removal
;                                Default=0
;                no_interp ==> if set, data will not be interpolated,
;                              it is assumed that they already were
;                              Default=0
;                no_wham ==> if set, data will not be whammed, it is
;                            assumed that they already were
;                            Default=0
;                no_gauss ==> if set, do not perform gaussian fits
;                smoothing ==> set to desired smoothing in channels.
;                              Default is 5 channels.
;                recmin ==> the minimum record to consider (online or offline)
;                recmax ==> the maximum record to consider (online or offline)
;                transition ==> for VEGAS config, allows user to choose subset of lines
;                           observed.  Options are : all, alpha, beta, gamma, molecule
;                           Default: "all"
;                lines ==> the line to reduce, e.g. 'H115a'.  If
;           x              specified, the correct nsave slot will be
;                         used for the specified "transition"'' keyword.
;                chMinus ==> number of channels to use left of the H line
;                chPlus ==> number of channels to use right of the H line
;                auto ==> do the reduction completely automatically.
;                For C-band, this means removing H117, H116, H115, H96, and H95
;                help ==> give help 
;
;-
; 11/14/08 LDA original QUICKLINE
;
; 12aug09 tmb AVGRRL version for Kpc3 data reduction
;             default smoothing is 5 channels
;             more general coding
;             fixed Vlsr bug and cleaned up annotation
; 21aug09 tmb fixed bug that was using too many NSAVE slots
;             this was a vestage from the past versions of the ..RRL...
;             interpolation code
; 24aug09 tmb fixed bug that was still getting the nsave indices wrong...
;
;  V6.1 3sept09 tmb integrate window and range management for KANG integration
;       20jan10 tmb added RMS (mK) in NREGIONs to output
;
;  v7.0 01oct2012 tmb/tvw fixed gname bug and bugs in wham and bam see 
;                         them for further info
;       03oct2012 tmb/dsb modified to accept incomplete/corrupted ACS
;                         data stream
;                         tweaked wham & bam to minimize use keystrokes
;       22jul2013 lda     removed baseline option since now done in bb
;                         added multiple gaussian option
;                         added /auto keyword for wham
;                         added chan and freexy to beginning
;                         changed pause to read for baseline and nrset prompts
;       29jul2014 lda     changed to /semiauto from auto in wham/bam
;                         added recmin/recmax keywords
;       17mar2016 lda     updated for VEGAS config
;                         added chPlus, chMinus, transition keywords
;       18apr2016 lda     added lines keyword
;       02aug2016 lda     added auto keyword
;       15may2020 lda     smooth before baseline removal so you can
;                         better see what's going on
;-
on_error,2
compile_opt idl2
@CT_IN
;
IF N_Elements(name) EQ 0 THEN help=1B
if KeyWord_Set(help) then begin & get_help,'avgrrl' & return & endif
IF Keyword_Set(gauss) THEN BEGIN
    no_wham = 1
    no_baseline = 1
    no_interp = 1
    smoothing = 0
ENDIF
IF N_Elements(lineOffset) NE 0 THEN lineOffset = lineOffset ELSE lineOffset = 0
IF N_Elements(ontype) EQ 0 THEN ontype = 'ON'
IF N_Elements(lastns) NE 0 THEN !lastns = lastns ELSE lastns = !lastns
IF N_Elements(smoothing) EQ 0 THEN BEGIN
   CASE !config OF
      6: smoothing = 16
      7: smoothing = 22
      ELSE: smoothing = 5
   ENDCASE
ENDIF
IF N_Elements(recmin) NE 0 THEN BEGIN
   old_recmin = !recmin
   !recmin = recmin
ENDIF
IF N_Elements(recmax) NE 0 THEN BEGIN
   old_recmax = !recmin
   !recmax = recmax
ENDIF
CASE !config OF
   6: BEGIN
      IF N_Elements(transition) EQ 0 THEN transition = 'ALL'
      CASE StrUpCase(transition) OF
         'ALPHA': BEGIN
            nrec = 44           ; # lines total (22x2pol)
            trackline = 'H103a'
;            refline = 'H95a'    need to change for Spencer's NSAVEs
            refline='H97a'
         END
         'BETA': BEGIN
            nrec = 52
            trackline = 'H129b'
            refline = 'H120b'
         END
         'HEII': BEGIN
            nrec = 14
            trackline = 'HeII164a'
            refline = 'HeII158a'
         END
         'GAMMA': nrec = 16
         'MOLECULE': nrec = 16
         ELSE: nrec = 128
      ENDCASE
      pol1 = 'XX'
      pol2 = 'YY'
      polboth = 'X+Y'
      type = '22A'
      IF N_Elements(chMinus) EQ 0 THEN chMinus = 3000
      IF N_Elements(chPlus) EQ 0 THEN chPlus = 3000
      maxchan = chMinus + chPlus 
   END
   7: BEGIN
      IF N_Elements(transition) EQ 0 THEN transition = 'ALL'
      CASE StrUpCase(transition) OF
         'ALPHA': BEGIN
            nrec = 16           ; # lines total (8x2pol)
            trackline= 'H91a'
            refline = 'H86a'
         END
         'BETA': BEGIN
            nrec = 52
            trackline = 'H129b'
            refline = 'H120b'
         END
         'HEII': BEGIN
            nrec = 14
            trackline = 'HeII164a'
            refline = 'HeII158a'
         END
         'GAMMA': nrec = 16
         'MOLECULE': nrec = 16
         ELSE: nrec = 128
      ENDCASE
      pol1 = 'LL'
      pol2 = 'RR'
      polboth = 'L+R'
      type = '8A'
;      IF N_Elements(chMinus) EQ 0 THEN chMinus = 14000
;      IF N_Elements(chPlus) EQ 0 THEN chPlus = 14000
      IF N_Elements(chMinus) EQ 0 THEN chMinus = 3000
      IF N_Elements(chPlus) EQ 0 THEN chPlus = 3000
      maxchan = chMinus + chPlus 
   END
   ELSE: BEGIN
      nrec = 16
      pol1 = 'LL'
      pol2 = 'RR'
      polboth = 'L+R'
      type = '7A'
      maxchan = 1000
   END
ENDCASE

setsrc, name
freexy
chan

; Turn off write protection
redo_nson = 0
IF !protectns THEN BEGIN
    print, 'NSave write protection is on.  Would you like to turn it off while avgrrl is running? (y/n)'
    pause,ians
    IF StrUpCase(ians) EQ 'Y' OR byte(ians) EQ 10 THEN BEGIN
        nsoff
        redo_nson = 1
    END
ENDIF

;--------------------------------------------------------------------------------
; Wham them!
freexy
makelinelist,linelist=linelist, /noinfo
IF N_Elements(transition) EQ 0 THEN transition = 'ALL'
CASE strUpCase(transition) OF
   'ALPHA': lid=linelist[where(strmid(linelist, 0, 1, /reverse) EQ 'a' AND strmid(linelist, 0, 4) NE 'HeII')]
   'BETA': lid=linelist[where(strmid(linelist, 0, 1, /reverse) EQ 'b')]
   'GAMMA': lid=linelist[where(strmid(linelist, 0, 1, /reverse) EQ 'g')]
   'HEII': lid=linelist[where(strmid(linelist, 0, 4) EQ 'HeII')]
   'MOLECULE': lid=linelist[where(strmid(linelist, 0, 1, /reverse) NE 'a' AND $
                                  strmid(linelist, 0, 1, /reverse) NE 'b' AND $
                                  strmid(linelist, 0, 1, /reverse) NE 'a')]
   ELSE: lid = linelist
ENDCASE

; Set lines to entire list for auto
IF Keyword_Set(auto) THEN lines = lid

; Loop through all specified lines
IF N_Elements(lines) NE 0 THEN BEGIN
   FOR i = 0, N_Elements(lines)-1 DO BEGIN
      nrx1 = (where(lid EQ lines[i]))[0]+1
      IF nrx1 EQ 0 THEN BEGIN
         print, 'Line not found for this configuration.  Returning.'
         RETURN
      ENDIF
      nrx2 = nrx1
      !lastns = lastns + (nrx1-1)*2 ; set this for wham
      IF ~Keyword_Set(no_wham) THEN wham, auto=auto, /semiauto, transition = transition, nrx1 = nrx1, nrx2 = nrx2, offset = offset
      setsrc, name
   ENDFOR
ENDIF ELSE BEGIN
; wham them if lines not set
   nrx1 = 1
   nrx2 = nrec/2
   IF ~Keyword_Set(no_wham) THEN wham, /semiauto, transition = transition, nrx1 = nrx1, nrx2 = nrx2, offset = offset
ENDELSE
!lastns = lastns + nrec
IF N_Elements(lines) NE 0 AND ~Keyword_Set(auto) THEN RETURN

;; Wipe out H117a, H116a, H115a, H96a, H95a
;;;;; NO LONGER NEED TO DO IT THIS WAY 
IF Keyword_Set(auto) AND !config EQ 6 AND StrUpCase(transition) EQ 'ALPHA' THEN BEGIN
   FOR i = lastns+1, lastns+6 DO BEGIN
      getns, i & !b[0].data = !values.f_nan
      putns, i
   ENDFOR
   FOR i = lastns+41, lastns+44 DO BEGIN
      getns, i & !b[0].data = !values.f_nan
      putns, i
   ENDFOR
ENDIF
;--------------------------------------------------------------------------------

; Interpolate lines
IF ~Keyword_Set(no_interp) THEN BEGIN
    ; indices for lastns and maxnsave here need to be incremented by 1 from
    ; what you would think they should be
    processRRL_rvsys, name, pol1, lineOffset = lineOffset, lastns = lastns+2, chPlus=chPlus, chMinus=chMinus, maxNsave = !lastns+1, trackline = trackline, refline = refline, /noquery, /calcchanalpha
    tagtype,type
    putns, !lastns + 1
    !lastns = !lastns + 1

    processRRL_rvsys, name, pol2, lineOffset = lineOffset, lastns = lastns+2, chPlus=chPlus, chMinus=chMinus, maxNsave = !lastns+1, trackline = trackline, refline = refline, /noquery, /calcchanalpha
    tagtype,type
    putns, !lastns + 1 ; extra factor of 1 from interpolated average XX or LL spectrum above
    !lastns = !lastns + 1

; Average both polarizations
    clrstk
    add, lastns + 1 + nrec*1.5   ; XX or LL
    add, lastns + 1 + nrec*2 + 1 ; YY or RR
    avgstk, 2
    tagpol,polboth
    tagtype,type
    src=' '
    gname,src=src ; pack L-gal and B-gal as string in !b[0].cmt
    !b[0].cmt=byte(src)
    putns, !lastns + 1
ENDIF
!lastns = lastns + 1 + nrec*2 + 1 + 1
;--------------------------------------------------------------------------------
; Smooth lines
IF smoothing NE 0 THEN BEGIN
    getns, !lastns
    batchon & smo, smoothing & batchoff 
    tagtype,type + ' B S'
    putns, !lastns + 1
END
!lastns = !lastns + 1

;--------------------------------------------------------------------------------
; Remove baselines
IF ~Keyword_Set(no_baseline) THEN BEGIN
    unhappy = 1
    WHILE unhappy DO BEGIN
        getns, !lastns
        xx
;    h00, lineoffset = lineoffset
        h00
        print, 'Number of nregions (0 uses last nregions):'
        read, nrnum
        IF fix(nrnum) NE 0 THEN nrset, nrnum
        nron  ;  turn of nregion boxes
        print, 'Order of Baseline fit?'
        read, bbnum
        bb, bbnum, /nonrset
        print, 'Are you happy with this '+fstring(bbnum,'(i2)')+' order fit? (y/n)'
        pause, ians
        IF StrUpCase(ians) EQ 'Y' OR byte(ians) EQ 10 THEN unhappy = 0 
     ENDWHILE
     flagoff & history & flagon 
     nsoff & tagtype,type + ' B'
     putns, !lastns + 1
ENDIF ELSE bbnum=1
!lastns = !lastns + 1
;--------------------------------------------------------------------------------

; Fit gaussians
getns, !lastns

; Change to mK, save state first
yunits = !b[0].yunits 
mk
ymin=min(!b[0].data[0:maxchan-1],max=ymax)
yrange=abs(ymax-ymin) & yincr=0.05*yrange
!tmbidl_y_range=[ymin-yincr,ymax+yincr]
xx
zline
h00
velo
setx, -200, 200
xx
print, 'Determine RMS within nregions (right click to exit)'
nrset
IF ~Keyword_Set(no_gauss) THEN BEGIN
   unhappy = 1
   WHILE unhappy DO BEGIN
      print, 'Number of Gaussians to fit to this spectrum:'
      read, numgauss
      gg, numgauss
      !b[1] = !b[0]
      !b[0] = !b[8]
      reshow
      !b[0] = !b[1]
      print, 'Are you happy with this fit? (y/n)'
      pause, ians
      IF StrUpCase(ians) EQ 'Y' OR byte(ians) EQ 10 THEN unhappy = 0 ELSE BEGIN
         unhappy = 1
         getns, !lastns
         setx, !data_points/2.-chminus, !data_points/2.+chplus
         ;yunits = !b[0].yunits
         ;mk
         ymin=min(!b[0].data[0:maxchan],max=ymax)
         yrange=abs(ymax-ymin) & yincr=0.05*yrange
         !tmbidl_y_range=[ymin-yincr,ymax+yincr]
         xx
         zline
         h00
      ENDELSE
   ENDWHILE
   flagon & history & flagoff
   tagtype,type + ' B S G'

   putns, !lastns + 1
   !lastns = !lastns + 1
   !b[0].yunits = yunits        ; Put units back

; Fetch fit parameter information from HISTORY
   batchon & rehash, paramvals = pvals & batchoff
   FOR i = 0, numgauss-1 DO BEGIN
      height = pvals.height[i]
      eheight = pvals.errheight[i]
      width = pvals.width[i]
      ewidth = pvals.errwidth[i]
      center = pvals.center[i]
      ecenter = pvals.errcenter[i]

; Convert from channels to velocity
;
; 0.373 translates into 9811.1959 MHz which is H87alpha
; nu=9811.1959    ; <== freq inferred from LDA's code
; H87 alpha rest frequency is 9816.86  1HI          87.    1.
; 0 CENTER FREQ=  9812.0000 BW= 50.0 4096.
      IF !config EQ 1 THEN nu=9816.867d ELSE nu = 7551.06 ; use the band center freq
      srcvel=!b[0].vel/1.d3
      bw=!b[0].bw/1d6
      nchn=!data_points
      dnu=bw/nchn
      dvel=(dnu/nu)*!light_c
;
;   vlsr = (center-lineOffset)*dvel - 239.84 + srcvel
;   vlsr = (center-lineOffset)*dvel - 129.421 + srcvel
      ;velo & vlsr = !xx[center] & chan
      vlsr = center
      evlsr = ecenter;*dvel
      fwhm =  width;*dvel
      efwhm = ewidth;*dvel
;
      gname=strtrim(string(!b[0].cmt),2) & alias=name+'  <==> '+gname
      print
      print,alias
      print, 'V_LSR = ' + fstring(vlsr, '(f6.1)') + ' +/-' + fstring(evlsr, '(f5.2)') + ' km/s ' + $
             'Tpeak = ' + fstring(height, '(f6.1)') + ' +/-' + fstring(eheight, '(f5.2)') + ' mK ' + $ 
             'FWHM =  ' + fstring(fwhm, '(f5.1)') + ' +/-' + fstring(efwhm, '(f5.2)') + ' km/s'
      print
      print
;
      src=strtrim(string(!b[0].source),2)
      lgal=!b[0].l_gal & bgal=!b[0].b_gal & mask,brms
      print,src,lgal,bgal,vlsr,evlsr,height,eheight,fwhm,efwhm,brms, $
            format='(a7,5x,2f7.3,f8.1,f5.2,f6.1,f5.2,f5.1,f5.2,f6.3)'
   ENDFOR
ENDIF
;--------------------------------------------------------------------------------

; Turn nsave protection back on if needed
IF redo_nson THEN nson
;
xroll ; return x-axis to full span minus ACS filter roll off
freey ; return y-axis to full span
nroff ; turn off nregion boxes
;
IF N_Elements(old_recmin) NE 0 THEN !recmin = old_recmin
IF N_Elements(old_recmax) NE 0 THEN !recmax = old_recmax
;
@CT_OUT
;
; write to file
IF N_Elements(outfile) NE 0 AND ~Keyword_Set(no_gauss) THEN BEGIN
   openu, lun, outfile, /get_lun, width=1000, /append
   printf, lun, src, lgal, bgal, lastns, bbnum, vlsr,evlsr,height,eheight,fwhm,efwhm,brms
   free_lun, lun
ENDIF
return
END
