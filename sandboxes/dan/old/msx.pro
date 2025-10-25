pro msx,xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax,help=help,ps=ps
;+
; NAME: MSX
;       
;        ===================================================================
;        Syntax:msx,help,ps=ps
;        ===================================================================
;
;   msx  try to find column density from MSX continuum
;   ----- 
;
;
;   KEYWORDS:  
;                help - gives this help
;                  ps - creates .ps file 
;
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'msx' & return & endif 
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
file1='/home/danryb/Cygnus/figures/MSX/308.3_41.31667_D0795P00.fits'
file2='/home/danryb/Cygnus/figures/MSX/308.3_41.31667_D0795P15.fits'
file3='/home/danryb/Cygnus/figures/MSX/308.3_41.31667_D0810P00.fits'
file4='/home/danryb/Cygnus/figures/MSX/308.3_41.31667_D0810P15.fits'
reg1 = mrdfits(file1,0,hdr,status=status,/silent)
reg2 = mrdfits(file2,0,hdr,status=status,/silent)
reg3 = mrdfits(file3,0,hdr,status=status,/silent)
reg4 = mrdfits(file4,0,hdr,status=status,/silent)
;
center_ras=[308.30000000,308.30000000,308.30000000,308.30000000]
center_decs=[41.31667000,41.31667000,41.31667000,41.31667000]
;
dl=-0.001666666707
db= 0.001666666707
gl1=findgen(195)-195/2
gb1=findgen(149)-149/2
gl2=findgen(195)-195/2
gb2=findgen(149)-149/2
gl3=findgen(195)-195/2
gb3=findgen(149)-149/2
gl4=findgen(195)-195/2
gb4=findgen(149)-149/2
gl1=gl1*dl
gb1=gb1*db
gl2=gl2*dl
gb2=gb2*db
gl3=gl3*dl
gb3=gb3*dl
gl4=gl4*dl
gb4=gb4*db
;
reg1[where(reg1 lt 0)]=0
reg2[where(reg1 lt 0)]=0
reg3[where(reg1 lt 0)]=0
reg4[where(reg1 lt 0)]=0
maxr1=max(reg1)
maxr2=max(reg2)
maxr3=max(reg3)
maxr4=max(reg4)
minr1=min(reg1)
minr2=min(reg2)
minr3=min(reg3)
minr4=min(reg4)
maxs=[maxr1,maxr2,maxr3,maxr4]
mins=[minr1,minr2,minr3,minr4]
maxregs=max(maxs)
minregs=min(mins[where(mins gt 0)])
;
if ~keyword_set(xmin) then xmin=min(gl)
if ~keyword_set(xmax) then xmax=max(gl)
if ~keyword_set(ymin) then ymin=min(gb)
if ~keyword_set(ymax) then ymax=max(gb)
nlevels=150
dlev=(maxregs-minregs)/(nlevels-1)
levels=findgen(nlevels)*dlev+minregs
colors=reverse(findgen(nlevels)*250/nlevels)
title=''
xtitle=''
ytitle=''
;
contour,reg1,gl,gb,levels=levels,c_colors=colors,$
        xrange=[xmax,xmin],yrange=[ymin,ymax],/fill,/isotropic,$
        xtitle=xtitle,ytitle=ytitle,title=title,$
        charsize=2.5,charthick=2.5,$
        xthick=2.5,ythick=2.5,/xstyle,/ystyle
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
