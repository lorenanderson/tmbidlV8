pro pstest,k07=k07,dance=dance,twod=twod,threed=threed,$
           v_mid=v_mid,origins=origins,mult=mult,help=help,ps=ps
;+
; NAME: PSTEST
;       
;        ===================================================
;        Syntax:pstest,help=help,ps=ps
;        ===================================================
;
;   pstest  
;   -------------      
;
;
;   KEYWORDS:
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
if Keyword_Set(help) then begin & get_help,'pstest' & return & endif 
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
fname='/home/danryb/Cygnus/figures/test.ps'
psopen,fname,/TIMES,/BOLD,/ISOLATIN1,/color,/OBLIQUE
setcolors,/system_variables
;x=findgen(10)
;y=findgen(10)
;plot,x,y
ymin=79.5 & ymax=81 & zmin=0 & zmax=1.5 & xmin=-1 & xmax=1
surface,dist(10),/xstyle,/ystyle,/zstyle,/nodata,/save, $
        xrange=[xmin,xmax],yrange=[ymin,ymax],zrange=[zmin,zmax],$
        xtitle='',ytitle='l',ztitle='b',$
        xtickname=replicate(' ', 7),xminor=0,$
        charsize=2,charthick=1
psclose
setcolors,/system_variables
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
