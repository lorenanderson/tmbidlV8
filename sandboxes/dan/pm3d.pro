pro pm3d,zoom=zoom,lv=lv,colored=colored,stats=stats,v_avg=v_avg,$
         file=file,help=help,ps=ps
;+
; NAME: PM3D
;       
;        ====================================
;        Syntax:pm3d,help=help,ps=ps
;        ====================================
;
;   pm3d  
;   -------------      
;
;
;   KEYWORDS:  zoom - zoom in to region surrounding DANCe survey
;                lv - draw and lv diagram of the region, with errors
;                     in v  
;           colored - draws stars with velocity-based colors
;             stats - print out important statistic about velocity
;                        distribution  
;             v_avg - take the radial velocity from Kiminke et al (2007) 
;                        to be Vavg, not Vmid
;              zoom - zoom into the region defined by /zoom keyword
;                        in pm3dvmap.pro  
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
if Keyword_Set(help) then begin & get_help,'pm3d' & return & endif 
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
; Read in and plot Cyg OB2 stars in 2007 Kiminki et al paper, with positions 
;   as listed in Wright et al 2015
fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91k=data.mt91
nk=n_elements(mt91k)
vavg=data.vavg
vmid=data.vmid
error=data.e_vavg
low=vavg-error
high=vavg+error
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
radecimal=15.*rah + .25*ram + (1./240.)*ras
glactc, ra, dec, 2000., glong, glat, 1
; convert Vhelio to VLSR
vel_frame,vavg,radecimal,dec,vlsr,inframe='HELIO',outframe='LSR'
vel_frame,vmid,radecimal,dec,vlsr_mid,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
e_vlsr=hi_vlsr-vlsr
;
;
; Set l and b ranges
xmax=81 & xmin=79.5 & ymin=0 & ymax=1.5
if keyword_set(zoom) then begin & xmin=80.05 & xmax=80.4 & ymin=.55 & ymax=.95 & endif
;
syms,1,1,1
if (~keyword_set(lv) and ~keyword_set(colored)) then begin
plot,glong,glat,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle,$
     /isotropic,xtitle="Galactic Longitude",ytitle="Galactic Latitude",$
     charsize=2,charthick=2
endif
;
;
;
; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
;
overlap=fltarr(nw) ; An array that will indicate stars are in both data sets
for i=0,nw-1 do begin ; Kiminki data
    num=mt91w[i]
    for j=0,nk-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
        if mt91k[j] eq num then begin & overlap[i]=1 & endif
   endfor
endfor
;
onlyw=where(overlap ne 1)  ; Identify stars that aren't in the Kiminki data set
mt91wonly=mt91w[onlyw]
rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
syms,1,1,1
if (~keyword_set(lv) and ~keyword_set(colored)) then oplot,glongw,glatw,psym=8,color=!red
;
;
;
; Read and plot stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91pm=data.idmt91
npm=n_elements(mt91pm)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
pmra = data.pmra & pmdec = data.pmdec
e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1
;
propmo_count = 0 ; keep track of how many stars with proper motion data
;
glpropmo=fltarr(56) & gbpropmo=fltarr(56)
; Find which stars are only in Wright et al 2015
for i=0,npm-1 do begin
   for j=0,n_elements(mt91wonly)-1 do begin
      wpmdist=sqrt((glongpropmo[i]-glongw[j])^2+(glatpropmo[i]-glatw[j])^2)
      if (mt91pm[i] eq mt91wonly[j]) or wpmdist lt .001 then begin
         propmo_count = propmo_count + 1
         idx=min(where(glpropmo eq 0))
         glpropmo[idx]=glongpropmo[i] & gbpropmo[idx]=glatpropmo[i]
      endif
   endfor   
