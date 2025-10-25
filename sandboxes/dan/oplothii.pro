pro oplothii,color=color,size=size,help=help
;+
; NAME: OPLOTHII
;       
;              =======================================================
;              Syntax:oplothii,color=color,size=size,$
;                                help=help,ps=ps
;              =======================================================
;
;   oplothii    Plot all of the OB stars in Cyg OB2 (Wright et al 2015
;   ----------       and Berlanas et al 2017) on an existing plot
;
;   KEYWORDS: color - the color of the stars
;              size - the size of the stars
;              help - gives this help
;
;-
; MODIFICATION HISTORY:
;
; V8.0 22 May 2018 drr
;
;-
;

; For some reason unknown to me, this will not run when called
;    by another procedure unless something is printed first. I
;    am confused, but it works this way, so I'm leaving it
print,''  
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'oplothii' & return & endif 
;
;print,'HERE0.1'   
if ~keyword_set(color) then color = !blue
if ~keyword_set(size)  then size  = 1

syms,1,size,1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; READ IN AND PLOT THE STARS FROM WISE HII REGION SURVEY ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;   
;print,'HERE1'
fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
;print,'HERE2'
read_table, fname, data=data, /silent
;print,'HERE3'
glong=data.glong
glat=data.glat
vlsr=data.vlsr
neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
oplot, glong, glat, psym=8, color=color

;
;
return
end
