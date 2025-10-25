;+
; NAME:
;       nrset
;
;            ======================
;            Syntax: nrset, n, nreg
;            ======================
;
;  nrset    Sets NREGION mask in x-axis units.
;  -----    If !cursor=1 then set with the cursor: nrset,#_regions_to_set
;                            else nrset,3,[1510,1790,1965,2090,2300,2475] 
;                                       |=#_regions_to_set
;
;           n     is the number of nregions to set 
;           nreg  is array of x-axis value pairs of (begin,end)
;                 i.e. [b1,e1,b2,e2,b3,e3, ...]
;
; V5.0 July 2007  modified to use !flag better
;      06 Feb 09 (dsb) modify to use cursor right-click to define
;                      number of nregions ala GBTIDL. No parameters
;                      will use the cursor by default.
;
;-
pro nrset,n,nreg     ;  n is the number of nregions to set 
                     ;  nreg is array of x-axis value pairs of (begin,end)
                     ;  i.e. [b1,e1,b2,e2,b3,e3, ...]
                     ;  
;
on_error,2
compile_opt idl2

; save cursor/flag state
cursor_state=!cursor
flag_state=!flag
; stop cursor routine from writing
!flag=1
; zero out old nregions
nmax=n_elements(!nregion)-1
!nregion[0:nmax]=0.

; check if using cursor 
if n_params() eq 0 then begin
; use cursor to get nregions
    curon
    kount=0
    i=0
    while (1) do begin
        kount=kount+1
        ; left mark of region
        ccc,xpos,ypos
        ; break if odd, right click
        if (!mouse.button eq 4) then begin
            !nrset=kount-1
            mask,dsig
            if !batch eq 0 then print,'RMS in NREGIONs = ', dsig
            break
        endif
        idchan,xpos,xchan
        !nregion[i]=!xx[xchan]
        i=i+1
        ; right mark of region
        ccc,xpos,ypos
        idchan,xpos,xchan
        !nregion[i]=!xx[xchan]
        i=i+1
        print,'set nreg= ',kount,!nregion[i-2],!nregion[i-1],$
              format='(a10,I3,2f9.2)'
    endwhile
endif else begin
    ; use parameters to get nregions
    !nrset=n
    nr=fltarr(2*!nrset)
    nr=nreg
    print,nr
    kount=0
    for i=0,2*(!nrset-1),2 do begin
        kount=kount+1
        idchan,nr[i],xchan
        !nregion[i]   = !xx[xchan]
        idchan,nr[i+1],xchan
        !nregion[i+1] = !xx[xchan]
        print,'set nreg= ',kount,!nregion[i],!nregion[i+1],$
              format='(a10,I3,2f9.2)'
    endfor
    mask,dsig
    if !batch eq 0 then print,'RMS in NREGIONs = ', dsig
endelse

; mark flags
for i=0,2*!nrset-1 do flag,!nregion[i]

; return cursor and flag state
!flag=flag_state    
!cursor=cursor_state

return
end

