pro fwhmdn,help=help,ps=ps
;+
; NAME: fwhmdn
;       
;
; ====================================================================
; Syntax: fwhmdn, help=help, ps=ps
; ====================================================================
;
;   fwhmdn     plots Full Width Half Maximum (fwhm) values with error
;              bars vs dN, order of transition for N3242, N6543,
;              N6826, N7009
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;            
;
;
; MODIFICATION HISTORY:
;
; V8.0 11may2020 nb
;      03sep2020 tmb tweaked for color 
; 
;-
;
;
on_error,!debug ? 0 : 2
compile_opt idl2
!deja_vu=0
;
if Keyword_Set(help) then begin & get_help,'fwhmdn' & return & endif 
;
if Keyword_Set(ps) then begin fname = 'fwhmdn' & printon, fname & endif

del = textoidl('\Delta')
sdn = del +'N'   
title = 'FWHM vs ' + sdn
xtitle = 'Change in Principle Quantum Number, '+sdn
ytitle = 'FWHM Line Width [km/s]'
subtitle = '+/- 1.5 '+textoidl('\sigma')
;
color=!red
case !clr of                    ; take care of PostScript
      1: clr=color
      else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
fwhm = fltarr(6) & sigfwhm = fltarr(6)
color=[!black,!red,!blue,!purple]
xoff = fltarr(4)
;xoff = [-0.15, -0.05, 0.05, 0.15]
xoff = [0.0,0.0,0.0,0.0]
xval = findgen(6)+1

fname = strarr(4)
;fname = ['/mnt/drang/idl/tmbidlV8/sandboxes/nb/N3242.dat', $
;         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N6543.dat', $
;         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N6826.dat', $
;         '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N7009.dat']
fname = ['/home/bania/papers/he3/pne/data/N3242.dat', $
         '/home/bania/papers/he3/pne/data/N6543.dat', $
         '/home/bania/papers/he3/pne/data/N6826.dat', $
         '/home/bania/papers/he3/pne/data/N7009.dat']

for loop = 0,3 do begin
   file = fname[loop]
;
data=' '
;
read_table,file,data=data,/silent
;
; Eliminate the He RRL measurments
trans = data.trans & idx = where(strmid(trans,0,2) ne 'He')
data = data[idx]
;
kount = n_elements(data)
print, 'number of non He data points is ', kount


for i = 0,5 do begin
   trans = data.trans & dn = data.dn
   fwhm = data.fwhm   & sigfwhm = data.sigfwhm
   tintg = data.tintg
;
   order = i+1
   idx = where(dn eq order)
   n = n_elements(idx) & dn = dn[idx]
   trans = trans[idx]  & tim = tintg[idx]
   wid = fwhm[idx]     & sigwid = sigfwhm[idx]
;
   sumtime = total(tim)
   a = tim/sumtime
   widbar = total(a*wid)
   sigwidbar = sqrt(total((a*sigwid)^2))
   fwhm[i] = widbar
   sigfwhm[i] = sigwidbar
;
   x = xval + xoff[loop]
;  
endfor
;
size = 2.0 & thick = 2.0
case loop of
   0: syms,1,2.0,1 ; n3242 circle
   1: syms,2,2.5,1 ; n6543 triangle
   2: syms,3,2.0,1 ; n6826 square
   3: syms,4,2.5,1 ; n7009 diamond
endcase

; Plot everything. The lines that connect points are drawn black.
; As the result, the lines are not visible in the interactive window.
case loop of
   0: begin
      plot,x,fwhm,psym=8,xtitle=xtitle,ytitle=ytitle, $
           xrange = [0,7], /xstyle, yrange =[20,65], $
           charsize = 2.0, charthick = thick, /ystyle, xthick=2.0, $
           ythick=2.0,color=color[loop]
      oploterror,x,fwhm,(sigfwhm*1.5),psym=-3,linestyle=loop
   end
   else:begin
      if loop eq 3 then begin fwhm=fwhm[0:(n_elements(fwhm)-2)] & x=x[0:(n_elements(x)-2)] & endif
      oplot,x,fwhm,psym=8,color=color[loop]
      oploterror,x,fwhm,(sigfwhm*1.5),linestyle=loop,color=color[loop]
   end
endcase
endfor

items = ['NGC 3242', 'NGC 6543', 'NGC 6826', 'NGC 7009']
sym = [16,17,15,14] & symsize = [2.0,2.5,2.0,2.5]
linst = [0,1,2,3]       & linsize =[0,0.3,0.5,1]
; linsize doesn't work with negative symbols.
al_Legend,items, $
          symsize = symsize, pos=[0.75,0.8], $
          /norm, charsize = 2.0, charthick = 2.0, spacing = 2.5, $
          margin = 1, box = 0, colors=color
;
;al_legend,items,psym=sym, linestyle=linst, $
;          symsize = symsize, linsize=linsize, $
;          box = 0, charsize = 2.0
al_legend, linestyle = linst, pos=[0.69,0.80],/norm, box=0, $
           linsize=0.1, spacing = 2.5, margin = 1, psym=-sym, $
           charsize = .5, symsize = symsize, colors=color
;
if Keyword_Set(ps) then printoff
;
return
end
