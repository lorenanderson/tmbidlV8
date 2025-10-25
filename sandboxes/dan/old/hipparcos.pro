pro hipparcos,ob=ob,cob2=cob2,hist=hist,stats=stats,help=help,ps=ps
;+
; NAME: HIPPARCOS
;       
;        ============================================================
;        Syntax:hipparcos,ob=ob,cob2=cob2,stats=stats,help=help,ps=ps
;        ============================================================
;
;   hipparcos  
;   -------------      
;
;
;   KEYWORDS:    ob - only ob stars
;              cob2 - only stars close to cygob2
;              hist - plot a histogram
;             stats - print out stats on the plotted stars  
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
if Keyword_Set(help) then begin & get_help,'hipparcos' & return & endif 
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
cygdistance=1.37e+3 ; kpc
;
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat'
data=' ' 
read_table, fname, data=data, /silent
mt91pm=data.idmt91
npm=n_elements(mt91pm)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
rapm = tenv(rah, ram, ras)
decpm = tenv(decd, decm, decs)
pmra = data.pmra
pmdec = data.pmdec
e_pmra = data.e_pmra
e_pmdec = data.e_pmdec
glactc, rapm, decpm, 2000., glpm, gbpm, 1
;
;
;
fname='/home/danryb/Cygnus/data/wrt15.dat'
data=' '
read_table,fname,data=data,/silent
mt91o = data.mt91
n91 = n_elements(mt91o)
sptype91o = data.sptype
;
mt91=fltarr(npm)
sptype91=strarr(npm)
for i=0,npm-1 do begin
   for j=0,n91-1 do begin
      if mt91pm[i] eq mt91o[j] then begin
         mt91[i]=mt91o[j]
         sptype91[i]=sptype91o[j]
      endif
   endfor   
endfor
nones=where(mt91 eq 0)
if nones ne -1 then begin
   mt91[nones] = mt91pm[nones]
   sptype91[nones] = '---'
endif
;
;
;
;fname='/home/danryb/Cygnus/data/Parallax/targets2.dat'
fname='/home/danryb/Cygnus/data/Parallax/targets3.dat'
data=' '
read_table,fname,data=data,/silent
hipname = data.name
nhip = n_elements(hipname)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
rapar = tenv(rah, ram, ras)
decpar = tenv(decd, decm, decs)
pmrahip = data.pm_ra
pmdechip = data.pm_dec
parallax = data.parallax
sptype = data.spect_type
;offset = data.offset
e_parallax =  data.e_parallax
glactc, rapar, decpar, 2000., glpar, gbpar, 1
;
fmt='(i3,2x,a9,2x,f6.3,2x,f6.3,2x,f6.3,2x,f6.3,a8,2x,a8,2x,f8.4)'
for i=0,npm-1 do begin
   for j=0,nhip-1 do begin
      if sqrt((glpm[i]-glpar[j])^2+(gbpm[i]-gbpar[j])^2) lt .01 then begin
         print,mt91pm[i],hipname[j],pmra[i],pmdec[i],$
               pmrahip[j],pmdechip[j],sptype[j],sptype91[j],$
               parallax[j],format=fmt
      endif
   endfor
endfor
;
;
;
;fname='/home/danryb/Cygnus/data/Parallax/testpar.dat'
;data=' '
;read_table,fname,data=data,/silent
;hipname = data.name
;nhip = n_elements(hipname)
;rah = data.rah & ram = data.ram & ras = data.ras 
;decd = data.decd & decm = data.decm & decs = data.decs
;rapar = tenv(rah, ram, ras)
;decpar = tenv(decd, decm, decs)
;pmrahip = data.pm_ra
;pmdechip = data.pm_dec
;parallax = data.parallax
;sptype = data.spect_type
;offset = data.offset
;glactc, rapar, decpar, 2000., glpar, gbpar, 1
;
if keyword_set(ob) then begin
   obs=where(strmatch(sptype,'O*') or strmatch(sptype,'B*'))
   hipname = hipname[obs] 
   nhip = n_elements(hipname)
   rapar = rapar[obs]
   decpar = decpar[obs]
   pmrahip = pmrahip[obs]
   pmdechip = pmdechip[obs]
   parallax = parallax[obs]
   sptype = sptype[obs]
   ;offset = offset[obs]
   e_parallax = e_parallax[obs]
   glpar =  glpar[obs]
   gbpar = gbpar[obs]
