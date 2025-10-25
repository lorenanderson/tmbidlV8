pro pmvaryhist,age=age,past=past,cp=cp,both=both,title=title,help=help,ps=ps
;+
; NAME: PMVARYHIST
;       
;        =============================================================
;        Syntax:pmvaryhist,age=age,past=past,cp=cp,help=help,ps=ps
;        =============================================================
;
;   pmvaryhist - make histogram of MC-varied sizes of CygOB2
;   ----------
;
;
;   KEYWORDS:    age - time elapsed, in Myr (1, 2, or 3)
;               past - for the size in the past (default is future)
;                 cp - use the method of Comeron and Pasquali  
;               help - gives this help
;                 ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; 
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'pmvaryhist' & return & endif 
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
if ~keyword_set(age) then age=1
;
;
fname1=['/home/danryb/Cygnus/data/ProperMotions/vary/future_1Myr_10000runs.dat',$
        '/home/danryb/Cygnus/data/ProperMotions/vary/past_1Myr_10000runs.dat']
fname2=['/home/danryb/Cygnus/data/ProperMotions/vary/future_2Myr_10000runs.dat',$
        '/home/danryb/Cygnus/data/ProperMotions/vary/past_2Myr_10000runs.dat']
fname3=['/home/danryb/Cygnus/data/ProperMotions/vary/future_3Myr_10000runs.dat',$
        '/home/danryb/Cygnus/data/ProperMotions/vary/past_3Myr_10000runs.dat']
;
;
case age of
   1: fname=fname1[keyword_set(past)]
   2: fname=fname2[keyword_set(past)]
   3: fname=fname3[keyword_set(past)]
endcase
;
data=' '
read_table,fname,data=data,/silent
size=data.size
if keyword_set(cp) then size=data.size_cp
if ~keyword_set(title) then title=''
;
if ~keyword_set(both) then begin
   diff = round(max([avg(size)-min(size),max(size)-avg(size)])*110)/100.
   xcenter=round(avg(size)*100)/100.
   xmin=xcenter-diff
   xmax=xcenter+diff
   binsize=2*.001/!radeg*1.37e+3;.05
   nbins=8000
   xtitle=textoidl('Diameter (pc)')
   hist_plot,size,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title=title,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax]
;
endif else begin
   case age of
      1: fname=fname1[keyword_set(past)] 
      2: fname=fname2[keyword_set(past)] 
      3: fname=fname3[keyword_set(past)] 
   endcase
   data=' '
   read_table,fname,data=data,/silent
   size    = data.size
   size_cp = data.size_cp
   sizes   = [size,size_cp]

   diff = round(max([avg(sizes)-min(sizes),max(sizes)-avg(sizes)])*110)/100.
   xcenter=round(avg(sizes)*100)/100.
   xmin=xcenter-diff
   xmax=xcenter+diff
   binsize=2*.001/!radeg*1.37e+3;.05
   nbins=8000
   xtitle=textoidl('Diameter (pc)')

   colors=[!white,!red]
   if keyword_set(ps) then colors = [!black,!red]
   
   hist_plot_multi,size,size_cp,binsize=binsize,nbins=nbins,$
                   xtitle=xtitle,ytitle="N",title=title,$
                   charsize=2,charthick=2,xthick=2,ythick=2,$
                   xrange=[xmin,xmax],colors=colors
   case age of
      1: begin
         xcoords = [44,49]
         ycoords = [30,30]
         end
      2: begin
         xcoords = [84,98]
         ycoords = [100,100]
         end
      3: begin
         xcoords = [124,143]
         ycoords = [80,80]         
         end
   endcase
   xyouts,xcoords[0],ycoords[0],'No adjustment',color=colors[0],/data,$
          charsize=2.0,charthick=1.5
   xyouts,xcoords[1],ycoords[1],'Adjusted',color=colors[1],/data,$
          charsize=2.0,charthick=1.5
endelse
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
