;+
;
; PCIRCLE
;
; pcircle   plot circle at input position xpos,ypos in degrees
; -------   input radius in degrees
;
; v6.1 Nov 2010 tmb modified so /color is now a keyword             
;-
pro pcircle,xpos,ypos,radius,color=color
;
on_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
                      ; forces array indices to be [] 
@CT_IN      ; color table management 
;
if n_params() eq 0 then begin
              print
              print,'Syntax:  pcircle,xpos,ypos,radius,color'
              print,'               radius is circle radius'
              print,'               All angles in degrees'
              print,'       Default color is !green'
              return
endif
;
if ~Keyword_Set(color) then color=!green
;
; first move to position at theta=0: xpos+radius,ypos
; 
plots,xpos+radius,ypos
; plot the circle
for theta=0.,360.,.001 do begin
    x=radius*cos(theta) & y=radius*sin(theta) &
    plots,xpos+x,ypos+y,/continue,thick=2.,color=color
   ;print,theta,xpos+x,ypos+y
end
;
@CT_OUT
return
end