endif
;
if keyword_set(cob2) then begin
   xmax=81 & xmin=79.5 & ymin=0 & ymax=1.5
   cob2=where(glpar ge xmin and glpar le xmax $
             and gbpar ge ymin and gbpar le ymax)
   hipname = hipname[cob2] 
   nhip = n_elements(hipname)
   rapar = rapar[cob2]
   decpar = decpar[cob2]
   pmrahip = pmrahip[cob2]
   pmdechip = pmdechip[cob2]
   parallax = parallax[cob2]
   sptype = sptype[cob2]
   ;offset = offset[cob2]
   e_parallax = e_parallax[cob2]
   glpar =  glpar[cob2]
   gbpar = gbpar[cob2]
endif
;
;e_distance=abs(e_parallax)/(parallax^2)
parallax=abs(parallax)
parallax=parallax*1e-3
parallax=parallax[where(parallax gt 0)]
e_parallax=abs(e_parallax)
e_parallax=e_parallax*1e-3
e_parallax=e_parallax[where(e_parallax gt 0)]
distance=1/parallax
e_distance=e_parallax/(parallax^2)
nd=n_elements(distance)
;
if ~keyword_set(hist) then begin
   syms,1,1,1
   plot,findgen(nd),distance,psym=8,$
        xrange=[0,n_elements(parallax)],yrange=[0,4e+3],$
        /xstyle,/ystyle,xtitle='',ytitle='Distance [pc]',$
        charsize=2,charthick=2
endif else begin
   xrange=[0,4000]
   if keyword_set(cob2) then xrange=[0,2000]
   hist_plot,distance,min=0,max=2000,nbins=100,binsize=100,xrange=xrange,$
             xtitle="Distance [pc]",ytitle="",$
             title="Distances derived from HIPPARCOS parallaxes",$
             thick=2,charthick=2,charsize=2
   flagcolor=!white
   if keyword_set(ps) then flagcolor=!black
   flag,cygdistance,color=flagcolor,/no_value
   dstr=textoidl('1.37 kpc')
   height=0
   case keyword_set(cob2) of
   1: if keyword_set(ob) then begin & height=0.925 & endif $
      else begin & height=2.75 & endelse
   0: if keyword_set(ob) then begin & height=14 & endif $
      else begin & height=37 & endelse
   endcase
   xyouts,0.98*cygdistance,height,dstr,charsize=1.5,charthick=1.5,$
          orientation=90,color=flagcolor
endelse
;
if keyword_set(stats) then begin
   fmtstats='(a9,2x,f6.3,2x,f6.3,2x,f6.3,2x,a8,2x,f10.5,2x,f10.5)'
   for i=0,nhip-1 do begin
      print,hipname[i],pmrahip[i],pmdechip[i],$
            parallax[i],sptype[i],distance[i],$
            e_distance[i],format=fmtstats      
   endfor
endif
;
fmt='(a34,5x,f10.4,2x,a2)'
print,"Average of plotted distances [pc]:",$
      avg(distance),'pc',format=fmt
if keyword_set(cob2) then begin
   cob2fmt='(a37,2x,f10.4,2x,a2)'
   print,"Average of plotted distances >= 1kpc:",$
         avg(distance[where(distance ge 1000)]),$
         'pc',format=cob2fmt
endif
;
openw,unit,'/home/danryb/Cygnus/data/tests/testwrite.dat',/get_lun
printf,unit,'this is a test',format='(a14)'
free_lun,unit
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
