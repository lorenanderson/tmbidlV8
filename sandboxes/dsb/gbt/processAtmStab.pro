;+
;NAME: processAtmStab.pro 
;
;PURPOSE: 
; use atmStab.pro to process tmbidl data 
;   
;CALLING SEQUENCE: processAtmStab, brec, erec
;
;INPUTS:  
;     -brec:       beginning record
;     -erec:       ending record
;
;OPTIONAL KEYWORDS:
;
;OUTPUTS:
;
;
;EXAMPLE: processAtmStab, 0, 8000
;
;MODIFICATION HISTORY:
;    27 Jan 2010 - Dana S. Balser 
;
;-
pro processAtmStab, brec, erec


;set defaults
;if (n_elements(windS) eq 0) then windS=[0.10, 0.25, 0.75, 0.90]

; main loop
for i=brec,erec do begin
    get, i
    srcName = string(!b[0].source)
    id = strmid(srcName, 4, 1)
    ; check that we have a calibrator xxxx+xxxx or yyyy-yyyy
    if (id eq '-') or (id eq '+') then begin 
        pol = string(!b[0].pol_id)
        foo = string(!b[0].scan_type)
        scan_type = strsplit(foo, ':', /extract)
        ; check we have started a peak scan
        if (pol eq 'LL') and (scan_type[0] eq 'AZ') then begin
            atmStab, i
        endif
    endif
end


return
end





