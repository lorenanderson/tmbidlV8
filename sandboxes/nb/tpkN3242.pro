pro tpkN3242,help=help,ps=ps,grand=grand
;+
; NAME: tpkN3242
;       
;
; ====================================================================
; Syntax: tpkN3242, help=help, ps=ps, grand=grand
; ====================================================================
;
;   tpkN65543 plots tpk values with error bars vs dN, order of
;             transition using the data from N3242.dat file.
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
if Keyword_Set(help) then begin & get_help,'tpkN3242' & return & endif 
;
;
if Keyword_Set(ps) then begin fname = 'tpkVSdN_N6543' & printon, fname & endif
   
;fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N3242.dat'
;fname='/home/bazarsen/N3242.dat'
fname = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/R6543.dat'
data=' '
;
read_table,fname,data=data,/silent
;
kount = n_elements(data)
print, 'number of data points is ', kount

trans=data.trans
tpk1=data.tpk
sigtpk1=data.sigtpk
epoch=data.epoch
dn=data.dn

tpk = []
sigtpk = []
tpkdn = []

; this part adjusts dNs to spread out data along x axis.
sigtpk = sigtpk1
cntdn1 = n_elements(where(dn eq 1 and strmid(data.trans,0,2) ne 'He', count))
cntdn2 = n_elements(where(dn eq 2 and strmid(data.trans,0,2) ne 'He', count))
cntdn3 = n_elements(where(dn eq 3 and strmid(data.trans,0,2) ne 'He', count))
cntdn4 = n_elements(where(dn eq 4 and strmid(data.trans,0,2) ne 'He', count))
cntdn5 = n_elements(where(dn eq 5 and strmid(data.trans,0,2) ne 'He', count))
cntdn6 = n_elements(where(dn eq 6 and strmid(data.trans,0,2) ne 'He', count))
cntdn7 = n_elements(where(dn eq 7 and strmid(data.trans,0,2) ne 'He', count))

; add more if needed. Can be improved by making a loop that makes arrays.
array1 = (findgen(cntdn1)/(cntdn1-1) - 0.5)*0.6
array2 = (findgen(cntdn2)/(cntdn2-1) - 0.5)*0.6
array3 = (findgen(cntdn3)/(cntdn3-1) - 0.5)*0.6
array4 = (findgen(cntdn4)/(cntdn4-1) - 0.5)*0.6
array4=0
array5 = (findgen(cntdn5)/(cntdn5-1) - 0.5)*0.6
array6 = (findgen(cntdn6)/(cntdn6-1) - 0.5)*0.6
array7 = (findgen(cntdn7)/(cntdn7-1) - 0.5)*0.6


bigarray = [array1, array2, array3, array4, array5, array6, array7]
;print, bigarray

idx = where(strmid(data.trans,0,2) ne 'He')
tpk1 = tpk1[idx]
tpkdn = dn
tpkdn = tpkdn[idx]
sigtpk1 = sigtpk1[idx]


tpkdn = tpkdn + bigarray
;print, tpkdn


;if n_elements(tpkdn) ne n_elements(bigarray) then begin
;   print, "something went wrong"
;endif

;title = 'tpk vs dN for N3242.dat'
xtitle = 'dN, order of transition'
ytitle = 'tpk, mK '
subtitle = ''
size = 2.0 & thick = 2.0

plot, tpkdn, tpk1, psym = 1, $
      xtitle = xtitle, ytitle = ytitle, title = title, subtitle = subtitle, $
      charsize = size, charthick = thick, xrange = [0.5, 6.5], xstyle = 1
errplot, tpkdn, tpk1-sigtpk, tpk1+sigtpk

flag, 1.5, /no_value
flag, 2.5, /no_value
flag, 3.5, /no_value
flag, 4.5, /no_value
flag, 5.5, /no_value

grndtpk = []
grndtpkdn = []
if Keyword_Set(grand) then begin
   for i = 0, n_elements(grand1)-1 do begin
      grndtpk = [grndtpk, tpk[grand1[i]]]
      grndtpkdn = [grndtpkdn, tpkdn[grand1[i]]]
      
      
   endfor
   oplot, grndtpkdn, grndtpk, color=!red, psym = 2
endif

xyouts,0.18,0.70, 'NGC 6543', /normal, charsize = size, charthick = thick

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
