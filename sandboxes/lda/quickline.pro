;+
; NAME: QUICKLINE
;
;            ===============
;            Syntax: quickline, name, lineoffset = lineoffset, lastns = lastns, 
;               nowham = nowham, nointerp = nointerp 
;            ===============
;
;   quickline -- Quick analysis of lines for the HII Survey to get
;   -------      velocity and FWHM
;
;                name ==> source name, e.g. LA002
;                gauss ==> set to just fit a gaussian.  This is
;                          the same as setting no_wham, no_interp,
;                          and no_baseline
;                lineoffset ==> for negative velocity sources, it is
;                               better to offset the lines so they 
;                               fit within the 100 channels used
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
;                              Default is 12.
;
; 11/14/08 by LDA
;-
PRO quickline, name, lineoffset = lineoffset, lastns = lastns, $
               no_wham = no_wham, no_interp = no_interp, $
               no_baseline = no_baseline, gauss = gauss

IF N_Elements(name) EQ 0 THEN BEGIN
    print,'Syntax:quickline,name,lineoffset=lineoffset,lastns=!lastns' 
    print,'======================    in channels ===================='
    print, 'Must specify a source name! Returning....'
    RETURN
ENDIF
IF Keyword_Set(gauss) THEN BEGIN
    no_wham = 1
    no_baseline = 1
    no_interp = 1
    smoothing = 0
ENDIF
IF N_Elements(lineoffset) NE 0 THEN lineoffset = 0
IF N_Elements(lastns) NE 0 THEN !lastns = lastns ELSE lastns = !lastns
IF N_Elements(smoothing) EQ 0 THEN smoothing = 12
setsrc, name

; Turn off write protection
redo_nson = 0
IF !protectns THEN BEGIN
    print, 'NSave write protection is on.  Would you like to turn it off while quickline is running?'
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
    processRRL_rvsys, name, 'LL', lineoffset = lineoffset, /noquery
    tagtype,'7A'
    putns, lastns + 30 & !lastns = lastns + 30
    processRRL_rvsys, name, 'RR', lineoffset = lineoffset, /noquery
    tagtype,'7A'
    putns, lastns + 44 & !lastns = lastns + 44

; Average both polarizations
    clrstk
    add, lastns + 30
    add, lastns + 44
    avgstk, 2
    tagpol,'L+R'
    tagtype,'7A'
    putns, lastns + 45
ENDIF
!lastns = lastns + 45

; Remove baselines
IF ~Keyword_Set(no_baseline) THEN BEGIN
    getns, lastns + 45
    curoff
    setx, 0, 1000
    curon
    xx
;    h00, lineoffset = lineoffset
    h00
    print, 'Number of nregions (0 uses last nregions):'
    pause,ians
    IF fix(ians) NE 0 THEN nrset, ians

    unhappy = 1
    WHILE unhappy DO BEGIN
        print, 'Order of Baseline fit?'
        pause, ians
        bb, ians
        
        print, 'Are you happy with this fit?'
        pause, ians
        IF StrUpCase(ians) EQ 'Y' THEN unhappy = 0 ELSE BEGIN
            unhappy = 1
            getns, lastns + 45
            xx
            h00, lineoffset = lineoffset
        ENDELSE
    ENDWHILE
    history
    nsoff
    putns, lastns + 46
ENDIF
!lastns = lastns + 46

; Smooth lines resolution
IF smoothing NE 0 THEN BEGIN
    getns, lastns + 46
    !batch = 1
    smo, smoothing
    putns, lastns + 47
    !batch = 0
END
!lastns = lastns + 47

; Fit gaussians
getns, lastns + 47
curoff
setx, 0, 1000
curon

; Change to mK, save state first
yunits = !b[0].yunits 
mk
xx
zline
h00, lineoffset = lineoffset
        
unhappy = 1
WHILE unhappy DO BEGIN
;    print, 'Number of Gaussians to fit to this spectrum:'
;    read, ans
;    gg, ans
    gg, 1                       ; assume only one gaussian component
    
    print, 'Are you happy with this fit?'
    pause, ians
    IF StrUpCase(ians) EQ 'Y' THEN unhappy = 0 ELSE BEGIN
        unhappy = 1
        getns, lastns + 47
        xx
        zline
        h00, lineoffset = lineoffset
    ENDELSE
ENDWHILE
history
putns, lastns + 48 & !lastns = !lastns + 48
!b[0].yunits = yunits           ; Put units back

; Print out line information
rehash, paramvals = pvals
height = pvals.height[0]
eheight = pvals.errheight[0]
width = pvals.width[0]
ewidth = pvals.errwidth[0]
center = pvals.center[0]
ecenter = pvals.errcenter[0]

; Convert from channels to velocity
vlsr = (center+lineoffset)*0.373 - 239.84+42.5
evlsr = (ecenter)*0.373
fwhm = width*0.373
efwhm = ewidth*0.373

print
print
print, 'Line at ' + StrTrim(vlsr, 2) + '+/-' + StrTrim(evlsr, 2) + ' km/s ' + $
       'of width ' + StrTrim(fwhm, 2) + '+/-' + StrTrim(efwhm, 2) + ' km/s'
print
print

; Turn nsave protection back on if needed
IF redo_nson THEN nson

END
