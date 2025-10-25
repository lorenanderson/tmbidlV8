pro fwhmN6543,help=help,ps=ps,sprt=sprt
;+
; NAME: fwhmN6543
;       
;
; ====================================================================
; Syntax: fwhmN6543, help=help, ps=ps, grand=grand
; ====================================================================
;
;   fwhmN65543 plots Full Width Half Maximum (fwhm) values with error
;              bars vs dN, order of transition using the data from
;              N6543.dat file.
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /grand  plots epoch = GRAND data red
;            
;
;
; MODIFICATION HISTORY:
;
; V8.0 03mar2020 nb
; 
;-
;
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'fwhmN6543' & return & endif 
;
;
if Keyword_Set(ps) then begin fname = 'fwhmVSdN_N6543' & printon, fname & endif
   
;fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N6543.dat'
;fname='/home/bazarsen/N6543.dat'
fname = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N6543.dat'
data=' '
;
read_table,fname,data=data,/silent
;
kount = n_elements(data)
print, 'number of data points is ', kount

trans=data.trans
fwhm1=data.fwhm
sigfwhm1=data.sigfwhm
epoch=data.epoch
dn=data.dn

fwhm = []
sigfwhm = []
fwhmdn = []


; this part adjusts dNs to spread out data along x axis.

cntdn1 = n_elements(where(dn eq 1, count))
cntdn2 = n_elements(where(dn eq 2, count))
cntdn3 = n_elements(where(dn eq 3, count))
cntdn4 = n_elements(where(dn eq 4, count))
cntdn5 = n_elements(where(dn eq 5, count))
cntdn6 = n_elements(where(dn eq 6, count))
cntdn7 = n_elements(where(dn eq 7, count))

; add more if needed. Can be improved by making a loop that makes arrays.
array1 = (findgen(cntdn1)/(cntdn1-1) - 0.5)*0.85
array2 = (findgen(cntdn2)/(cntdn2-1) - 0.5)*0.85
array3 = (findgen(cntdn3)/(cntdn3-1) - 0.5)*0.85
array4 = (findgen(cntdn4)/(cntdn4-1) - 0.5)*0.85
array5 = (findgen(cntdn5)/(cntdn5-1) - 0.5)*0.85
array6 = (findgen(cntdn6)/(cntdn6-1) - 0.5)*0.85
array7 = (findgen(cntdn7)/(cntdn7-1) - 0.5)*0.85

bigarray = [array1, array2, array3, array4, array5, array6, array7]
;print, bigarray
fwhmdn = dn + bigarray
;print, tpkdn

if n_elements(fwhmdn) ne n_elements(bigarray) then begin
   print, "something went wrong"
endif

;title = 'tpk vs dN for N6543.dat'
xtitle = 'dN, order of transition'
ytitle = 'FWHM, km/s '
subtitle = ''
size = 2.0 & thick = 2.0

plot, fwhmdn, fwhm1, psym = 1, $
      xtitle = xtitle, ytitle = ytitle, title = title, subtitle = subtitle, $
      charsize = size, charthick = thick, xrange = [0.5,7.5],  xstyle = 1
errplot, fwhmdn, fwhm1-sigfwhm1, fwhm1+sigfwhm1

flag, 1.5, /no_value
flag, 2.5, /no_value
flag, 3.5, /no_value
flag, 4.5, /no_value
flag, 5.5, /no_value
flag, 6.5, /no_value




Hefwhm = []
Hedn = []
if Keyword_Set(sprt) then begin
   for i = 0, n_elements(fwhm1)-1 do begin
      if strmid(trans[i],0,2) eq 'He' then begin
         Hefwhm = [Hefwhm, fwhm1[i]]
         Hedn = [Hedn, fwhmdn[i]]
      endif
   endfor
   oplot, Hedn, Hefwhm, color=!red, psym = 2
endif



xyouts,0.18,0.73, 'NGC 6543', /normal, charsize = size, charthick = thick

if Keyword_Set(ps) then printoff
; print something to indicate that the the output went into a file?

; Write to a file

; openw,lun,fname,/get_lun
;
; free_lun,lun
;
;
return
end
