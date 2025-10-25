;+
; NAME:
;       PCIRCLE
;
;            ======================================
;            Syntax: pcircle,xpos,ypos,color,radius
;            ======================================
;
;; pcircle   Plot a circle at input position xpos,ypos in degrees
; --------   Input radius in degrees
;               
;            Only makes sense to use on a position-position plot
;            or a plot with the same units on the x and y axes
;
; V5.0 July 2007 
;-
pro pcircle,xpos,ypos,color,radius
;
on_error,2  ; returns to calling procedure on error
compile_opt idl2      ; all integers are 32bit longwords by default
                      ; forces array indices to be [] 
@CT_IN
;
if (n_params() eq 0) then begin
                     print,'Error in flag call:'
                     print,'Syntax:  pcircle,xpos,ypos,color,radius'
                     print,'                 radius is circle radius'
                     print,'               All angles in degrees'
                     print,'         Default color is green'
                     return
                     endif
;
clr=getcolor('green') ; default color
if (n_params() ge 3) then clr=color
;
; first move to position at theta=0: xpos+radius,ypos
; 
plots,xpos+radius,ypos
; plot the error circle
for theta=0.,360.,.001 do begin
         x=radius*cos(theta) & y=radius*sin(theta) &
         plots,xpos+x,ypos+y,/continue,thick=2.,color=clr
          ;print,theta,xpos+x,ypos+y
end
;
@CT_OUT
return
end