endfor
;
;
;
; Find the stars from Kiminki et al not in Wright et al 2015
for i=0,npm-1 do begin
   for j=0,nk-1 do begin
      if mt91pm[i] eq mt91k[j] then begin
         propmo_count = propmo_count + 1
         idx=min(where(glpropmo eq 0))
         glpropmo[idx]=glongpropmo[i] & gbpropmo[idx]=glatpropmo[i]
      endif
   endfor   
endfor
;
if (~keyword_set(lv) and ~keyword_set(colored)) then oplot,glpropmo,gbpropmo,psym=8,color=!blue
;
;
count=0
for i=0,npm-1 do begin
   stars=where(mt91pm[i] eq mt91w)
   if stars ne -1 then begin
      ;print, mt91pm[i],sptype[where(mt91w eq mt91pm[i])],pmra[i],pmdec[i],e_pmra[i],e_pmdec[i]
      count = count +1
   endif 
endfor
;print,count
;
;
;
vra=fltarr(npm)   & vdec=fltarr(npm)
e_vra=fltarr(npm) & e_vdec=fltarr(npm)
vrad=fltarr(npm)  & vmid=fltarr(npm) & e_vrad=fltarr(npm)
glpm=fltarr(npm)  & gbpm=fltarr(npm)
mt91plot=fltarr(npm)
for i=0,npm-1 do begin
   overlapidx=where(mt91k eq mt91pm[i])
   if overlapidx ne -1 then begin
      fillidx=min(where(vdec eq 0))
      vra[fillidx]=pmra[i] & vdec[fillidx]=pmdec[i]
      e_vra[fillidx]=e_pmra[i] & e_vdec[fillidx]=e_pmdec[i]
      vrad[fillidx]=vlsr[overlapidx] & vmid[fillidx]=vlsr_mid[overlapidx]
      e_vrad[fillidx]=e_vlsr[overlapidx]
      glpm[fillidx]=glongpropmo[i] & gbpm[fillidx]=glatpropmo[i]
      mt91plot[fillidx]=mt91pm[i]
   endif
endfor
;
filledidx=where(vdec ne 0)
nvtot=n_elements(filledidx)
vra=vra[filledidx] & vdec=vdec[filledidx]
vraoriginal=vra[filledidx] & vdecoriginal=vdec[filledidx]
e_vra=e_vra[filledidx] & e_vdec=e_vdec[filledidx]
vrad=vrad[filledidx] & vmid=vmid[filledidx] & e_vrad=e_vrad[filledidx]
glpm=glpm[filledidx] & gbpm=gbpm[filledidx]
mt91plot=mt91plot[filledidx]
;
; Now convert the proper motions to velocities
vra=vra*1e-3 & vdec=vdec*1e-3 ; convert from mas/yr to as/yr
e_vra=e_vra*1e-3 & e_vdec=e_vdec*1e-3
as2deg=0.000277778 ; as to degrees conversion factor
vra=vra*as2deg & vdec=vdec*as2deg ; convert to degrees/yr
e_vra=e_vra*as2deg & e_vdec=e_vdec*as2deg
sec2yr=31557600. ; seconds to yr conversion factor
vra=vra/sec2yr & vdec=vdec/sec2yr ; convert to degrees/sec
e_vra=e_vra/sec2yr & e_vdec=e_vdec/sec2yr
vra=vra/!radeg & vdec=vdec/!radeg ; convert to radians/sec
e_vra=e_vra/!radeg & e_vdec=e_vdec/!radeg
;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
dist=1.37e+03
pc2km=3.08567758149137e13       ; conversion from pc to km
dist=dist*pc2km ; convert distance to Cyg OB2 to km
vra=vra*dist & vdec=vdec*dist ; convert to km/s
e_vra=e_vra*dist & e_vdec=e_vdec*dist
;
; If keyword v_avg is passed, take vrad to be vavg, not vmid
if ~keyword_set(v_avg) then vrad=vmid
;
vtotal2=vra^2+vdec^2+vrad^2
vtotal=sqrt(vtotal2)
;
; Now correct for uncertainty in distance to CygOB2
;e_dist_frac=0.06/1.33
e_dist_frac=0.06/1.37
vra_no0=vra
vra_no0[where(vra eq 0)]=1e-3
e_vra=vra_no0*sqrt((e_vra/vra_no0)^2+e_dist_frac^2)
e_vdec=vdec*sqrt((e_vdec/vdec)^2+e_dist_frac^2)
;
; Now calculate the errors
; Use (e_v)^2=((dvtotal/dvrad)*e_vrad)^2 + ((dvtotal/dvra)*e_vra)^2 + ((dvtotal/dvdec)*e_vdec)^2
e_v2=((vrad/vtotal)*e_vrad)^2+ ((vra_no0/vtotal)*e_vra)^2 +$
     ((vdec/vtotal)*e_vdec)^2
