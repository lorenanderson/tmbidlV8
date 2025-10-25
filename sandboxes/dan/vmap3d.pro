pro vmap3d,zoom=zoom,vra=vra,vdec=vdec,vlos=vlos,vsky=vsky,v3d=v3d,$
             v_avg=v_avg,legend=legend,help=help,ps=ps
;+
; NAME: VMAP3D
;       
;        =========================================================
;        Syntax:vmap3d,zoom=zoom,vra=vra,vdec=vdec,vlos=vlos,$
;                        v_mid=v_mid,legend=legend,back=back,$
;                        help=help,ps=ps
;        =========================================================
;
;   vmap3d  
;   -------------      
;
;
;   KEYWORDS:  zoom - zoom in to region surrounding DANCe survey
;               vra - draw lines representing motion in ra
;              vdec - draw lines representing motion in dec
;              vlos - draw lines representing radial motion
;             v_avg - take the radial velocity from Kiminke et al (2007) 
;                        to be Vavg, not Vmid
;               v3d - plot three dimensional velocity  
;            legend - draw a legend
;              vsky - draw the sum of vra and vdec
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
if Keyword_Set(help) then begin & get_help,'vmap3d' & return & endif 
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
;
vrad=vlsr
if ~keyword_set(v_avg) then vrad=vlsr_mid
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

; Read and plot stars from Wright et al 2015 not in the Kiminki RV paper
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
age = data.age
mass = data.mass
sptype = data.sptype
;
overlap=fltarr(npm) ; An array that will indicate stars are in both data sets
for i=0,npm-1 do begin ; Kiminki data
    num=mt91pm[i]
    for j=0,nw-1 do begin ; Wright data
       if mt91w[j] eq num then overlap[i]=j
   endfor
endfor
;
mt91w=mt91w[overlap]
age=age[overlap]
mass=mass[overlap]
sptype=sptype[overlap]
;
propmo_count = 0 ; keep track of how many stars with proper motion data
;
plotgl=fltarr(npm) & plotgb=fltarr(npm)
plotpmra=fltarr(npm) & plotpmdec=fltarr(npm)
plotglnewra=fltarr(npm) & plotgbnewra=fltarr(npm)
plotglnewdec=fltarr(npm) & plotgbnewdec=fltarr(npm)
gldests=fltarr(npm) & gbdests=fltarr(npm)
plotvrad=fltarr(npm)
plotmt91=fltarr(npm)
; Find which stars are only in Wright et al 2015
;
for i=0,npm-1 do begin
   for j=0,nk-1 do begin
      if mt91pm[i] eq mt91k[j] then begin
         idx=min(where(plotvrad eq 0))
         plotmt91[idx]=mt91pm[i]
         plotgl[idx]=glongpropmo[i] & plotgb[idx]=glatpropmo[i]
         plotpmra[idx]=pmra[i] & plotpmdec[idx]=pmdec[i]
         plotvrad[idx]=vrad[j]
         deltara=pmra[i]/54000. & deltadec=pmdec[i]/3600. 
         deltara=deltara*1e3*age[i] & deltadec=deltadec*1e3*age[i]
         newra=ra[i]+deltara       & newdec=dec[i]+deltadec
         glactc,newra,dec[i],2000,newglra,newgbra,1
         glactc,ra[i],newdec,2000,newgldec,newgbdec,1
         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
         glactc,newra,newdec,2000,gldest,gbdest,1
         gldests[idx]=gldest & gbdests[idx]=gbdest
      endif
   endfor
endfor
;
filled=where(plotvrad ne 0)
nplot=n_elements(filled)
plotmt91=plotmt91[filled]
plotgl=plotgl[filled] & plotgb=plotgb[filled]
plotpmra=plotpmra[filled] & plotpmdec=plotpmdec[filled]
plotglnewra=plotglnewra[filled] & plotgbnewra=plotgbnewra[filled]
plotglnewdec=plotglnewdec[filled] & plotgbnewdec=plotgbnewdec[filled]
gldests=gldests[filled] & gbdests=gbdests[filled]
plotvrad=plotvrad[filled]
;
vmax=max(sqrt((plotpmra)^2+(plotpmdec)^2))*6.30482
velocities=sqrt(plotpmra^2+plotpmdec^2)*6.30482
;
syms,1,0,1
;
; Set l and b ranges
ymin=79.5 & ymax=81 & zmin=0 & zmax=1.5 & xmin=-1 & xmax=1
if keyword_set(zoom) then begin
   ymin=80.0 & ymax=80.4
   zmin=.55   & zmax=.95
   xmin=-.2   & xmax=.2
