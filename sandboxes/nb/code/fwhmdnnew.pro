pro fwhmdnnew,help=help,ps=ps
;+
; NAME: fwhmdnnew
;       
;
; ====================================================================
; Syntax: fwhmdnnew, help=help, ps=ps
; ====================================================================
;
;   fwhmdn     plots Full Width Half Maximum (fwhm) values with error
;              bars vs dN, order of transition for S206, S209, G29.9,
;              NGC7538, M16.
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
fname = '/mnt/drang/idl/tmbidlV8/sandboxes/nb/FWHMdNnew'
if Keyword_Set(ps) then begin fname = fname & printon, fname & endif

del = textoidl('\Delta')
sdn = del +'N'   
title = 'FWHM vs ' + sdn
xtitle = 'Change in Principle Quantum Number, '+sdn
ytitle = 'FWHM Line Width [km/s]'
subtitle = '+/- 1.5 '+textoidl('\sigma')

color=!red
case !clr of                    ; take care of PostScript
      1: clr=color
      else: clr=!d.name eq 'PS' ? !black : !white
endcase


   
fwhmX = fltarr(14) & sigfwhmX = fltarr(14)
xoff = fltarr(5) & xoff = [-0.2, -0.1, 0, 0.1, 0.2]
xval = findgen(14)+1

fname=strarr(5)
fname=['/mnt/drang/idl/tmbidlV8/sandboxes/nb/S206.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/S209.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/G29_9.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/N7538.dat', $
       '/mnt/drang/idl/tmbidlV8/sandboxes/nb/M16.dat']

for loop=0,4 do begin
   file=fname[loop]                   
;
data=' '
;
read_table,file,data=data,/silent
;
; eliminate the He RRL measurments
;
;print,loop
trans=data.trans
idx=where(strmid(trans,0,2) ne 'He' and strmid(trans,0,1) ne 'C')
data=data[idx]
;
kount=n_elements(data)
print,'number of non He data points is ',kount


fwhmX = fltarr(14)
sigfwhmX = fltarr(14)

for i = 0,13 do begin
   src = data.source
   trans = data.trans & dn = data.dn
   fwhm = data.fwhm   & sigfwhm = data.sigfwhm
   tintg = data.tintg
;
   order = i+1
   idx = where(dn eq order)
   n = n_elements(idx) & dn = dn[idx]
   trans = trans[idx]  & tim = tintg[idx]
   wid = fwhm[idx]     & sigwid = sigfwhm[idx]



   sumtime = total(tim)
   a = tim/sumtime
   widbar = total(a*wid)
   sigwidbar = sqrt(total((a*sigwid)^2))
   fwhmX[i] = widbar
   sigfwhmX[i] = sigwidbar

   x = xval + xoff[loop]


endfor


size = 2.0 & thick = 2.0
case loop of
   0: syms,1,1.3,1
   1: syms,2,1.5,1
   2: syms,3,1.1,1
   3: syms,4,1.5,1
   4: syms,7,0.1,1 
endcase

; Plot everything. The lines that connect points are drawn black.
; As the result, the lines are not visible in the interactive window.




case loop of
   0: begin
      remove,[9],fwhmX,sigfwhmX,x
      plot,x,fwhmX,psym=8,xtitle=xtitle,ytitle=ytitle, $
           xrange = [0,15], /xstyle, yrange=[15,45], $
           charsize = 2.0, charthick = thick, /ystyle, xthick=2.0, $
           ythick=2.0
      oploterror,x,fwhmX,(sigfwhmX),psym=-3,linestyle=loop
   end

   4:begin
       remove,[9,11,13],fwhmX,sigfwhmX,x 
       oplot,x,fwhmX,psym=7,symsize=1.5
        oploterror,x,fwhmX,sigfwhmX,psym=-3, linestyle=loop
        end
   
   else:begin
      remove,[9],fwhmX,sigfwhmX,x
      oplot,x,fwhmX,psym=8
      oploterror,x,fwhmX,(sigfwhmX),linestyle=loop
   end
endcase
endfor

items=['S206','S209','G29.9','NGC 7538', 'M16']
sym = [16,17,15,14,7] & symsize = [1.2,1.4,1.0,1.4,1.5]
linst = [0,1,2,3,4]       & linsize =[0,0.3,0.5,1,1]
; linsize doesn't work with negative symbols.
al_Legend,items, $
          symsize = symsize, pos=[0.78,0.8], $
          /norm, charsize = 2.0, charthick = 2.0, spacing = 2.5, $
          margin = 1, box = 0


;al_legend,items,psym=sym, linestyle=linst, $
;          symsize = symsize, linsize=linsize, $
;          box = 0, charsize = 2.0
al_legend, linestyle = linst, pos=[0.73,0.80],/norm, box=0, $
           linsize=0.1, spacing = 2.5, margin = 1, psym=-sym, $
           charsize = .5, symsize = symsize






if Keyword_Set(ps) then printoff
;
;
return
end
