;+
;NAME: rrlFlag.pro 
;
;PURPOSE: Procedure to calculate RRL channel locations and draw flags.
;   
;CALLING SEQUENCE: 
;
;INPUTS:  
;
;OPTIONAL KEYWORDS:
;     -hydrogen:   flag hydrogen transitions
;     -helium:     flag helium transitions
;     -carbon:     flag carbon transitions
;     -nmin:       minimum n to flag
;     -nmax:       maximum n to flag
;     -dnmax:      maximum dn to flag   
;
;OUTPUTS:
;
;EXAMPLE: rrlflag, dnmax=10
;
;MODIFICATION HISTORY:
;    07 Feb 2011 - Dana S. Balser
;-

pro rrlFlag, hydrogen=hydrogen, helium=helium, carbon=carbon, nmin=min, nmax=nmax, dnmax=dnmax
;
On_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
;

;set defaults
if (n_elements(hydrogen) eq 0) then hydrogen=1
if (n_elements(helium) eq 0) then helium=1
if (n_elements(carbon) eq 0) then carbon=1
if (n_elements(nmin) eq 0) then nmin=40
if (n_elements(nmax) eq 0) then nmax=250
if (n_elements(dnmax) eq 0) then dnmax=7

; get header info
restFreq = !b[0].rest_freq/1.e6
refChan = !b[0].ref_ch
bw = !b[0].bw/1.e6
nchan = !b[0].data_points
deltaFreq = !b[0].delta_x/1.e6
; calculate freq of first and last channel
startFreq = -1.0*float(refChan)*deltaFreq + restFreq
endFreq = float(nchan - refChan)*deltaFreq + restFreq
; calculate min/max frequency in band
minFreq = min([startFreq, endFreq])
maxFreq = max([startFreq, endFreq])


; 3He+:
freq = 8665.649905
if (freq lt maxFreq) and (freq gt minFreq) then begin
    chan=(freq - restFreq)/deltaFreq + refChan
    label='^3He^+'
    xmin = !x.crange[0]
    xmax = !x.crange[1]
    if (!xx[chan] gt xmin) and (!xx[chan] lt xmax) then begin
        flg_id,chan,textoidl(label),!magenta
    endif
endif


; RRLs: loop through (n,dn)
for i=nmin,nmax do begin
    for j=1,dnmax do begin
        ; determine the color based on RRL order
        case j of
            1 : color=!cyan
            2 : color=!red
            3 : color=!green
            4 : color=!blue
            5 : color=!purple
            6 : color=!forest
            7 : color=!yellow
            else : color=!gray
        endcase
        ; Hydrogen
        if (hydrogen eq 1) then begin
            freq = rydberg(i, j, 'H')
            if (freq lt maxFreq) and (freq gt minFreq) then begin
                chan=(freq - restFreq)/deltaFreq + refChan
                label='H'+ strtrim(i,2) + '(' + strtrim(j,2) + ')'
                xmin = !x.crange[0]
                xmax = !x.crange[1]
                if (!xx[chan] gt xmin) and (!xx[chan] lt xmax) then begin
                    flg_id,chan,textoidl(label),color
                endif
            endif
        endif
        ; Helium
        if (helium eq 1) then begin
            freq = rydberg(i, j, 'He')
            if (freq lt maxFreq) and (freq gt minFreq) then begin
                chan=(freq - restFreq)/deltaFreq + refChan
                ;label='He'+ strtrim(i,2) + '(' + strtrim(j,2) + ')'
                label=' '
                xmin = !x.crange[0]
                xmax = !x.crange[1]
                if (!xx[chan] gt xmin) and (!xx[chan] lt xmax) then begin
                    flg_id,chan,textoidl(label),color
                endif
            endif
        endif
        ; Carbon
        if (carbon eq 1) then begin
            freq = rydberg(i, j, 'C')
            if (freq lt maxFreq) and (freq gt minFreq) then begin
                chan=(freq - restFreq)/deltaFreq + refChan
                ;label='C'+ strtrim(i,2) + '(' + strtrim(j,2) + ')'
                label=' '
                xmin = !x.crange[0]
                xmax = !x.crange[1]
                if (!xx[chan] gt xmin) and (!xx[chan] lt xmax) then begin
                    flg_id,chan,textoidl(label),color
                endif
            endif
        endif
    end
end


return
end