endif
;
surface,dist(10),/xstyle,/ystyle,/zstyle,/nodata,/save, $
        xrange=[xmin,xmax],yrange=[ymin,ymax],zrange=[zmin,zmax],$
        xtitle='',ytitle='l',ztitle='b',title='Space Velocities of OB Stars',$
        xtickname=replicate(' ', 7),xminor=0,$
        charsize=2,charthick=1

syms,1,1.5,1
zeros=fltarr(nplot)
plots,zeros,plotgl,plotgb,color=!blue,psym=8,/t3d
;
;
;
angleperkms=.0025 ; angular distance for 1 km/s on plot
;
;
;
if keyword_set(vlos) then begin
   vradcolor=!red
   maxvrad=max(plotvrad)
   for i=0,nplot-1 do begin
      length=plotvrad[i]*angleperkms
      plots,0,plotgl[i],plotgb[i],/t3d
      plots,length,plotgl[i],plotgb[i],/t3d,/continue,color=vradcolor
   endfor
endif
;
scale=velocities*angleperkms/(sqrt((gldests-plotgl)^2+(gbdests-plotgb)^2))
rascale=velocities*angleperkms/$
        (sqrt((plotglnewra-plotgl)^2+(plotgbnewra-plotgb)^2))
decscale=velocities*angleperkms/$
        (sqrt((plotglnewdec-plotgl)^2+(plotgbnewdec-plotgb)^2))
;
; Plot lines showing ra velocity
if keyword_set(vra) then begin
   for i=0,nplot -1 do begin
      newlpt=plotgl[i] + (plotglnewra[i]-plotgl[i])*rascale[i]
      newbpt=plotgb[i] + (plotgbnewra[i]-plotgb[i])*rascale[i]
      vracolor=!red
      plots,0,plotgl[i],plotgb[i],/t3d
      plots,0,newlpt,newbpt,/t3d,/continue,color=vracolor
   endfor
endif
;
; Plot lines showing dec velocity
if keyword_set(vdec) then begin
   for i=0,nplot -1 do begin
      newlpt=plotgl[i] + (plotglnewdec[i]-plotgl[i])*decscale[i]
      newbpt=plotgb[i] + (plotgbnewdec[i]-plotgb[i])*decscale[i]
      vdeccolor=!red
      plots,0,plotgl[i],plotgb[i],/t3d
      plots,0,newlpt,newbpt,/t3d,/continue,color=vdeccolor
   endfor
endif
;
; Plot lines showing the velocity across the sky, vra+vdec
if keyword_set(vsky) then begin
   for i=0,nplot -1 do begin
      newlpt=(gldests[i]-plotgl[i])*scale[i]+plotgl[i]
      newbpt=(gbdests[i]-plotgb[i])*scale[i]+plotgb[i]
      plots,0,plotgl[i],plotgb[i],/t3d
      plots,0,newlpt,newbpt,/t3d,/continue,color=!yellow
   endfor
endif

x3d=findgen(nplot)
if keyword_set(v3d) then begin
   for i=0,nplot -1 do begin
      newlpt=(gldests[i]-plotgl[i])*scale[i]+plotgl[i]
      newbpt=(gbdests[i]-plotgb[i])*scale[i]+plotgb[i]
      length=plotvrad[i]*angleperkms
      v3dcolor=!red
      plots,0,plotgl[i],plotgb[i],/t3d
      plots,length,newlpt,newbpt,/t3d,/continue,color=v3dcolor
      x3d[i]=sqrt(length^2+(newlpt-plotgl[i])^2+(newbpt-plotgb[i])^2)
   endfor
endif
;
;
;
; Draw the velocity scale
x1=xmin+0.1*(xmax-xmin)
y1=ymax-0.1*(ymax-ymin)
z1=zmin+0.1*(zmax-zmin)
plots,x1,y1,z1,/t3d
plots,xmin+0.1*(xmax-xmin)+10*angleperkms,ymax-0.1*(ymax-ymin),$
      zmin+0.1*(zmax-zmin),/t3d,/continue,color=!red
vlabel=textoidl('10 kms^{-1}')
xyouts,x1,y1,vlabel,z=z1+0.1*(zmax-zmin),/t3d,charsize=2,charthick=1,$
       /data
; Draw the distance scale
x1=xmin+0.1*(xmax-xmin)
y1=80.3
z1=zmin+0.1*(zmax-zmin)
;dist=1.33e+3 ; distance to Cyg OB2
dist=1.37e+03
pc_5theta=5./dist               ; angle subtended by 5pc
pc_5theta=pc_5theta*!radeg    ; convert to degrees
y2=y1-pc_5theta
plots,x1,y1,z1,/t3d
plots,x1,y2,z1,/t3d,/continue
vlabel=textoidl('5 pc')
xyouts,x1,avg([y1,y2]),vlabel,z=z1+0.1*(zmax-zmin),/t3d,$
       charsize=2.5,charthick=1,/data,orientation=-90
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
