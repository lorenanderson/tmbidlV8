pro calibrate,plot=plot,help=help
;+
; NAME: CALIBRATE
;       
;
; ===========================================================
; Syntax: calibrate,plot=plot,help=help
; ===========================================================
;
;   calibrate  reads continuum data file and makes 
;   ---------  plot of GBTJy vs OttJy
;
;              originally written for 3C286 data taken
;              for WIM G20/G45 analysis 
;
;   KEYWORDS: /help   gives help
;             /plot  if sends plot to fileout 
;
;-
; MODIFICATION HISTORY:
;
; V8.1 17jul23 tmb 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'calibrate' & return & endif 
;
   filein='/mnt/drang/data/gbt/wim/analysis/calib/Tc.dat'
   fileout='/mnt/drang/data/gbt/wim/analysis/calib/ratioPlot.ps'
;
   if keyword_set(plot) then begin & printon,fileout & endif
;
data=' ' & read_table,filein,data=data
frequency=data.freq
ratio=data.ratio
pol=data.pol
;
title='WIM Data Calibration via 3C286'
xtitle='Frequency (GHz)'
ytitle='Flux Ratio: GBT/Ott'
;
syms,1,1 ; filled circle 
plot,frequency,ratio,psym=8,xrange=[4.0,8.0],yrange=[0.5,2.0], $
     /xstyle,/ystyle,title=title,xtitle=xtitle,ytitle=ytitle, $
     charsize=2.0,thick=1.5
;
if keyword_set(plot) then printoff
;
return
end
