pro pltr,help=help,ps=ps;grand=grand
;+
; NAME: pltr
;       
;
; ====================================================================
; Syntax: pltr, help=help, ps=ps, grand=grand
; ====================================================================
;
;   pltr      Creates one of the four plots:
;             yplus vs dN
;             tpk vs dN
;             FWHM vs dN
;             tpk vs FWHM
;             Uses a user supplied data table file (readable
;             by read_table.pro.
;
; Explain each plot
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;             /grand  plots epoch = GRAND data red
;-            
;
;
; MODIFICATION HISTORY:
;
; V8.0 04/22/2020 nb
;



on_error,!debug ? 0 : 2
compile_opt idl2

if Keyword_Set(help) then begin & get_help,'pltr' & return & endif

color=!red
case !clr of
   1: clr = color
   else: clr = !d.name eq 'PS' ? !black : !white
endcase

; First prompt to enter the path to the data table
datafile =  ""
read, datafile, prompt =  'Type in the full path to the data file:'

; Read in the file. If there is an problem read_table will generate an error.
data = ' '
read_table,datafile,data=data,/silent
print, 'The file was read successfully!'

kount = n_elements(data)
print, 'Number of data points is ', kount
; Fix format of the number (how it is displayed on the output (!)
trans=data.trans
tpk=data.tpk
sigtpk=data.sigtpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
epoch=data.epoch
dn=data.dn

;set up variables
yplus = []
sigyplus = []
dn = []
kkount = -1
grand = []
;add more for other plots


print, 'Choose the output plot. 1: yplus vs dN, 2: tpk vs dN, 3: FWHM vs dN, 4: tpk vs FWHM'
read, usrplt, prompt = 'Type a number (1-4) here: '
print, usrplt

;add safety nets for reading in the plot number. Maybe force the input to be a number

case usrplt of
   1: begin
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
         if epoch[i] eq 'GRAND' then grand=[grand, kkount]
         yplus = [yplus, yplusi]
         sigyplus = [sigyplus, error]
         dn = [dn, dn[i]]
      endif
   endif   
endfor
print, grand
; this part adjusts dNs to spread out data along x axis.
cntdn1 = n_elements(where(dn eq 1, count))
cntdn2 = n_elements(where(dn eq 2, count))
cntdn3 = n_elements(where(dn eq 3, count))
cntdn4 = n_elements(where(dn eq 4, count))
; add more if needed. Can be improved by making a loop that makes arrays.
array1 = (findgen(cntdn1)/(cntdn1-1) - 0.5)*0.8
array2 = (findgen(cntdn2)/(cntdn2-1) - 0.5)*0.8
array3 = (findgen(cntdn3)/(cntdn3-1) - 0.5)*0.8
array4 = (findgen(cntdn4)/(cntdn4-1) - 0.5)*0.8

bigarray = [array1, array2, array3, array4]

dn = dn + bigarray


; 4 needs to be converted to a roman numeral
ypl = textoidl('y^+_4')
title = ypl + ' vs dN for N3242.dat'
xtitle = 'dN, order of transition'
ytitle = ypl
subtitle = ''
size = 2.0 & thick = 2.0

plot, dn, yplus, xrange = [0.5,4.5], yrange = [0., 0.16], psym = 1, $
      xtitle = xtitle, ytitle = ytitle, subtitle = subtitle, $
      charsize = size, charthick = thick, xstyle = 1
errplot, dn, yplus-sigyplus, yplus+sigyplus

flag, 1.5, /no_value
flag, 2.5, /no_value
flag, 3.5, /no_value


grndyplus = []
grndyplusdn = []
for i = 0, n_elements(grand)-1 do begin
   grndyplus = [grndyplus, yplus[grand[i]]]
   grndyplusdn = [grndyplusdn, dn[grand[i]]]
      

endfor

if Keyword_Set(grand) then begin
   oplot, grndyplusdn, grndyplus, color=!red, psym = 2
endif

grdmean = mean(grndyplus)
hline, grdmean
xyouts,0.18,0.73, 'NGC 3242', /normal, charsize = size, charthick = thick

   2:                           ;code for plot 2
   3:                           ;code for plot 3
   4:                           ;code for plot 4
   else: begin
      print, 'ERROR! You entered: ', usrplt
      print, 'Please restart the procedure and enter a number (1-4)'
      end
endcase

if Keyword_Set(ps) then printoff

return
end


   










; Create filename based on user inputs for plot and data file.
;if Keyword_Set(ps) then begin & fname = '' & printon,fname & endif
  
