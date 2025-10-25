pro oplotstars,color=color,size=size,help=help
;+
; NAME: OPLOTSTARS
;       
;              =======================================================
;              Syntax:oplotstars,color=color,size=size,$
;                                help=help,ps=ps
;              =======================================================
;
;   oplotstars    Plot all of the OB stars in Cyg OB2 (Wright et al 2015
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
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'oplotstars' & return & endif 
;
if ~keyword_set(color) then color = !yellow
if ~keyword_set(size)  then size  = 1

syms,1,size,1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;; READ IN AND PLOT THE STARS FROM WRIGHT ET AL 2015 ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;   

fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
masses=data.mass
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)

; Convert RA and DEC to GL and GB
glactc, ra, dec, 2000., glongw, glatw, 1

; Plot
oplot,glongw,glatw,psym=8,color=color



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;; READ IN AND PLOT THE STARS FROM BERLANAS ET AL 2017 ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;   


fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
data=' '
read_table, fname, data=data, /silent
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
num = n_elements(rah)
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)

; Convert RA and DEC to GL and GB
glactc, ra, dec, 2000., glongb, glatb, 1

; Plot
oplot,glongb,glatb,psym=8,color=color
;
;
return
end
