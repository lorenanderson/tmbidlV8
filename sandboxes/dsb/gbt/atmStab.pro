;+
;NAME: atmStab.pro 
;
;PURPOSE: 
; Use continuum peak scans to measure the atmospheric stability.
;   
;CALLING SEQUENCE: atmStab, rec, windS=windS, windL=windL, outFile=outFile
;
;INPUTS:  
;     -rec:       first rec of Peak to parse
;
;OPTIONAL KEYWORDS:
;     -windS:     small window edges
;     -windL:     long window edges
;     -outFile:   output file (path+name)
;
;OUTPUTS:
;
;
;EXAMPLE: atmStab, rec
;
;MODIFICATION HISTORY:
;    27 Jan 2010 - Dana S. Balser 
;
;-
pro atmStab, rec, windS=windS, windL=windL, outFile=outFile


;set defaults
if (n_elements(windS) eq 0) then windS=[0.10, 0.25, 0.75, 0.90]
if (n_elements(windL) eq 0) then windL=[0.05, 0.30, 0.70, 0.95]
if (n_elements(outFile) eq 0) then outFile='/export/home/duli/dbalser/data/python/weather/data/pyrgeometer/data/atmStab.txt'

; Create arrays.
; We only care about Az scans since we want a constant Tsys(atm).
; Assume the following sequence: Az LL; Az RR; BAz LL; BAz RR
;
m = 4
az = dindgen(m)
el = dindgen(m)
ra = dindgen(m)
dec = dindgen(m)
lst = dindgen(m)
tsys = dindgen(m)
rmsS1 = dindgen(m)
rmsS2 = dindgen(m)
rmsS = dindgen(m)
rmsL = dindgen(m)
ratio = dindgen(m)

; loop through records
j = rec
for i=0,m-1 do begin
    get, j
    xx
    ; source info
    if i eq 0 then begin
        srcName = string(!b[0].source)
        scanNum =  !b[0].scan_num
        datetime = string(!b[0].date)
    endif
    ; position info
    az[i] = !b[0].az
    el[i] = !b[0].el
    ra[i] = !b[0].ra
    dec[i] = !b[0].dec
    lst[i] = !b[0].lst
    ; system temp
    tsys[i] = !b[0].tsys
    ; define short and long windows and calculate rms values of blank sky
    n = !b[0].c_pts
    rmsS1[i] =  stddev( !b[0].data[long(windS[0]*n):long(windS[1]*n)] )
    rmsS2[i] =  stddev( !b[0].data[long(windS[2]*n):long(windS[3]*n)] )
    rmsS[i] = mean([rmsS1[i], rmsS2[i]])
    rmsL[i] =  stddev( [!b[0].data[long(windL[0]*n):long(windL[1]*n)], !b[0].data[long(windL[2]*n):long(windL[3]*n)]] )
    ; take the ratio as a metric of atmospheric stability
    ratio[i] = rmsL[i]/rmsS[i]
    ; pause to see spectrum
    pause
    ; increment scan counter
    j = j + 1
end

ans = ' '
; print out the resutls
print, 'Save data?  Hit return to continue'
read,ans
if (ans eq '') then begin
    openu,lun,outFile,/get_lun 
    ; go to eof
    tmp = fstat(lun) 
    point_lun, lun, tmp.size 
    printf, lun, srcName, datetime, rec, scanNum, mean(az), mean(el), mean(tsys), stddev(tsys), mean(rmsS), stddev(rmsS), mean(rmsL), stddev(rmsL), mean(ratio), stddev(ratio), $
            format='(a10,1x,a24,1x,i5,1x,i5,1x,f6.2,1x,f5.2,1x,8(e14.6,1x))'
    free_lun,lun
endif

return
end
