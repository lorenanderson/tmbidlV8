;11A043 (BL Tests and PNe)
;=========================
;
; Use v7.0
;
; alias inittmbidl 'cd /export/home/duli/dbalser/software/idl/tmbidl/v7.0/startup/ ; source TMBIDL.INIT.TCSH; idl'
;
;start,2 
;
;@../../sandboxes/dsb/COMPILE.DSB
;
;TMBIDL-->attach,3,/auto
;Opening NSAVE file with automatic naming conventions
;Input NSAVE file name with no extensions: (no quotes)
;NSAVE file=/export/home/duli/dbalser/science/obs/gbt/he3/data/nsave11A043
;
;rrlflag & rrlflag,dnmax=16,helium=0,carbon=0
;
;
;---- 3C286
;
;  #  NS#   Source      Line  Pol     Type      Tsys  Tintg
;  0  123 3C286        rx1.   LL      S06:He3  32.6   11.9
;  1  155 3C286        rx1.   LL      S08:He3  32.5   47.6
;  2  171 3C286        rx1.   LL      S09:He3  35.3   95.4
;  3  283 3C286        rx1.   LL      S13:He3  32.5  142.8
;  4  435 3C286        rx1.   LL      S21:He3  32.4   95.2
;  5  467 3C286        rx1.   LL      S23:He3  34.1   83.5
;  6  626 3C286        rx1.   LL      S29:He3  35.2   47.7
;  7  689 3C286        rx1.   LL      S32:He3  37.7   47.7
;  8  737 3C286        rx1.   LL      S34:He3  37.7   47.7
;  9  833 3C286        rx1.   LL      S36:He3  37.2   47.7
; 10  929 3C286        rx1.   LL      S39:He3  34.2   95.4
; 11 1057 3C286        rx1.   LL      S43:He3  33.4   95.2
; 12 1073 3C286        rx1.   LL      S44:He3  34.7   59.6
; 13 1281 3C286        rx1.   LL      S57:He3  37.0  143.1
; 14 1321 3C286        rx1.   LL      S58:He3  33.6   71.4
; 15 1345 3C286        rx1.   LL      S60:He3  32.6  107.1
; 16 1377 3C286        rx1.   LL      S62:He3  33.3   11.9
;
;Total Time/spw = 1250.9 minutes
;
; set nsave values
setA = [123, 155, 171, 283]
setB = [435, 467, 626, 737]
setC = [833, 929, 1057, 1073]
setD = [1281, 1345, 1377]
setAll = [setA, setB, setC, setD]
ymin1=-0.06 & ymax1=0.65 & delta1 = 0.03
ymin2=-50.0 & ymax2=150.0 & delta2 = 30.0
ymin3=-15 & ymax3=15
ymin4=-40.0 & ymax4=90 & delta4=10.0
xmin1 = 1000 & xmax1 = 3700
fname1 = '3c286SpwTime_LL'
fname2 = '3c286SpwTime_RR'
fname3 = '3c286Spw_LL'
fname4 = '3c286Spw_RR'
fname5 = '3c286All_LL'
fname6 = '3c286All_RR'
fname7 = '3c286All'
fname8 = '3c286All_LLRR_Fit'
fname9 = '3c286All_Fit'
fname10 = '3c286Two_LL'
fname11 = '3c286Two_RR'
fname12 = '3c286Three_LL'
fname13 = '3c286Three_RR'
fname14 = '3c286BCD_LLRR_Fit'
fname15 = '3c286BCD_Fit'
fname16 = '3c286BC_LLRR_Fit'
fname17 = '3c286BC_Fit'


;
;
; ---- 3C84
;
;  #  NS#   Source      Line  Pol     Type      Tsys  Tintg
;  0   16 3C84         rx1.   LL      S01:He3  51.8   83.4
;  1  658 3C84         rx1.   LL      S29:He3  50.8   23.9
;  2  705 3C84         rx1.   LL      S33:He3  50.5   83.5
;  3  769 3C84         rx1.   LL      S34:He3  49.5  226.7
;  4  801 3C84         rx1.   LL      S35:He3  49.3  131.2
;  5  865 3C84         rx1.   LL      S37:He3  49.6   47.7
;  6  913 3C84         rx1.   LL      S38:He3  48.5  190.9
;  7  961 3C84         rx1.   LL      S39:He3  50.4  107.4
;  8 1009 3C84         rx1.   LL      S41:He3  49.5   47.7
;  9 1025 3C84         rx1.   LL      S42:He3  51.5  191.0
; 10 1121 3C84         rx1.   LL      S46:He3  50.2   11.9
; 11 1169 3C84         rx1.   LL      S48:He3  50.5   47.7
;
;Total Time/spw = 1193.0  minutes

