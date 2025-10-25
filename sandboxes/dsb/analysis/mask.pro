;+
; NAME:
;       MASK
;
;            ========================
;            Syntax: mask, dsig,index
;            ========================
;
;
; mask   Use NREGION information to extract x/y-axis values for 
; ----   fitting routines.
;
;        RETURNS:  dsig  => rms of masked regions 
;                  index => NREGION locations in current x-axis units
;
;        index is used to parse the x/y-axis arrays for curve fits
;        index contains the channel numbers INSIDE the NREGIONs
;                     
; MODIFICATION HISTORY:
; TMB modified so mask works with any x-axis definition
; V5.0 12 August 2007
; V5.1  6 Decemb 2007 modified to accomodate backwards continuum scans
;      25 Feb 2009 - dsb modified to accomodate backwards velocity or frequency scans
;
; V6.0 June 2009  adopted dsb version
;                 N.B. dsb does not guarantee that the flipped freq
;                 axis works
;  6.1 31aug09 tmb fixed !nrset=0 bug. MASK needs a valid NREGION
;                  definition 
;      20july12 tvw - fixed bug where "index" is filled with all zeros
;                     because the for loop was never executed
;
;-
pro mask,dsig,index     ; returns rms in masked regions and index of nregion locations
;                         index is used to parse the y-axis array for curve fits 
;
on_error,2
compile_opt idl2      ; all integers are 32bit longwords by default
                      ; forces array indices to be [] 
;
; Test to see if any NREGIONs are defined
;
if !nrset eq 0 then begin
   print,'FATAL ERROR !!!'
   print,'NREGIONs are undefined and MASK requires valid NREGION definition'
return
endif
;
nidx=0                                 ; establish size of compacted data arrays
for i=0,(2*!nrset-1),2 do begin
        idchan,!nregion[i+1],xchan1
        idchan,!nregion[i],xchan0
        nidx = nidx + (abs(xchan1[0]-xchan0[0])+1)
        endfor
index=intarr(nidx)
;  load data arrays with just these channels
kount=0
;
for i=0,(2*!nrset-1),2 do begin   
        idchan,!nregion[i+1],xchan1
        idchan,!nregion[i],xchan0
        istep=1
        if xchan0[0] gt xchan1[0] then istep=-1 
        for j=xchan0[0],xchan1[0],istep do begin                 
              index[kount]=j
              kount=kount+1
        endfor
endfor

;
;xx=!xx[index]
;print,xx
yy=!b[0].data[index]
dsig=stddev(yy)
;;
return
end
