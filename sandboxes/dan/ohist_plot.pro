pro ohist_plot,data,thick=thick,color=color,$
               nbins=nbins,binsize=binsize,help=help
;+
; NAME:
;       OHIST_PLOT
;
;            ==================================================
;            Syntax: ohist_plot,data,thick=thick,color=color,$
;                      nbins=nbins,binsize=binsize,help=help
;            ==================================================
;
;   ohist_plot   Plot a histogram on top of an existing histogram.
;   ----------     This procedure is adapted from hist_plot procedure
;                  in Gumley, page 261
;
;
;   KEYWORDS:
  ;          THICK   - thickness of line
;            COLOR   - color of the line
;            NBINS   - number of bins
;          BINSIZE   - size of bins  
;             HELP   - get syntax help
;               PS   - creates .ps file 
;
;
; MODIFICATION HISTORY:
;
; V8.0   13 Jun 2018 drr
;
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'ohist_plot' & return & endif

if ~keyword_set(color) then color=!black
;
if n_elements(min) eq 0 then begin & min=min(data) & endif
if n_elements(max) eq 0 then begin & max=max(data) & endif
;
if n_elements(binsize) eq 0 then begin & binsize = (max - min) * .01 & endif
;
min=0-nbins/2.0*binsize ; 4 bins per side
max=nbins/2.0*binsize   ; 4 bins per side 
;
hist=histogram(float(data),binsize=binsize,min=min,max=max)
hist=[hist]
nhist=n_elements(hist)
bins=lindgen(nhist)*binsize+min
x=fltarr(2,nhist)
x[2*lindgen(nhist)] = bins
x[2*lindgen(nhist)+1] = bins
y=fltarr(2,nhist)
y[2*lindgen(nhist)] = hist
y[2*lindgen(nhist)+1] = hist
y=shift(y,1)
if ~keyword_set(thick)     then begin & thick=1                    & endif

oplot,x,y,thick=thick,color=color
;
if Keyword_Set(ps) then printoff
;
return
end


