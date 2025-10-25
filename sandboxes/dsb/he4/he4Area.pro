;+
;NAME: he4Area.pro 
;
;PURPOSE: 
; Fit the area under the H and He RRLs and calculate He/H.  Either
; specify the nregions or use the cursor by default.
;   
;CALLING SEQUENCE: he4Fit, nreg
;
;INPUTS:  
;
;OPTIONAL KEYWORDS:
;     -nreg:       list of nregions (e.g., [123,145,233,267])
;
;OUTPUTS:
;
;EXAMPLE: he4Area
;
;MODIFICATION HISTORY:
;    18 Sep 2009 - Dana S. Balser 
;
;-
pro he4Area, nreg

on_error,2
compile_opt idl2


; save cursor/flag state
cursor_state=!cursor
flag_state=!flag
; stop cursor routine from writing
!flag=1

; assume two nregions
nr=fltarr(4)

; check if using cursor 
if n_params() eq 0 then begin
    ; use cursor to get regions
    curon
    print, 'Set He and then H regions with cursor'
    for i=0,3 do begin
        ccc,xpos,ypos
        idchan,xpos,xchan
        nr[i]=xchan
    endfor
endif else begin
    ; use parameters to get nregions
    for i=0,3 do begin
        idchan,nreg[i],xchan
        nr[i]=xchan
    endfor
endelse

; calculate He area
heArea=0.0
for i=min([nr[0],nr[1]]),max([nr[0],nr[1]]) do begin
    heArea = heArea + !b[0].data[i]
endfor

; calculate H area
hArea=0.0
for i=min([nr[2],nr[3]]),max([nr[2],nr[3]]) do begin
    hArea = hArea + !b[0].data[i]
endfor

; ratio
ratio = heArea/hArea

print, ratio, format = '("4He+/H+ = ", f6.4)'

; return cursor and flag state
!flag=flag_state    
!cursor=cursor_state

return
end
