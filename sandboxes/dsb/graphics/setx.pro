;+
; NAME:
;       SETX
;
;            ========================
;            Syntax: setx, xmin, xmax
;            ========================
;
;  setx  Set xmin and xmax for x-axis range on SHOW.
;  ----  CURON/CUROFF toggles behavior:
;         If !cursor=1 then set with the cursor
;            else set via command line parameters xmin,xmax
;
; V5.0 July 2007  
;      05 Feb 2009 - (dsb) change behavior to act like GBTIDL
;-
pro setx,xmin,xmax
;
on_error=2
compile_opt idl2
;
!last_x=!x.range            ; remember current scaling
cursor = !cursor            ; remember cursor setting
;
if n_params() eq 0 then begin
    !cursor=1
    ccc,xpos,ypos
    xmin=xpos
    ccc,xpos,ypos
    xmax=xpos
    !x.range=[xmin,xmax]
endif else begin
    !x.range=[xmin,xmax]
end

; return cursor to previous state
!cursor = cursor

;
return
end

