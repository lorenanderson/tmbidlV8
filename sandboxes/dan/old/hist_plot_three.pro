pro hist_plot_multi,data1,data2,data3,min=min,max=max,binsize=binsize,nbins=nbins,$
              xthick=xthick,ythick=ythick,xrange=xrange,yrange=yrange,$
              xtitle=xtitle,ytitle=ytitle,title=title,charsize=charsize,$
              charthick=charthick,thick=thick,colors=colors,help=help,ps=ps
;+
; NAME:
;       HIST_PLOT_MULTI
;
;            ===========================================
;            Syntax: data,min=min,max=max,binsize=binsize,nbins=nbins,$
;              xthick=xthick,ythick=ythick,xrange=xrange,yrange=yrange,$
;              xtitle=xtitle,ytitle=ytitle,title=title,charsize=charsize,$
;              charthick=charthick,thick=thick,help=help,ps=ps
;            ===========================================
;
;   hist_plot_multi same as hist_plot, but for multiple histograms
;   --------------- 
;
;
;   KEYWORDS:  MID   - plot Vmid (Vmid=0.5*(Vmin+Vmax))
;              MIN   - minimum data value to be used
;              MAX   - maximum data value to be used
;          BINSIZE   - sets the size of each bin
;            NBINS   - the total number of bins to be plotted           
;           XRANGE   \
;           YRANGE    \ 
;           XTHICK     \
;           YTHICK      \
;         CHARSIZE       \ Normal keywords used in
;        CHARTHICK       / default for plotting procedure
;           XTITLE      /
;           YTITLE     /
;            TITLE    /
;            THICK   /
;           COLORS  - array of colors 
;             HELP  - get syntax help
;              PS   - creates .ps file 
;
;
; MODIFICATION HISTORY:
;
; V8.0   17 Jul 2017 drr added from Gumley, pg 261
;
;-
;
on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'hist_plot_multi' & return & endif
;if Keyword_Set(ps) then printon
;color=!red
;case !clr of  ; take care of PostScript 
;             1: clr=color 
;          else: clr=!d.name eq 'PS' ? !black : !white
;endcase
;
if ~keyword_set(colors) then colors = [!white,!white]
;
if n_elements(min) eq 0 then begin & min=min([data1,data2]) & endif
if n_elements(max) eq 0 then begin & max=max([data1,data2]) & endif
;
if n_elements(binsize) eq 0 then begin & binsize = (max - min) * .01 & endif
;
min=0-nbins/2.0*binsize ; 4 bins per side
max=nbins/2.0*binsize   ; 4 bins per side 
;
hist=histogram(float(data1),binsize=binsize,min=min,max=max)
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
if ~keyword_set(xtitle)    then begin & xtitle=""                  & endif
if ~keyword_set(ytitle)    then begin & ytitle="N"                 & endif
if ~keyword_set(title)     then begin & title=""                   & endif   
if ~keyword_set(charsize)  then begin & charsize=1                 & endif
if ~keyword_set(charthick) then begin & charthick=1                & endif
if ~keyword_set(xrange)    then begin & xrange=[min(x),max(x)]*1.1 & endif
if ~keyword_set(yrange)    then begin & yrange=[0,max(hist)]*1.1   & endif
if ~keyword_set(xthick)    then begin & xthick=1                   & endif
if ~keyword_set(ythick)    then begin & ythick=1                   & endif
if ~keyword_set(thick)     then begin & thick=1                    & endif

plot,x,y,xtitle=xtitle,ytitle=ytitle,title=title,charsize=charsize,$
     charthick=charthick,xrange=xrange,yrange=yrange,xthick=xthick,$
     ythick=ythick,thick=thick,/xstyle,/ystyle,color=colors[0]

;
hist=histogram(float(data2),binsize=binsize,min=min,max=max)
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
;
oplot,x,y,color=colors[1]
;
hist=histogram(float(data3),binsize=binsize,min=min,max=max)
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
;
oplot,x,y,color=colors[1]
;
if Keyword_Set(ps) then printoff
;
return
end


