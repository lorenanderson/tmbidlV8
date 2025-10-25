pro danorigins2,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
            dense=dense,minne=minne,minnp=minnp,bar=bar,$
            cygx=cygx,extend=extend,x=x,noco=noco,nocgps=nocgps,$
            rings=rings,runaway=runaway,help=help,ps=ps
;+
; NAME: DANORIGINS
;       
;        =========================================================
;        Syntax:danorigins,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,$
;            dense=dense,minne=minne,minnp=minnp,bar=bar,$
;            cygx=cygx,extend=extend,x=x,noco=noco,nocgps=nocgps,$
;            rings=rings,runaway=runaway,help=help,ps=ps
;        =========================================================
;
;   danorigins - plot where the stars with proper motions in Cyg OB2
;   -------   originate from
;
;
;   KEYWORDS:  xmin - minimum desired Galactic Longitude in degrees
;              xmax - maximum desired Galactic Longitude in degrees             
;              ymin - minimum desired Galactic Latitude in degrees
;              ymax - maximum desired Galactic Latitude in degrees
;              noco - don't draw contours for CO (H2) emission
;            nocgps - don't draw continuum emission contours
;             dense - plot only the stars coming from the densest ne
;                       regions in the CGPS
;             minne - minimum electron density to qualify a regions as high
;                       density. The default is 200 cm^-3. Must be used
;                       with dense keyword
;             minnp - minimum column density to qualify a regions as high
;                       density. The default is 2e20 cm^-3. Must be used
;                       with dense keyword
;              cygx - plot the region of the entire Cygnus X complex
;            extend - draw star paths that are outside of the plotted
;                     area, up to the border
;           runaway - draw runaway lines and origins in blue  
;               bar - draw a 50 pc scale bar
;                 x - draw an X to indicate origins  
;              help - gives this help
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 18 July 2017 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'danorigins' & return & endif 
;
if Keyword_Set(ps) then printon
;
color=!red
case !clr of  ; take care of PostScript 
             1: clr=color 
          else: clr=!d.name eq 'PS' ? !black : !white
endcase
;
oldplthdr=!plthdr
hdroff
;
;
; Draw 50 pc par if keyword is passed

dist=1.33e+03                   ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
pcs = findgen(20)*10           ; size of bar in pc
theta=atan(pcs/dist)            ; angle in radians
theta=theta*!radeg              ; angle in degrees
gls=findgen(31)*6 & gbs=(findgen(31)-15)*1
euler,80.25,.25,racenter,deccenter,2
x=fltarr(142600)
for i=0,30 do begin
   for j=0,30 do begin
      for k=0,19 do begin
         euler,gls[i],gbs[j],racenter,deccenter,2
         deccirc=deccenter+theta[k]
         euler,racenter,deccirc,glcirc,gbcirc,1
         ;print,sqrt((glcirc-80.25)^2+(gbcirc-.25)^2)
         ;print,theta
         idx=min(where(x eq 0))
         x[idx]=sqrt((glcirc-gls[i])^2+(gbcirc-gbs[j])^2)-theta[k]
      endfor
   endfor
endfor
x=x[where(x ne 0)]
;
print,avg(x)



dist=1.33e+03                   ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
pcs = 200                       ; size of bar in pc
theta=atan(pcs/dist)            ; angle in radians
theta=theta*!radeg              ; angle in degrees
oplotscale,80.25,.25,theta,'200 pc',charsize=1.5,charthick=3.0,thick=3.0,color=!white
euler,80.25,.25,racenter,deccenter,2
deccirc=deccenter+theta
euler,racenter,deccirc,glcirc,gbcirc,1
print,sqrt((glcirc-80.25)^2+(gbcirc-.25)^2)-theta 
;
;

;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
