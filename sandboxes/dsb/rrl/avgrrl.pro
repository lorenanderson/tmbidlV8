;+
; NAME: AVGRRL
;
;            ===============================================================
;            Syntax: avgrrl, name, lineoffset = lineoffset, lastns = lastns, 
;               nowham = nowham, nointerp = nointerp, smoothing = smoothing 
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
;                               fit within the 1000 channels used
;                               by processRRL_rvsys.  Input for this
;                               keyword is in channels
;                lastns ==> set this to the last ns slot used.  If
;                           nowham or nointerp keywords are set,
;                           lastns is the first in the ns source
;                           group.  For example, if the LA002 nsaves
;                           start at 1800 and nowham is set, the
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
;                smoothing ==> set to desired smoothing in channels.
;                              Default is 5 channels.
;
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
;-
PRO avgrrl, name, lineOffset = lineOffset, lastns = lastns, $
                  no_wham = no_wham, no_interp = no_interp, $
                  no_baseline = no_baseline, gauss = gauss, $
                  smoothing = smoothing

IF N_Elements(name) EQ 0 THEN BEGIN
    print,'Syntax: avgrrl,source_name,lineOffset=lineOffset,lastns=!lastns, $' 
    print,'=================================    in channels ===================='
    print,'          no_wham = no_wham, no_interp = no_interp, $'
    print,'          no_baseline = no_baseline, gauss = gauss'     
    print, 'Must specify a source name! Returning....'
    RETURN
ENDIF
IF Keyword_Set(gauss) THEN BEGIN
    no_wham = 1
    no_baseline = 1
    no_interp = 1
    smoothing = 0
ENDIF
IF N_Elements(lineOffset) NE 0 THEN lineOffset = lineOffset ELSE lineOffset = 0
IF N_Elements(lastns) NE 0 THEN !lastns = lastns ELSE lastns = !lastns
IF N_Elements(smoothing) EQ 0 THEN smoothing = 5   ; reduce amount of smoothing
setsrc, name

; Turn off write protection
redo_nson = 0
IF !protectns THEN BEGIN
    print, 'NSave write protection is on.  Would you like to turn it off while quickline is running? (y/n)'
    pause,ians
    IF StrUpCase(ians) EQ 'Y' THEN BEGIN
        nsoff
        redo_nson = 1
    END
ENDIF

; Wham them!
IF ~Keyword_Set(no_wham) THEN wham
!lastns = lastns + 16

; Interpolate lines
IF ~Keyword_Set(no_interp) THEN BEGIN
    getns, lastns + 16
    processRRL_rvsys, name, 'LL', lineOffset = lineOffset, /noquery
    tagtype,'7A'
    putns, lastns + 24 & !lastns = lastns + 24
    processRRL_rvsys, name, 'RR', lineOffset = lineOffset, /noquery
    tagtype,'7A'
    putns, lastns + 32 & !lastns = lastns + 32

; Average both polarizations
    clrstk
    add, lastns + 24
    add, lastns + 32
    avgstk, 2
    tagpol,'L+R'
    tagtype,'7A'
    gname ; pack L-gal and B-gal as string in !b[0].cmt
    putns, lastns + 33
ENDIF
!lastns = lastns + 33

; Remove baselines
setx, 0, 1000
IF ~Keyword_Set(no_baseline) THEN BEGIN
    unhappy = 1
    WHILE unhappy DO BEGIN
        getns, lastns + 33
        xx
;    h00, lineoffset = lineoffset
        h00
        print, 'Number of nregions (0 uses last nregions):'
        pause,ians
        IF fix(ians) NE 0 THEN nrset, ians
        nron  ;  turn of nregion boxes
        print, 'Order of Baseline fit?'
        pause, ians
        bb, ians
;        
        print, 'Are you happy with this '+fstring(ians,'(i2)')+' order fit? (y/n)'
        pause, ians
        IF StrUpCase(ians) EQ 'Y' THEN unhappy = 0 
     ENDWHILE
     flagoff & history & flagon 
     nsoff & tagtype,'7A B'
     putns, lastns + 34
ENDIF
!lastns = lastns + 34

; Smooth lines resolution
IF smoothing NE 0 THEN BEGIN
    getns, lastns + 34
    batchon & smo, smoothing & batchoff 
    tagtype,'7A B S'
    putns, lastns + 35
END
!lastns = lastns + 35

; Fit gaussians
getns, lastns + 35
setx, 0, 1000

; Change to mK, save state first
yunits = !b[0].yunits 
mk
ymin=min(!b[0].data[0:1000],max=ymax)
yrange=abs(ymax-ymin) & yincr=0.05*yrange
!y.range=[ymin-yincr,ymax+yincr]
xx
zline
h00
;        
unhappy = 1
WHILE unhappy DO BEGIN
;    print, 'Number of Gaussians to fit to this spectrum:'
;    read, ans
;    gg, ans
    gg, 1                       ; assume only one gaussian component
    
    print, 'Are you happy with this fit? (y/n)'
    pause, ians
    IF StrUpCase(ians) EQ 'Y' THEN unhappy = 0 ELSE BEGIN
        unhappy = 1
        getns, lastns + 35
        setx, 0, 1000
        yunits = !b[0].yunits
        mk
        ymin=min(!b[0].data[0:1000],max=ymax)
        yrange=abs(ymax-ymin) & yincr=0.05*yrange
        !y.range=[ymin-yincr,ymax+yincr]
        xx
        zline
        h00
    ENDELSE
ENDWHILE
flagon & history & flagoff
tagtype,'7A B S G'

putns, lastns + 36 & !lastns = lastns + 36
!b[0].yunits = yunits           ; Put units back

; Fetch fit parameter information from HISTORY
batchon & rehash, paramvals = pvals & batchoff
height = pvals.height[0]
eheight = pvals.errheight[0]
width = pvals.width[0]
ewidth = pvals.errwidth[0]
center = pvals.center[0]
ecenter = pvals.errcenter[0]
;
;batchon & rehash & batchoff
;height =  !a_gauss[0]
;eheight = !g_sigma[0]
;width =   !a_gauss[2]
;ewidth =  !g_sigma[2]
;center =  !a_gauss[1]
;ecenter = !g_sigma[1]
;
; Convert from channels to velocity
;
; 0.373 translates into 9811.1959 MHz which is H87alpha
; nu=9811.1959    ; <== freq inferred from LDA's code
; H87 alpha rest frequency is 9816.86  1HI          87.    1.
; 0 CENTER FREQ=  9812.0000 BW= 50.0 4096.
nu=9816.867d    ; use the band center freq
srcvel=!b[0].vel/1.d3
bw=!b[0].bw/1d6
nchn=!data_points
dnu=bw/nchn
dvel=(dnu/nu)*!light_c
;
;vlsr = (center+lineOffset)*dvel - 239.84 + srcvel  <=== dsb parses differently?
vlsr = (center-lineOffset)*dvel - 239.84 + srcvel
evlsr = ecenter*dvel
fwhm =  width*dvel
efwhm = ewidth*dvel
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
lgal=!b[0].l_gal & bgal=!b[0].b_gal
print,src,lgal,bgal,vlsr,evlsr,height,eheight,fwhm,efwhm, $
      format='(a7,5x,2f7.3,f8.1,f5.2,f6.1,f5.2,f5.1,f5.2)'
;
; Turn nsave protection back on if needed
IF redo_nson THEN nson
;
xroll ; return x-axis to full span minus ACS filter roll off
freey ; return y-axis to full span
nroff ; turn off nregion boxes
;
return
END
