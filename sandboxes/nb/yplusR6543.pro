pro yplusR6543,help=help,ps=ps,grand=grand
;+
; NAME: yplus
;       
;
; ====================================================================
; Syntax: yplusN6543, help=help, ps=ps, grand=grand
; ====================================================================
;
;   yplusN6543     plots yplus values with error bars vs dN, order of
;             transition using the data from N6543.dat file.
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
if Keyword_Set(help) then begin & get_help,'yplusR6543' & return & endif 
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

; Prompt user to enter the name of the data file to use.
;datafile = ""
;read, datafile, prompt = 'Type in the name of the data file:'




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
dnnew = []



for i=0, kount-1 do begin
   if strmid(trans[i],0,1) eq 'H' then begin
      tr[i] = strmid(trans[i],1,3)
   endif

   if strmid(trans[i],0,2) eq 'He' then begin
      tr[i] = strmid(trans[i],2,3)
   endif
endfor


for i=0, kount-2 do begin
   ;check that adjesent data are from H and He
   if strmid(trans[i],0,1) eq 'H' and strmid(trans[i+1],0,2) eq 'He' then begin
      ; check that the epoch is the same
      if epoch[i] eq epoch[i+1] then begin
         ; calculate yplus, add it into an array
         AH = 1.06 * tpk[i] * fwhm[i]
         AHe = 1.06 * tpk[i+1] * fwhm[i+1]
         yplusi = AHe / AH
         dnnew = [dnnew, dn[i]] 
         
         ; error calculation
         error =  (yplusi) * sqrt((sigtpk[i]/tpk[i])^2+(sigfwhm[i]/fwhm[i])^2+(sigtpk[i+1]/tpk[i+1])^2+(sigfwhm[i+1]/fwhm[i+1])^2)

         kkount += 1
         if epoch[i] eq 'GRAND' then grand1=[grand1, kkount]
         yplus = [yplus, yplusi]
         sigyplus = [sigyplus, error]
                                ;yplusdn = [yplusdn, dn[i]]
         yplusdn = [yplusdn, tr[i]] ; FIX THIS LATER.
      endif
   endif   
endfor
; this part adjusts dNs to spread out data along x axis.
cntdn1 = n_elements(where(yplusdn eq 1, count))
cntdn2 = n_elements(where(yplusdn eq 2, count))
cntdn3 = n_elements(where(yplusdn eq 3, count))
cntdn4 = n_elements(where(yplusdn eq 4, count))
; add more if needed. Can be improved by making a loop that makes arrays.
array1 = (findgen(cntdn1)/(cntdn1-1) - 0.5)*0.8
array2 = (findgen(cntdn2)/(cntdn2-1) - 0.5)*0.8
array3 = (findgen(cntdn3)/(cntdn3-1) - 0.5)*0.8
array4 = (findgen(cntdn4)/(cntdn4-1) - 0.5)*0.8

bigarray = [array1, array2, array3, array4]


ypl = textoidl('y^+_4')
xtitle = 'Transition quantum number, N'
ytitle = ypl
subtitle = ''
size = 2.0 & thick = 2.0

plot, yplusdn, yplus, xrange = [80,160], yrange = [0.,.20], psym = 3, $
      xtitle = xtitle, ytitle = ytitle, subtitle = subtitle, $
      charsize = size, charthick = thick, xstyle = 1
errplot, yplusdn, yplus-sigyplus, yplus+sigyplus

;overplot to have custom symbols
for i=0, n_elements(dnnew)-1 do begin
   if dnnew[i] eq 1 then syms,1,1.2,1
   if dnnew[i] eq 2 then syms,2,1.4,1
   if dnnew[i] eq 3 then syms,3,1,1
   if dnnew[i] eq 4 then syms,4,1.4,1
   oplot,[yplusdn[i]],[yplus[i]],psym=8
endfor


grndyplus = []
grndyplusdn = []
for i = 0, n_elements(grand1)-1 do begin
   grndyplus = [grndyplus, yplus[grand1[i]]]
   grndyplusdn = [grndyplusdn, yplusdn[grand1[i]]]
endfor
if Keyword_Set(grand) then begin
   oplot, grndyplusdn, grndyplus, color=!red, psym = 2
endif

;print, 'number of yplus values is ', n_elements(yplus)
;print, yplus
;print, 'number of yplus errors is ', n_elements(sigyplus)
;print, sigyplus

grdmean = mean(grndyplus) ;use this for 6543 and 3242. Everything else stays.
;grdmean = mean([yplus[0],yplus[1]]) ;use this for 7009 and 6826.
if Keyword_Set(ps) then hline, grdmean,/no,color = !black else hline, grdmean,/no
xyouts,0.18,0.73, 'NGC 6543', /normal, charsize = size, charthick = thick

;create legend
del = textoidl('\Delta')
al = textoidl('\alpha')
bt = textoidl('\beta')
gm = textoidl('\gamma')
dl = textoidl('\delta')
cl = textoidl('\circ')
one = ''
one = del+'N=1 '+al+cl
two =''
two = del+'N=2 '+bt+cl
three =''
three = del+'N=3 '+gm+cl
four=''
four= del+'N=4 '+dl+cl

;linestyle=-99 is supposed to make text left-justified. linestyle=-99 not working...
;using /left instead of /right and aligning the box manually
al_legend,[one, two,three,four], thick =3, psym=[16,17,15,14],/left,pos=[146,0.19], $
          chars = 2, spacing = 2.5, margin = 0.5, charth = 2,box=0, $
          symsize = [1.2,1.4,1,1.4]
          


if Keyword_Set(ps) then printoff

return
end