; set nsave values
;setA = [16, 658, 705, 801]
;setB = [769, 865]
;setC = [913, 961]
;setD = [1009, 1025, 1121, 1169]
;setAll = [setA, setB, setC, setD]
;ymin1=-0.5 & ymax1=1.6 & delta1 = 0.05
;ymin2=-300.0 & ymax2=800.0 & delta2 = 100.0
;ymin3=-40 & ymax3=40
;ymin4=-400 & ymax4=600.0 & delta4=70.0
;xmin1 = 1000 & xmax1 = 3700
;fname1 = '3c84SpwTime_LL'
;fname2 = '3c84SpwTime_RR'
;fname3 = '3c84Spw_LL'
;fname4 = '3c84Spw_RR'
;fname5 = '3c84All_LL'
;fname6 = '3c84All_RR'
;fname7 = '3c84All'
;fname8 = '3c84All_LLRR_Fit'
;fname9 = '3c84All_Fit'
;fname10 = '3c84Two_LL'
;fname11 = '3c84Two_RR'
;fname12 = '3c84Three_LL'
;fname13 = '3c84Three_RR'
;fname14 = '3c84BCD_LLRR_Fit'
;fname15 = '3c84BCD_Fit'
;fname16 = '3c84BC_LLRR_Fit'
;fname17 = '3c84BC_Fit'

;  ================ PLOTS =================

