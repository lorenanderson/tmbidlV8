pro tpkVSfwhmN7009,help=help,ps=ps
;+
; NAME: tpkVSfwhmN7009
;       
;
; ====================================================================
; Syntax: tpkVSfwhmN6543, help=help, ps=ps
; ====================================================================
;
;   yplusN6543     plots yplus values with error bars vs dN, order of
;             transition using the data from N6543.dat file.
;                 
;
;   KEYWORDS: /help   gives help
;             /ps     creates .ps file
;-            
;
;
; MODIFICATION HISTORY:
;
; V8.0 04apr2020 nb
;

on_error,!debug ? 0 : 2
compile_opt idl2
if Keyword_Set(help) then begin & get_help, 'tpkVSfwhmN7009' & return & endif

if Keyword_Set(ps) then begin & fname ='tpkvsfwhmN7009' & printon, fname  & endif

fname = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N7009.dat'
data=' '

read_table,fname,data=data,/silent
tpk=data.tpk
sigtpk=data.sigtpk
fwhm=data.fwhm
sigfwhm=data.sigfwhm
dn=data.dn
trans=data.trans
syms,1,1,1

clr = [!red,!green,!magenta,!blue,!purple,!red,!orange]

ytitle = 'Tpk, mK'
xtitle = 'FWHM, km/s'
subtitle = ''
size = 2.0 & thick = 2.0
color = !red
for i = 0, 5 do begin
   idx = where (dn eq i+1 and strmid(trans,0,2) ne 'He')
   t=tpk[idx]
   w=fwhm[idx]
   idxHe = where (dn eq i+1 and strmid(trans,0,2) eq 'He')
   tHe=tpk[idxHe]
   wHe=fwhm[idxHe]
   if i eq 0 then begin
      plot, w, t, xtitle=xtitle, ytitle=ytitle, charsize=size, /ystyle, $
               charthick=thick, psym = 8, /xstyle, xrange = [20,50], $
               yrange = [-5,60], symsize = 1.0
      ;oplot, wHe, tHe, psym = 7
      endif else begin
         oplot, w, t, psym = 8, color = clr[i]
         ;if i le 2 then begin
         ;   oplot, wHe, tHe, psym = 7, color = clr[i]
         ;endif
   endelse
endfor

xyouts,0.18,0.73, 'NGC 7009', /normal, charsize = size, charthick = thick

if Keyword_Set(ps) then begin &  printoff  & endif
return
end
