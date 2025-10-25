; scripts to test different ways to weight data

; http://pubs.acs.org/doi/abs/10.1021/ac980724h?journalCode=ancham
;
; Optimizing Spectroscopic Signal-to-Noise Ratio in Analysis of Data 
; Collected by a Chromatographic/Spectroscopic System
; Zhongqi Zhang * and James S. McElvain
; Analytical Research & Development Department, Amgen Inc., 
; One Amgen Center Drive, Thousand Oaks, California 91320
; Anal. Chem., 1999, 71 (1), pp 39–45
; DOI: 10.1021/ac980724h
; Publication Date (Web): November 17, 1998
; Copyright © 1999 American Chemical Society
;
; To get an accurate spectrum across a chromatographic peak when analyzing 
; data collected from a chromatography/spectroscopy experiment such as liquid 
; chromatography/mass spectrometry, it is often necessary to sum or average 
; the spectra collected across the chromatographic peak. A common practice 
; is to sum the spectra collected across the entire duration of the chromatographic 
; peak. However, this practice is not ideal in terms of optimizing the 
; signal-to-noise ratio (S/N) of the sum spectrum. In most instances, the 
; spectral signals may be so weak at the earlier and later ends of the 
; chromatographic peak that summing these spectra into the sum spectrum 
; may decrease its overall S/N. This report describes some simple guidelines 
; and methods to analyze data collected by a chromatography/spectroscopy 
; system to achieve the maximum S/N from the available data. More specifically, 
; to achieve a better S/N when summing spectra within one chromatographic peak, 
; only the spectra whose relative abundance is above 38% should be included. 
; To achieve the maximum possible S/N, a matched filter should be applied to 
; the data before the spectra are summed. 

; setup
@/export/home/duli/dbalser/software/idl/tmbidl/sandboxes/dsb/COMPILE.DSB
getns, 1
xx
!flag=1

;---------------------------------------------------------------
; 10 spectra: peak range from 37-100 K in 7 K steps; rms = 100 K.
;
; normal weights
for i=0,9 do begin & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = (100.0 - float(i)*7.0) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum & endfor & ave & xx
; use signal in weights
for i=0,9 do begin & getns, 1 & !b[0].tsys=100.0 & x = indgen(4096) & peak = (100.0 - float(i)*7.0) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum, signal=peak & endfor & ave & xx
; use 38% of peak --> essentially all spectra so normal weights.


o Normal Weights

seed = 10 (snr = 2.39)
RMS in NREGIONs =32.0254
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      76.384     4.688   1997.274     2.462     81.823     5.799    998.810    32.608
seed = 11 (snr = 2.40)
RMS in NREGIONs =31.6683
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      75.879     4.724   1996.565     2.482     81.304     5.845    992.484    32.401


o Weight by signal^2

seed = 10 (snr = 2.42)
RMS in NREGIONs =37.0772
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      89.651     5.271   1998.789     2.403     83.340     5.658   1017.332    33.212
seed = 11 (snr = 2.49)
RMS in NREGIONs =36.9666
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      92.116     5.383   1998.144     2.416     84.309     5.689   1029.165    33.599


o Weight by signal

seed = 10 (snr = 2.46)
RMS in NREGIONs =33.9907
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      83.741     4.832   1998.266     2.330     82.359     5.487   1005.362    32.821
seed = 11 (snr = 2.52)
RMS in NREGIONs =33.5901
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1      84.664     4.876   1997.572     2.339     82.829     5.508   1011.097    33.009


;---------------------------------------------------------------
; 2 spectra: peaks are 10K and 510K; rms = 100K
;
; normal weights
for i=0,1 do begin & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = (10.0 + float(i)*500.0) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum & endfor & ave & xx
; use signal in weights
for i=0,1 do begin & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = (10.0 + float(i)*500.0) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum, signal=peak & endfor & ave & xx
; use 38% of peak --> just brighter spectrum which has snr = 5.1

o Normal Weights

seed = 10 (snr = 3.84)
RMS in NREGIONs =70.9900
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     272.615     9.998   2000.102     1.655     92.009     3.896   1123.161    36.667
seed = 11 (snr = 3.85)
RMS in NREGIONs =73.3165
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     282.102     9.936   1997.912     1.626     94.123     3.828   1148.964    37.510


o Weight by signal^2

seed = 10 (snr = 5.29)
RMS in NREGIONs =101.494
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     537.148    14.412   1999.901     1.248     94.853     2.939   1157.873    37.800
seed = 11 (snr = 5.29)
RMS in NREGIONs =101.385
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     536.812    14.420   1999.900     1.248     94.734     2.938   1156.425    37.753


o Weight by signal

seed = 10 (snr = 5.29)
RMS in NREGIONs =99.5088
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     526.818    14.130   1999.904     1.245     94.668     2.932   1155.610    37.727
seed = 11 (snr = 5.21)
RMS in NREGIONs =99.0485
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1     516.389    14.155   1997.698     1.320     98.236     3.110   1199.176    39.149



;---------------------------------------------------------------
; 10 spectra: peaks are 10,11,26,91,266,635,1306,2411,4106,6571 K;
;             rms = 100K
;
; normal weights
for i=0,9 do begin & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = (10.0 + float(i)^4) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum & endfor & ave & xx
; use signal in weights
for i=0,9 do begin & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = (10.0 + float(i)^4) & print, i, '; peak = ', peak & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+i & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum, signal=peak & endfor & ave & xx
; use 38% of peak --> just the last two spectra
getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = 4106.0 & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+8 & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum & getns, 1 & !b[0].tsys=100.0 & !b[0].tintg = 1.0 & x = indgen(4096) & peak = 6571.0 & center = 2000 & width = 100.0 & rms = 100.0 & seed = 11+9 & f = gaussModelNoise(x, peak, center, width, rms, seed) & !b[0].data = f & xx & pause & accum & ave & xx


o Normal Weights

seed = 10 (snr = 48.2)
RMS in NREGIONs =32.1437
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    1549.789     4.228   1999.852     0.133     99.169     0.312   1210.560    39.520
seed = 11 (snr = 48.8)
RMS in NREGIONs =31.7463
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    1549.031     4.246   1999.814     0.133     99.192     0.314   1210.843    39.530

o Weight by signal^2

seed = 10 (snr = 79.2)
RMS in NREGIONs =68.4628
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    5425.191     9.285   1999.865     0.084    100.113     0.198   1222.088    39.897
seed = 11 (snr = 79.0)
RMS in NREGIONs =68.6013
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    5421.346     9.629   1999.895     0.087     99.855     0.205   1218.936    39.794

o Weight by signal

seed = 10 (snr = 83.6)
RMS in NREGIONs =52.6744
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    4405.818     7.212   1999.876     0.080     99.963     0.189   1220.252    39.837
seed = 11 (snr = 83.0)
RMS in NREGIONs =53.0433
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    4401.985     7.505   1999.881     0.083     99.838     0.197   1218.727    39.787

o Only use 38% of peak

seed = 10 (snr = 75.7)
RMS in NREGIONs =70.3757
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    5328.555     9.895   1999.893     0.091    100.224     0.215   1223.439    39.941
seed = 11 (snr = 75.0)
RMS in NREGIONs =71.0876
G#       Height +/- sigma    Center +/- sigma      FWHM +/- sigma  ==>  kHz       km/sec
  1    5331.666     9.866   1999.855     0.091     99.948     0.214   1220.068    39.831






