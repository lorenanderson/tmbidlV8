;+
; NAME:
;       aasHE3
;
;            ===========
;            Syntax: aashe3
;            ===========
;
;   aashe3   Flag the channels at the position of the 3-He band 
;   ------   recomb lines for Dec03 setup also valid for jun04
;
;         9 feb 04 modification to shows flags only inside current x-axis display
;
; V5.0 July 2007
; tmb modified 4 Aug 07 to work for any x-axis definition
; V8.1 tmb modified to make visible in ps/eps files by tweaking colors
;          added help 
;
;-
pro aashe3,help=help 
;
on_error,!debug ? 0 : 2
compile_opt idl2      ; all integers are 32bit longwords by default
@CT_IN
;
if keyword_set(help) then begin & get_help,'aashe3' & return & endif 
;
if !d.name eq 'PS' then !white = !black 
;
; get data ranges
;
xmin=min(!x.crange,max=xmax)
ymin=min(!y.crange,max=ymax)
xrange = xmax-xmin
yrange = ymax-ymin
yincr=0.025*yrange
;
; 3He+
;
ch_he3=2020.3
;
if !xx[ch_he3] gt xmin and !xx[ch_he3] lt xmax then begin
   plots, ch_he3,ymin
   plots, ch_he3,ymax+yincr,/continue,thick=2.0,color=!magenta
   xyouts,ch_he3,ymax+yincr+yincr/4.,textoidl('^3He^+'),/data, $
         alignment=0.5,color=!magenta,charsize=2.0,charthick=2.0
endif
;
; define channel array
;
xchan=fltarr(11)
xchan=[3376.4,3087.7,3022.9,$
        999.2, 709.5, 644.4,$
       1645.9,1356.4,1291.6,$
       2171.6,1766.25]
label=['H114\beta','He114\beta','C114\beta',$
       'H130\gamma','He130\gamma','C130\gamma',$
       'H171\eta','He171\eta','C171\eta','H213\xi',$
       'H222\pi']
color=fltarr(11)
color=[!red,!red,!red,$
       !orange,!orange,!orange,$
       !orange,!white,!white,!white,!white]
;
for i=0,n_elements(xchan)-1 do begin
    if !xx[xchan[i]] gt xmin and !xx[xchan[i]] lt xmax then $
       flg_id,!xx[xchan[i]],textoidl(label[i]),color[i], $
              charsize=1.5
endfor
;
@CT_OUT
return
end