e_v=sqrt(e_v2)
;
s=sort(vtotal)
mt91plots=mt91plot[s] & gbpms=gbpm[s] & glpms=glpm[s]
vtotals=vtotal[s] & e_vs=e_v[s] & vrads=vrad[s] & e_vrads=e_vrad[s]
vras=vra[s] & e_vras=e_vra[s] & vdecs=vdec[s] & e_vdecs=e_vdec[s]
for i=0,nvtot-1 do begin
   print,mt91plots[i],glpms[i],gbpms[i],vtotals[i],e_vs[i],$
         vrads[i],e_vrads[i],vras[i],e_vras[i],vdecs[i],e_vdecs[i]
endfor
;
; Calculate and print out statistics
if keyword_set(stats) then begin
   sorte_v=e_v[sort(e_v)]
   fmt='(a22,2x,f11.7,1x,a5)'
   print,'Mean Velocity:',avg(vtotal),'km/s',format=fmt
   print,'Median Velocity:',vtotal[n_elements(vtotal)/2],'km/s',format=fmt
   print,'St Dev Velocity:',stddev(vtotal),'km/s',format=fmt
   print,'Max Velocity:',max(vtotal),'km/s',format=fmt
   print,'Min Velocity:',min(vtotal),'km/s',format=fmt
   print,'Mean Velocity Error:',avg(e_v),'km/s',format=fmt
   print,'Median Velocity Error:',sorte_v[n_elements(e_v)/2],'km/s',format=fmt
   print,'St Dev Velocity Error:',stddev(e_v),'km/s',format=fmt
   print,'Max Velocity Error:',max(e_v),'km/s',format=fmt
   print,'Min Velocity Error:',min(e_v),'km/s',format=fmt
endif
;
if keyword_set(lv) then begin
   ymin=0 & ymax=125 & xmin=80.1 & xmax=80.31
   plot,glpm,vtotal,psym=8,xtitle="Galactic Longitude [deg]",$
        title="l-v Diagram of Cyg OB2",ytitle="|V| [km/s]",$
        yrange=[ymin,ymax],xrange=[xmax,xmin],charsize=2,charthick=2,/xstyle,/ystyle
   for i=0,nvtot-1 do begin
      lo=vtotal[i]-e_v[i] & hi=vtotal[i]+e_v[i]
      if lo lt ymin then lo=ymin
      if hi gt ymax then hi=ymax
      if lo le ymax and hi ge ymin then begin
         plots,glpm[i],lo & plots,glpm[i],hi,/continue
      endif
   endfor
endif
;
;oplot,glpm,gbpm,psym=8,color=!magenta
;plot,glpm,gbpm,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle,/isotropic
ones=where(vtotal lt 10)
tens=where(vtotal gt 10 and vtotal lt 20)
twenties=where(vtotal gt 20 and vtotal lt 30)
thirties=where(vtotal gt 30 and vtotal lt 40)
forties=where(vtotal gt 40 and vtotal lt 50)
fifties=where(vtotal gt 50 and vtotal lt 60) 
onetens=where(vtotal gt 110 and vtotal lt 120)

