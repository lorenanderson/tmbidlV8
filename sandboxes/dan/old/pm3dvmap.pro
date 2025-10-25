pro pm3dvmap,zoom=zoom,vra=vra,vdec=vdec,vlos=vlos,vsky=vsky,$
             v_mid=v_mid,back=back,legend=legend,help=help,ps=ps
;+
; NAME: PM3DVMAP
;       
;        =========================================================
;        Syntax:pm3dvmap,zoom=zoom,vra=vra,vdec=vdec,vlos=vlos,$
;                        v_mid=v_mid,legend=legend,back=back,$
;                        help=help,ps=ps
;        =========================================================
;
;   pm3dvmap  
;   -------------      
;
;
;   KEYWORDS:  zoom - zoom in to region surrounding DANCe survey
;               vra - draw lines representing motion in ra
;              vdec - draw lines representing motion in dec
;              vlos - color stars to indicate radial velocities
;             v_mid - take the radial velocity from Kiminke et al (2007) 
;                        to be Vmid, not Vavg
;            legend - draw a legend
;              vsky - draw the sum of vra and vdec
;              back - same as vsky, but in the opposite direction
;                      -> must be used with vsky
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
if Keyword_Set(help) then begin & get_help,'pm3dvmap' & return & endif 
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
if keyword_set(v_mid) then vrad=vlsr_mid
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
plotgl=fltarr(npm) & plotgb=fltarr(npm)
plotpmra=fltarr(npm) & plotpmdec=fltarr(npm)
plotglnewra=fltarr(npm) & plotgbnewra=fltarr(npm)
plotglnewdec=fltarr(npm) & plotgbnewdec=fltarr(npm)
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
         vscale=4
         newra=ra[i]*15 + vscale*pmra[i]/3600. & newdec=dec[i] + vscale*pmdec[i]/3600.
         euler,newra,dec[i],newglra,newgbra,1
         plotglnewra[idx]=newglra & plotgbnewra[idx]=newgbra
         euler,ra[i]*15,newdec,newgldec,newgbdec,1
         plotglnewdec[idx]=newgldec & plotgbnewdec[idx]=newgbdec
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
plotvrad=plotvrad[filled]
;
;
syms,1,0,1
;
; Set l and b ranges
xmin=79.5 & xmax=81 & ymin=0 & ymax=1.5
if keyword_set(zoom) then begin & xmin=80.05 & xmax=80.4 & ymin=.55 & ymax=.95 & endif
plot,plotgl,plotgb,xrange=[xmax,xmin],yrange=[ymin,ymax],/isotropic,$
     title="Velocities in Cyg OB2",xtitle="Galactic Latitude",$
     ytitle="Galactic Longitude",charsize=2,charthick=2,psym=8,/xstyle,/ystyle
;
;
; Color and resize stars to indicate radial velocities
if keyword_set(vlos) then begin
   symscale=2./max(abs(plotvrad))
   posvradcolor=!blue
   negvradcolor=!red
   for i=0,nplot-1 do begin
      symsize=abs(plotvrad[i])*symscale
      syms,1,symsize,1
      color=posvradcolor
      if plotvrad[i] lt 0 then color=negvradcolor
      oplot,[plotgl[i]],[plotgb[i]],psym=8,color=color
   endfor
endif
;
scale=9
;
; Plot lines showing ra velocity
if keyword_set(vra) then begin
   for i=0,nplot -1 do begin
      if (plotglnewra[i] lt xmax and plotglnewra[i] gt xmin) then begin
         scale=scale
         newlpt=plotgl[i] + (plotglnewra[i]-plotgl[i])*scale
         newbpt=plotgb[i] + (plotgbnewra[i]-plotgb[i])*scale
         vracolor=!green
         plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vracolor
      endif
   endfor
endif
;
; Plot lines showing dec velocity
if keyword_set(vdec) then begin
   for i=0,nplot -1 do begin
      if (plotglnewdec[i] lt xmax and plotglnewdec[i] gt xmin) then begin
         scale=scale
         newlpt=plotgl[i] + (plotglnewdec[i]-plotgl[i])*scale
         newbpt=plotgb[i] + (plotgbnewdec[i]-plotgb[i])*scale
         vdeccolor=!magenta
         plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vdeccolor
      endif
   endfor
endif
;
; Plot lines showing the velocity across the sky, vra+vdec
if keyword_set(vsky) then begin
   for i=0,nplot -1 do begin
      if (plotglnewdec[i] lt xmax and plotglnewdec[i] gt xmin) then begin
         scale=scale
         newlpt=plotgl[i] + (plotglnewdec[i]-plotgl[i])*scale + (plotglnewra[i]-plotgl[i])*scale
         newbpt=plotgb[i] + (plotgbnewdec[i]-plotgb[i])*scale + (plotgbnewra[i]-plotgb[i])*scale
         vskycolor=!blue
         if keyword_set(back) then begin
            newlpt=plotgl[i] - (plotglnewdec[i]-plotgl[i])*scale - (plotglnewra[i]-plotgl[i])*scale
            newbpt=plotgb[i] - (plotgbnewdec[i]-plotgb[i])*scale - (plotgbnewra[i]-plotgb[i])*scale
            vskycolor=!green
         endif
         plots,plotgl[i],plotgb[i] & plots,newlpt,newbpt,/continue,color=vskycolor
      endif
   endfor
endif
;
;
;
if keyword_set(legend) then begin
   color=!black 
   if keyword_set(ps) then color=!gray 
   posvlsrlab=textoidl("Stars with V_{LSR} > 0")
   negvlsrlab=textoidl("Stars with V_{LSR} < 0")
   vdeclab=textoidl("V_{\delta}")
   vralab=textoidl("V_{\alpha}")
   case keyword_set(vlos) of
   0: begin
      if keyword_set(vra) and keyword_set(vdec) then begin
         labels=[vralab,vdeclab] & psym=[0,0] & colors=[vracolor,vdeccolor]
      endif
      if ~keyword_set(vra) then begin
         labels=[vdeclab] & psym=[0] & colors=[vdeccolor]
      endif
      if ~keyword_set(vdec) then begin
         labels=[vralab] & psym=[0] & colors=[vracolor]
      endif
      end
   1: begin
      labels=[posvlsrlab,negvlsrlab] & psym=[8,8] & colors=[posvradcolor,negvradcolor]
      if keyword_set(vra) and keyword_set(vdec) then begin
         labels=[labels,[vralab,vdeclab]]
         psym=[psym,[0,0]]
         colors=[colors,[vracolor,vdeccolor]]
      endif
      if ~keyword_set(vra) and keyword_set(vdec) then begin
         labels=[labels,[vdeclab]]
         psym=[psym,[0]]
         colors=[colors,[vdeccolor]]
      endif
      if ~keyword_set(vdec) and keyword_set(vra) then begin
         labels=[labels,[vralab]]
         psym=[psym,[0]]
         colors=[colors,[vracolor]]
      endif
      end
   endcase
   ;
   if (keyword_set(vlos) or keyword_set(vra) or keyword_set(vdec)) then begin
      al_legend,labels,colors=colors,$
                psym=psym,/left_legend,/bottom,background_color=color,$
                charsize=1.5
   endif
endif
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
