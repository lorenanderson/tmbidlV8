pro density,rgal,density,nemax=nemax,help=help,noprint=noprint
;+
; NAME: density 
;       
;
; ==================================================================
; Syntax: density,rgal,density,nemax=nemax,help=help,noprint=noprint
; ==================================================================
;
;      ===>  This replaces the single Gaussian approach 
;
;   density  Calculates the electron number density, density,
;   -------  for input Rgal.  Uses Trey's KDE estimator
;            for the Probability Density vs Rgal 
;
;            rgal in kpc
;            nemax and density in #/cm^-3
;
;   KEYWORDS: /help     gives help
;             /nemax    maximum density at KDE peak
;                       default is 1.0 if not set
;             /noprint  if set no messages printed 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 26may2023 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'density' & return & endif 
;
;  read in the KDE table 
fname='/mnt/drang/data/gbt/wim/analysis/data/hii_radial_kde.dat'
;
data=' '
read_table,fname,data=data,/silent
rgkde=data.rgal
kde=data.prob & kde=10^kde
;
if ~Keyword_Set(nemax) then nemax=1.0d ; scale to NeMax
kdemax=max(kde)
scale_factor=nemax/kdemax
;
; find the nearest KDE Rgal to input Rgal
;
match=min(abs(rgkde-rgal))
idx=where(abs(rgkde-rgal) eq match)

density=scale_factor*kde[idx]
;
if Keyword_Set(noprint) then goto,flush
;
   cnemax='Max Ne = '
   crgal='Rgal = ' & cden ='Density' 
   ckpc =' kpc '   & cmthree =' #/cm^3'
;
   msg = cnemax+fstring(nemax,'(f5.2)')+cmthree
   print,msg & print 
   msg = crgal+fstring(rgal,'(f6.2)')+ckpc
   print,msg
   msg = cden+fstring(density,'(f7.3)')+cmthree
   print,msg
; 
flush:
return
end