;for i=0,nvtot-1 do begin
;   plots,glpm[i],gbpm[i],psym=8,color=vtotal[i]*2
;endfor
;
if keyword_set(colored) then begin
plot,glpm,gbpm,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],$
     /xstyle,/ystyle,/isotropic,title="Velocities in Cyg OB2",$
     xtitle="Galactic Longitude",ytitle="Galactic Latitude",$
     charsize=2,charthick=2
case ~keyword_set(v_avg) of
   0: begin
     oplot,glpm[ones],gbpm[ones],psym=8,color=!purple
     oplot,glpm[tens],gbpm[tens],psym=8,color=!blue
     oplot,glpm[twenties],gbpm[twenties],psym=8,color=!green
     oplot,glpm[thirties],gbpm[thirties],psym=8,color=!yellow
     oplot,glpm[fifties],gbpm[fifties],psym=8,color=!orange
     oplot,glpm[onetens],gbpm[onetens],psym=8,color=!red
  end
   1: begin
     oplot,glpm[ones],gbpm[ones],psym=8,color=!purple
     oplot,glpm[tens],gbpm[tens],psym=8,color=!blue
     oplot,glpm[twenties],gbpm[twenties],psym=8,color=!cyan
     oplot,glpm[thirties],gbpm[thirties],psym=8,color=!green
     oplot,glpm[forties],gbpm[forties],psym=8,color=!yellow
     oplot,glpm[fifties],gbpm[fifties],psym=8,color=!orange
     oplot,glpm[onetens],gbpm[onetens],psym=8,color=!red
  end
endcase
endif
; Use if creating a histogram
;hist_plot,vtotal,binsize=10,nbins=26,$
;          xtitle="Velocity [km/s]",ytitle="N",title="Velocities in Cyg OB2",$
;          charsize=2,charthick=2,xthick=2,ythick=2,$
;          xrange=[0,max(vtotal)*1.1],yrange=[0,25]
;
;
color=!black
if keyword_set(ps) then color=!gray
syms,1,1,1
v=textoidl('V_{LSR}')
known='Stars with known '+v
unknown='Stars without known '+v
propmo='Stars with known proper motion'
if (~keyword_set(lv) and ~keyword_set(colored)) then begin
;al_legend,[known,unknown,propmo],colors=[!white,!red,!blue],$
;          psym=[8,8,8],/left_legend,/bottom,background_color=color,$
;          charsize=1.5
endif
;
;
; Make a scale bar by creating a contour of levels and plotting it
; atop the existing contour
n=7 ; number of colors used in the plot
if ~keyword_set(v_avg) then n=8
scl=make_array(2,n)
levels=[0,10,20,30,40,60,120]
if ~keyword_set(v_avg) then levels=[0,10,20,30,40,50,60,120]
for i=0,n-1 do begin & scl[0,i]=levels[i] & scl[1,i]=levels[i] & endfor
lab=textoidl('Velocity [km/s]')
;
; Plot the scale bar
; First adjust the position of the bar based on the x and y ranges
p1=.685
if keyword_set(zoom) then p1=p1-0.085
;
position = [p1,.15,p1+.025,.79]
;colors=[!purple,!blue,!cyan,!green,!yellow,!red]
colors=[!purple,!blue,!green,!yellow,!orange,!red]
if ~keyword_set(v_avg) then colors=[!purple,!blue,!cyan,!green,!yellow,!orange,!red]
if keyword_set(colored) then begin
contour,scl,findgen(2),levels,/noerase,title='',xtitle='',ytitle='',$
        position=position,c_colors=colors,levels=levels,xticks=1,$
        xtickname=replicate(' ',2),charsize=1.3,/fill,xminor=1,yminor=1,/ystyle,$
        yticks=4,yrange=[0,120],ytickv=ticks
        ; Write label for scale bar
        xyouts,position[0]+.04,position[1]+.325,lab,align=0.5,charsize=2.5,charthick=2,$
               /normal,orientation=270
endif
;

;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
