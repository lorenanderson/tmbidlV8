;+
; NAME:
;      sky_align
;
; 
;         Syntax: sky_align,ns1,ns2,show=show
;         ==============================
;
; rtr 8/10
;-
pro sky_align,ns1,ns2,show=show
;
on_error,2
compile_opt idl2
;
if n_params() ne 2 then begin
                   print,'Incorrect number of arguments'
                   print,'Syntax: sky_align,nsave1,nsave2,\show'
                   return
                   end
;
plotit=0
if keyword_set(show) then begin
    plotit=1
end
copy,0,10
getns,ns1
f1=!b[0].sky_freq/1.0D6
copy,0,11
if plotit eq 1 then begin
    dcsub
    xxf
    pause
endif
getns,ns2
f2=!b[0].sky_freq/1.0D6
copy,0,12
if plotit eq 1 then begin
    dcsub
    reshow
    pause
endif
copy,12,0
df=f2-f1
shift_spec,df
if plotit eq 1 then begin
    dcsub
    reshow,color=!yellow
endif
;
return
end

