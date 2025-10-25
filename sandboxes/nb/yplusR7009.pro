pro yplusR7009,help=help,ps=ps,grand=grand
;+
; NAME: yplus
;       
;
; ====================================================================
; Syntax: yplusN7009, help=help, ps=ps, grand=grand
; ====================================================================
;
;   yplusN7009     plots yplus values with error bars vs dN, order of
;             transition using the data from N7009.dat file.
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /grand  plots epoch = GRAND data red
;-            
;
;
; MODIFICATION HISTORY:
;
; V8.0 14feb2020 nb
;      29feb2020 nb added /grand keyword
; 
;
;
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'yplusR7009' & return & endif 
;
;
if Keyword_Set(ps) then begin & fname = 'yplusR6543' & printon,fname & endif
;
!deja_vu=0
color=!red
case !clr of
             1: clr = color
          else: clr = !d.name eq 'PS' ? !black : !white
endcase
;fname='/mnt/drang/data/gbt/he3/nsaves/line/11A_043/pne/N7009.dat'
;fname='/home/bazarsen/N7009.dat'
fname = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/R6543.dat'
data=' '
;
read_table,fname,data=data,/silent
;
kount = n_elements(data)
print, 'number of data points is ', kount

trans=data.trans
tpk=data.tpk
sigtpk=data.sigtpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
epoch=data.epoch
dn=data.dn

yplus = []
sigyplus = []
yplusdn = []
kkount = -1
grand1 = []
tr = trans


for i=0, kount-1 do begin
   if strmid(trans[i],0,1) eq 'H' then begin
      tr[i] = strmid(trans[i],1,3)
   endif

   if strmid(trans[i],0,2) eq 'He' then begin
      tr[i] = strmid(trans[i],2,3)
   endif
endfor

print,tr

for i=0, kount-2 do begin
   ;check that adjesent data are from H and He
   if strmid(trans[i],0,1) eq 'H' and strmid(trans[i+1],0,2) eq 'He' then begin
      ; check that the epoch is the same
      if epoch[i] eq epoch[i+1] then begin
         ; calculate yplus, add it into an array
         AH = 1.06 * tpk[i] * fwhm[i]
         AHe = 1.06 * tpk[i+1] * fwhm[i+1]
         yplusi = AHe / AH
         
         ; error calculation
         error =  (yplusi) * sqrt((sigtpk[i]/tpk[i])^2+(sigfwhm[i]/fwhm[i])^2+(sigtpk[i+1]/tpk[i+1])^2+(sigfwhm[i+1]/fwhm[i+1])^2)

         kkount += 1
;         if epoch[i] eq 'GRAND' then grand1 = [grand1, kkount]
         yplus = [yplus, yplusi]
         sigyplus = [sigyplus, error]
                                ; yplusdn = [yplusdn, dn[i]]
         yplusdn = [yplusdn, tr[i]] ; FIX THIS LATER. NOT yplusdn!
         
      endif
   endif   
endfor
;print, grand1
; this part adjusts dNs to spread out data along x axis.
cntdn1 = n_elements(where(yplusdn eq 1, count))
cntdn2 = n_elements(where(yplusdn eq 2, count))
cntdn3 = n_elements(where(yplusdn eq 3, count))
;cntdn4 = n_elements(where(yplusdn eq 4, count))
; add more if needed. Can be improved by making a loop that makes arrays.
array1 = (findgen(cntdn1)/(cntdn1-1) - 0.5)*0.3
array2 = (findgen(cntdn2)/(cntdn2-1) - 0.5)*0.3
array3 = (findgen(cntdn3)/(cntdn3-1) - 0.5)*0.3
;array4 = (findgen(cntdn4)/(cntdn4-1) - 0.5)*0.8

bigarray = [array1, array2, array3]

;yplusdn = yplusdn + bigarray


; 4 needs to be converted to a roman numeral
ypl = textoidl('y^+_4')
title = ypl + ' vs dN for N7009.dat'
xtitle = 'Transition quantum number'
ytitle = ypl
subtitle = ''
size = 2.0 & thick = 2.0

plot, yplusdn, yplus, xrange = [80, 180], psym = 1, $
      xtitle = xtitle, ytitle = ytitle, subtitle = subtitle, $
      charsize = size, charthick = thick, xstyle = 1
errplot, yplusdn, yplus-sigyplus, yplus+sigyplus

flag, 1.5, /no_value
flag, 2.5, /no_value
;flag, 3.5, /no_value


;grndyplus = []
;grndyplusdn = []
;if Keyword_Set(grand) then begin
;   for i = 0, n_elements(grand1)-1 do begin
;      grndyplus = [grndyplus, yplus[grand1[i]]]
;      grndyplusdn = [grndyplusdn, yplusdn[grand1[i]]]
;      
;      
;   endfor
;   oplot, grndyplusdn, grndyplus, color=!red, psym = 2
;endif

;print, 'number of yplus values is ', n_elements(yplus)
;print, yplus
;print, 'number of yplus errors is ', n_elements(sigyplus)
;print, sigyplus

ar = [yplus[0],yplus[1]]
mn = mean(ar)
hline, mn, /no
print, mn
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