;
; 4 spw x 4 time set = 16 spectra per pol
;
; set axis
nroff & xroll
sety, ymin1, ymax1
delta=delta1
; spw-time LL
printon, fname1, /eps
; He3a
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & tagtype,'4 spw x 4 time' & xx & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*2.0 & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*3.0 & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3b
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*5.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*6.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*7.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*8.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3c
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*10.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*11.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*12.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*13.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3d
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*15.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*16.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*17.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*18.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
printoff
;
; spw-time RR
printon, fname2, /eps
; He3a
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & tagtype,'4 spw x 4 time' & xx & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*2.0 & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*3.0 & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3b
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*5.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*6.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*7.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*8.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3c
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*10.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*11.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*12.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*13.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
; He3d
for i=0,n_elements(setA)-1 do begin & getns, setA[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*15.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setB)-1 do begin & getns, setB[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*16.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setC)-1 do begin & getns, setC[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*17.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setD)-1 do begin & getns, setD[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & dcsub & !b[0].data=!b[0].data + delta*18.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
;
printoff


;
; 4 spw  = 4 spectra per pol
;
; set axis
xroll
sety, ymin2, ymax2
delta=delta2
; spw LL
printon, fname3, /eps
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & tagtype,'4 spw' & xx & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*1.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*2.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*3.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
printoff
; spw RR
printon, fname4, /eps
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & tagtype,'4 spw' & xx & reshow, color=!red & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*1.0 & reshow, color=!blue & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*2.0 & reshow, color=!green & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & dcsub & !b[0].data=!b[0].data + delta*3.0 & reshow, color=!yellow & print, 'Tintg = ', !b[0].tintg/60.0, ' min'
printoff


;
; <All> per pol
;
; set axis
freexy & xroll
setx, xmin1, xmax1
; all LL
printon, fname5, /eps
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & dcsub,xmin1,xmax1 & tagtype,'<All>' & mk & xx & rrlflag & rrlflag,dnmax=16,helium=0,carbon=0
printoff
; all RR
printon, fname6, /eps
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & dcsub,xmin1,xmax1 & tagtype,'<All>' & mk & xx & rrlflag & rrlflag,dnmax=16,helium=0,carbon=0
printoff


;
; <All>
;
; set axis
freexy & xroll
setx, xmin1, xmax1
printon, fname7, /eps
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 2
copy,1,0 & accum & copy,2,0 & accum & ave & dcsub,xmin1,xmax1 & tagpol, 'L+R' & tagtype,'<All>' & mk & xx & rrlflag & rrlflag,dnmax=16,helium=0,carbon=0
printoff


;
; <All> per pol (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagtype,'<All LL,RR> Fit'
printon, fname8, /eps
xx & reshow, color=!red 
copy, 4, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b
reshow, color=!blue & rrlflag,dnmax=16,helium=0,carbon=0
printoff

;
; <All> (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & accum & copy, 4, 0 & accum & ave
mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagpol, 'L+R' & tagtype,'<All> Fit'
printon, fname9, /eps
xx & & rrlflag,dnmax=16,helium=0,carbon=0
printoff



; === Average spw combinations ===
;
; HE3A == A; HE3B == B; HE3C == C; HE3D == D; 
; 
;
; <2 spw> per pol
;
; LL
;
; set axis
freexy & xroll
setx, xmin1, xmax1
sety, ymin4, ymax4
printon, fname10, /eps
; AB
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
he3shiftave, [5, 6], /buffer 
dcsub,xmin1,xmax1 & tagtype,'<2 spw>' & mk & xx & reshow, color=!red 
; AC
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [5, 7], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4 & reshow, color=!red 
; AD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*2.0 & reshow, color=!red 
; BC
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*3.0 & reshow, color=!blue 
; BD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*4.0 & reshow, color=!blue 
;CD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [7, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*5.0 & reshow, color=!green 
printoff
;
; RR
;
freexy & xroll
setx, xmin1, xmax1
sety, ymin4, ymax4
printon, fname11, /eps
; AB
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
he3shiftave, [5, 6], /buffer 
dcsub,xmin1,xmax1 & tagtype,'<2 spw>' & mk & xx & reshow, color=!red
; AC
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [5, 7], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4 & reshow, color=!red 
; AD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*2.0 & reshow, color=!red 
; BC
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*3.0 & reshow, color=!blue 
; BD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*4.0 & reshow, color=!blue
; CD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [7, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*5.0 & reshow, color=!green 
printoff



;
; <3 spw> per pol
;
; LL
;
; set axis
freexy & xroll
setx, xmin1, xmax1
sety, ymin4, ymax4
printon, fname12, /eps
; ABC
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [5, 6, 7], /buffer 
dcsub,xmin1,xmax1 & tagtype,'<3 spw>' & mk & xx & reshow, color=!red
; ABD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 8], /buffer 
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4 & reshow, color=!blue
; ACD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 7, 8], /buffer
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*2.0 & reshow, color=!green
; BCD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*3.0 & reshow, color=!yellow
printoff
;
; RR
;
; set axis
freexy & xroll
setx, xmin1, xmax1
sety, ymin4, ymax4
printon, fname13, /eps
; ABC
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [5, 6, 7], /buffer
dcsub,xmin1,xmax1 & tagtype,'<3 spw>' & mk & xx & reshow, color=!red
; ABD
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 8], /buffer
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4 & reshow, color=!blue
; ACD
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 7, 8], /buffer
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*2.0 & reshow, color=!green
; BCD 
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer
dcsub,xmin1,xmax1 & mk & !b[0].data=!b[0].data + delta4*3.0 & reshow, color=!yellow
printoff


;
; <spw BCD> per pol (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagtype,'<BCD spw LL,RR> Fit'
printon, fname14, /eps
xx & reshow, color=!red 
copy, 4, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b
reshow, color=!blue & rrlflag,dnmax=16,helium=0,carbon=0
printoff

;
; <spw BCD> (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [6, 7, 8], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & accum & copy, 4, 0 & accum & ave
mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagpol, 'L+R' & tagtype,'<BCD spw> Fit'
printon, fname15, /eps
xx & & rrlflag,dnmax=16,helium=0,carbon=0
printoff

;
; <spw BC> per pol (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagtype,'<BC spw LL,RR> Fit'
printon, fname16, /eps
xx & reshow, color=!red 
copy, 4, 0 & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b
reshow, color=!blue & rrlflag,dnmax=16,helium=0,carbon=0
printoff

;
; <spw BC> (baseline fits)
;
; LL
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer & copy, 0, 1
; RR
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
he3shiftave, [6, 7], /buffer & copy, 0, 4
; fit baseline
freexy & xroll
setx, xmin1, xmax1 & sety, ymin3, ymax3
copy, 1, 0 & accum & copy, 4, 0 & accum & ave
mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & tagpol, 'L+R' & tagtype,'<BC spw> Fit'
printon, fname17, /eps
xx & & rrlflag,dnmax=16,helium=0,carbon=0
printoff


;  ============ Publication Plots =============

;
; 3C286
;

; set nsave values
setA = [123, 155, 171, 283]
setB = [435, 467, 626, 737]
setC = [833, 929, 1057, 1073]
setD = [1281, 1345, 1377]
setAll = [setA, setB, setC, setD]
xmin1=250 & xmax1=4096-250
xmin2=1000 & xmax2=3700
ymin1=-100 & ymax1=100
ymin2=-100 & ymax2=100
delta1=30.0
;
; 4 spw  = 4 spectra per pol
;
; set axis
freexy
setx, xmin1, xmax1
sety, ymin1, ymax1
delta=delta1
;
; spw LL
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & !b[0].data=!b[0].data - delta*1.0 
copy,0,5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*1.0 
copy,0,6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data - delta*2.0 
copy,0,7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*2.0 
copy,0,8
; plot
hdroff & nroff
printon, '3c286_LL_4spw', /eps
copy,5,0 & xx & reshow, color=!red
copy,6,0 & reshow, color=!blue
copy,7,0 & reshow, color=!green 
copy,8,0 & reshow, color=!yellow
tag, '3C286 (LL)', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron & hdron
;
; spw RR
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & !b[0].data=!b[0].data - delta*1.0 
copy,0,5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*1.0 
copy,0,6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data - delta*2.0 
copy,0,7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*2.0 
copy,0,8
; plot
hdroff & nroff
printon, '3c286_RR_4spw', /eps
copy,5,0 & xx & reshow, color=!red
copy,6,0 & reshow, color=!blue
copy,7,0 & reshow, color=!green 
copy,8,0 & reshow, color=!yellow
tag, '3C286 (RR)', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron & hdron

;
; <All> per pol
;
; set axis
freexy
setx, xmin2, xmax2
sety, ymin2, ymax2
;
; all LL
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & nrset,1,[xmin2,xmax2] & !nfit=1 & b & mk 
; plot data
hdroff & nroff
printon, '3c286_LL_ave', /eps
xx
tag, '3C286 (LL) <4 SPW>', 0.20, 0.73, size=2.2, align, 'L', color=!black
tag, 'Tc = 10 K', 0.75, 0.73, size=3.2, align, 'L', color=!black
printoff
nron
hdron
;
; all RR
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & nrset,1,[xmin2,xmax2] & !nfit=1 & b & mk 
; plot data
hdroff & nroff
printon, '3c286_RR_ave', /eps
xx
tag, '3C286 (RR) <4 SPW>', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron
hdron



;
; 3C84
;
; set nsave values
setA = [16, 658, 705, 801]
setB = [769, 865]
setC = [913, 961]
setD = [1009, 1025, 1121, 1169]
setAll = [setA, setB, setC, setD]
xmin1=250 & xmax1=4096-250
xmin2=1000 & xmax2=3700
ymin1=-400 & ymax1=400
ymin2=-400 & ymax2=400
delta1=100.0
;
; 4 spw  = 4 spectra per pol
;
; set axis
freexy
setx, xmin1, xmax1
sety, ymin1, ymax1
delta=delta1
;
; spw LL
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & !b[0].data=!b[0].data - delta*1.0 
copy,0,5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*1.0 
copy,0,6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data - delta*2.0 
copy,0,7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*2.0 
copy,0,8
; plot
hdroff & nroff
printon, '3c84_LL_4spw', /eps
copy,5,0 & xx & reshow, color=!red
copy,6,0 & reshow, color=!blue
copy,7,0 & reshow, color=!green 
copy,8,0 & reshow, color=!yellow
tag, '3C84 (LL)', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron & hdron
;
; spw RR
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & nrset,1,[xmin1,xmax1] & !nfit=1 & b & !b[0].data=!b[0].data - delta*1.0 
copy,0,5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*1.0 
copy,0,6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data - delta*2.0 
copy,0,7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & mk & b & !b[0].data=!b[0].data + delta*2.0 
copy,0,8
; plot
hdroff & nroff
printon, '3c84_RR_4spw', /eps
copy,5,0 & xx & reshow, color=!red
copy,6,0 & reshow, color=!blue
copy,7,0 & reshow, color=!green 
copy,8,0 & reshow, color=!yellow
tag, '3C84 (RR)', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron & hdron

;
; <All> per pol
;
; set axis
freexy
setx, xmin2, xmax2
sety, ymin2, ymax2
;
; all LL
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+0 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+4 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+8 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+12 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & nrset,1,[xmin2,xmax2] & !nfit=1 & b & mk 
; plot data
hdroff & nroff
printon, '3c84_LL_ave', /eps
xx
tag, '3C84 (LL) <4 SPW>', 0.20, 0.73, size=2.2, align, 'L', color=!black
tag, 'Tc = 50 K', 0.75, 0.73, size=3.2, align, 'L', color=!black
printoff
nron
hdron
;
; all RR
;
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+1 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 5
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+5 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 6
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+9 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 7
for i=0,n_elements(setAll)-1 do begin & getns, setAll[i]+13 & print, !b[0].scan_num, ' ', string(!b[0].source) & accum & endfor & ave & copy, 0, 8
he3shiftave, [5, 6, 7, 8], /buffer & nrset,1,[xmin2,xmax2] & !nfit=1 & b & mk 
; plot data
hdroff & nroff
printon, '3c84_RR_ave', /eps
xx
tag, '3C84 (RR) <4 SPW>', 0.20, 0.73, size=2.2, align, 'L', color=!black
printoff
nron
hdron

