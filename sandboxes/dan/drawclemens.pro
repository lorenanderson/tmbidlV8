pro drawclemens,scale=scale,help=help
;+
; NAME:
;       DRAWCLEMENS
;
;            ===========================================
;            Syntax: drawclemens,scale=scale,help=help
;            ===========================================
;
;   drawclemens draw the vectors and circles from Clemens' analysis  
;   -----------    
;
;
;   KEYWORDS: SCALE - scale (relative to 1) of thickensses
;                       of features drawn on plot
;              HELP - get syntax help
;
;
;-
; 
if keyword_set(help) then begin & get_help,'drawclemens' & return & endif
if ~keyword_set(scale) then scale=1.0
fname='/home/danryb/Cygnus/data/ClemensWork/lines.dat'
data=' '
read_table,fname,data=data,/silent
gl1=data.gl1
gb1=data.gb1
gl2=data.gl2
gb2=data.gb2
color=data.color
thick=data.thick
ppol=data.percentpol
nlines=n_elements(gl1)
for i=0,nlines-1 do begin
   str=color[i]
   case strmatch(str,'green') of
      1: clr=!green
      0: begin
         if strmatch(str,'magenta') then clr=!magenta
         if strmatch(str,'blue')    then clr=!blue
         if strmatch(str,'white')   then clr=!white
      end
   endcase
   if clr ne !white then begin
      plots,gl1[i],gb1[i]
      plots,gl2[i],gb2[i],/continue,thick=thick[i]*scale,color=clr
   endif
endfor
;
fname='/home/danryb/Cygnus/data/ClemensWork/circles.dat'
data=' '
read_table,fname,data=data,/silent
glcenter=data.glcenter
gbcenter=data.gbcenter
size=data.size
color=data.color
thick=data.thick
ncircle=n_elements(glcenter)
;
as2deg=1./3600.
size=size*as2deg
;
for i=0,ncircle-1 do begin
   str=color[i]
   case strmatch(str,'yellow') of
      1: clr=!yellow
      0: clr=!cyan
   endcase
   tvcircle,size[i],glcenter[i],gbcenter[i],clr,/data,thick=thick[i]*scale
endfor
;
return
end

