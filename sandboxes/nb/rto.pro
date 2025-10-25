pro rto,help=help,ps=ps
;+
; NAME: rto
;       
;
; ====================================================================
; Syntax: rto, help=help, ps=ps
; ====================================================================
;
;   rto        
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;            
;
;
; MODIFICATION HISTORY:
;
; V8.0 24may2020 nb
; 
;-
;
;
on_error,!debug ? 0 : 2
compile_opt idl2
!deja_vu=0
;
if Keyword_Set(help) then begin & get_help,'rto' & return & endif 
;
if Keyword_Set(ps) then begin fname = 'rto' & printon, fname & endif

del = textoidl('\Delta')
sdn = del +'N'   
xtitle = 'Change in Principle Quantum Number, '+sdn
ytitle = 'Ratio of RRL Integrated Intensities'
R = []
R1 = []
rattt = []
error = []

color=!red
case !clr of                    ; take care of PostScript
      1: clr=color
      else: clr=!d.name eq 'PS' ? !black : !white
endcase


   
fwhm = fltarr(6) & sigfwhm = fltarr(6)
xoff = fltarr(4) & xoff = [-0.15, -0.05, 0.05, 0.15]
xval = findgen(6)+1

fname = strarr(4)
fname = ['/mnt/drang/idl/tmbidlV8/sandboxes/nb/3242.dat', $
         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/6543.dat', $
         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/6826.dat', $
         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/7009.dat']


for loop = 0,3 do begin
   file = fname[loop]


data=' '
;
read_table,file,data=data,/silent
;
; Eliminate the He RRL measurments
trans = data.trans & idx = where(strmid(trans,0,2) ne 'He')
data = data[idx]

kount = n_elements(data)
print, 'number of non He data points is ', kount




fwhm = data.fwhm   & sigfwhm = data.sigfwhm
tpk = data.tpk     & sigtpk = data.sigtpk

ew = tpk*fwhm

rtbar = sigtpk/tpk & rwidbar = sigfwhm/fwhm
sigew = ew*sqrt(rtbar^2 + rwidbar^2)

ratio = fltarr(6)


ratio[0] = ew[1]/ew[0]
ratio[1] = ew[2]/ew[3]
ratio[2] = ew[5]/ew[4]
ratio[3] = ew[7]/ew[6]
;ratio[4] = (ew[8]/ew[11] + ew[9]/ew[11] + ew[10]/ew[11])/3.
if ew[8] eq 0 then begin ratio[4] = (ew[9]/ew[11]+ew[10]/ew[11])/2. & endif
if ew[8] ne 0 then begin ratio[4] = (ew[8]/ew[11] + ew[9]/ew[11] + ew[10]/ew[11])/3. & endif
ratio[5] = ew[12]/ew[13]

sigrat = fltarr(6)
sigrat[0] = ratio[0] * sqrt((sigew[0]/ew[0])^2+(sigew[1]/ew[1])^2)
sigrat[1] = ratio[1] * sqrt((sigew[2]/ew[2])^2+(sigew[3]/ew[3])^2)
sigrat[2] = ratio[2] * sqrt((sigew[5]/ew[5])^2+(sigew[4]/ew[4])^2)
sigrat[3] = ratio[3] * sqrt((sigew[7]/ew[7])^2+(sigew[6]/ew[6])^2)
a = sigew[8]/ew[8]
b = sigew[9]/ew[9]
c = sigew[10]/ew[10]
d = sigew[11]/ew[11]
aa = ew[8]/ew[11]*sqrt(a^2+d^2)
bb = ew[9]/ew[11]*sqrt(b^2+d^2)
cc = ew[10]/ew[11]*sqrt(c^2+d^2)
if ew[8] eq 0 then begin sigrat[4] = sqrt(bb^2+cc^2)/3. & endif
if ew[8] ne 0 then begin sigrat[4] = sqrt(aa^2+bb^2+cc^2)/3. & endif
sigrat[5] = ratio[5] * sqrt((sigew[12]/ew[12])^2+(sigew[13]/ew[13])^2)

rat = abs(ratio-1)
bad = where(rat gt 1)
;print, bad
if bad[0] gt 0 then begin remove, bad, rat & endif
R = [R,rat]


rat1 = ratio
if bad[0] gt 0 then begin remove, bad, rat1 & endif
R1 = [R1,rat1]


for i = 0,5 do begin
   
   x = xval + xoff[loop]

   if abs(ratio[i]-1) le 1 then begin error=[error,sigrat[i]] & rattt=[rattt,ratio] & endif
     
endfor

size = 2.0 & thick = 2.0
case loop of
   0: syms,1,1.3,1
   1: syms,2,1.5,1
   2: syms,3,1.1,1
   3: syms,4,1.5,1
endcase

case loop of
   0: begin
      plot,x,ratio,psym=8,xtitle=xtitle,ytitle=ytitle, /ystyle, $
           charsize = 2.0, charthick = thick, xthick=2.0, $
           ythick=2.0, xrange = [0,7], /xstyle, yrange = [0.5,1.5]
      oploterror,x,ratio,(sigrat),psym=3
   end
   else:begin
      oplot,x,ratio,psym=8
      oploterror,x,ratio,(sigrat),psym=3
   end
endcase
endfor

hline,1,/no_value,color=!black
items = ['NGC 3242', 'NGC 6543', 'NGC 6826', 'NGC 7009']
sym = [16,17,15,14] & symsize = [1.2,1.4,1.0,1.4]
linst = [0,1,2,3]       & linsize =[0,0.3,0.5,1]

al_Legend,items, $
          symsize = symsize, pos=[0.75,0.8], psym=sym, $
          /norm, charsize = 2.0, charthick = 2.0, spacing = 2.5, $
          margin = 1, box = 0


maxdev = max(R)
;print,'Maximum deviation from 1 is ' & print, maxdev
print, R1
print,'test'
one1 = mean([R1[0],R1[6],R1[10],R1[14]])
two1 = mean([R1[1],R1[7],R1[11],R1[15]])
three1 = mean([R1[2],R1[8],R1[12],R1[16]])
four1 = R1[3]
five1 = mean([R1[4],R1[13],R1[17]])
six1 = mean([R1[5],R1[9]])
print, 'Averages for each dN: '
print, one1
print, two1
print, three1
print, four1
print, five1
print, six1

;one = mean([error[0],error[6],error[10],error[14]])
;two = mean([error[1],error[7],error[11],error[15]])
;three = mean([error[2],error[8],error[12],error[16]])
;four = error[3]
;five = mean([error[4],error[13],error[17]])
;six = mean([error[5],error[9]])

one = sqrt(error[0]^2+error[6]^2+error[10]^2+error[14]^2)/4
two = sqrt(error[1]^2+error[7]^2+error[11]^2+error[15]^2)/4
three = sqrt(error[2]^2+error[8]^2+error[12]^2+error[16]^2)/4
four = error[3]
five = sqrt(error[4]^2+error[13]^2+error[17]^2)/3
six = sqrt(error[5]^2+error[9]^2)/2


print, 'Averages errors for each dN: '
print, one
print, two
print, three
print, four
print, five
print, six


if Keyword_Set(ps) then printoff
;
;
return
end
