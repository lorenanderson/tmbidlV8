pro pmhist,rahist=rahist,dechist=dechist,radhist=radhist,$
           v2d=v2d,v3d=v3d,av=av,v_avg=v_avg,kms=kms,notitle=notitle,$
           all=all,help=help,ps=ps
;+
; NAME: PMHIST
;       
;        =============================================================
;        Syntax:pmhist,rahist=rahist,dechist=dechist,radhist=radhist,$
;               v3d=v3d,v2d=v2d,av=av,kms=kms,notitle=notitle,$
;               help=help,ps=ps
;        =============================================================
;
;   pmhist   make histogram of proper motions for OB stars 
;   -------
;
;
;   KEYWORDS: rahist - histogram of pmra
;            dechist - histogram of pmdec
;                kms - with rahist of dechist,plot in km/s  
;            radhist - histogram of vrad (using vmid)
;              v_avg - for radial velocities, use Vavg instead of Vmid
;                 av - subtract the average for radhist
;                v3d - histogram of 3d space velocity
;                v2d - histogram of 2d proper motion velocity  
;            notitle - don't include title on histogram  
;               help - gives this help
;                 ps - creates .ps file 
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
if Keyword_Set(help) then begin & get_help,'pmhist' & return & endif 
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
if keyword_set(all) then begin
   fname='/home/danryb/Cygnus/data/ProperMotions/allpm.dat'
   data=' '
   read_table,fname,data=data,/silent
;
   dance_id  = data.dance
   dance_idx = data.idx
   mt91pm    = data.idmt91
   rah       = data.rah
   ram       = data.ram
   ras       = data.ras
   decd      = data.decd
   decm      = data.decm
   decs      = data.decs
   pmra      = data.pmra
   e_pmra    = data.e_pmra
   pmdec     = data.pmdec
   e_pmdec   = data.e_pmdec
   npm       = n_elements(dance_id)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1
endif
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
if ~keyword_set(v_avg) then vlsr=vlsr_mid
;
;vlsr=vlsr_mid
overlap=[]
for i=0,npm-1 do begin
   for j=0,nk-1 do begin
   if (mt91pm[i] eq mt91k[j]) then begin & overlap=[overlap,j] & endif
   endfor
endfor
vlsr=vlsr[overlap]
;
if keyword_set(rahist) then begin
   xmin=-10 & xmax=10 & ymin=0 & ymax=25
   binsize=1 & pmrahist=pmra
   nbins = 20
   xtitle=textoidl('Proper Motion Velocity [mas yr^{-1}]')
   if keyword_set(kms) then begin
      pmrahist=pmra*6.49445
      xmin=-50 & xmax=50 & ymin=0 & ymax=15 & binsize=5
      xtitle=textoidl('Proper Motion Velocity [kms^{-1}]')
   endif
   if keyword_set(all) then begin
      ymax = 150
      nbins = 40
      binsize=0.5
   endif
   hist_plot,pmrahist,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax],yrange=[ymin,ymax]
endif
;
if keyword_set(dechist) then begin
   xmin=-10 & xmax=10 & ymin=0 & ymax=25
   binsize=1
   pmdechist=pmdec
   nbins=20
   xtitle=textoidl('Proper Motion Velocity [mas yr^{-1}]')
   if keyword_set(kms) then begin
      pmdechist=pmdec*6.49445
      xmin=-50 & xmax=50 & ymin=0 & ymax=15 & binsize=5
      xtitle=textoidl('Proper Motions Velocity [kms^{-1}]')
   endif
      if keyword_set(all) then begin
      ymax = 150
      nbins = 40
      binsize=0.5
   endif
   hist_plot,pmdechist,binsize=binsize,nbins=nbins,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax],yrange=[ymin,ymax]
endif
;
if keyword_set(radhist) then begin
   if keyword_set(av) then vlsr=vlsr-avg(vlsr)
   xmin=-50 & xmax=50 & ymin=0 & ymax=15 & binsize=5
   xtitle=textoidl('V_{LSR} [kms^{-1}]')
   hist_plot,vlsr,binsize=binsize,nbins=20,$
             xtitle=xtitle,ytitle="N",title="",$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax],yrange=[ymin,ymax]   
endif
;
if keyword_set(v2d) then begin
   v_2d=sqrt(pmra^2+pmdec^2)
   xtitle=textoidl('V_{2D} [mas yr^{-1}]')
   xmin=0 & xmax=25 & binsize=2 & ymin=0 & ymax=30
   if keyword_set(kms) then begin
      v_2d=v_2d*6.49445
      xmin=0 & xmax=140 & binsize=10 & ymin=0 & ymax=30
      xtitle=textoidl('V_{2D} [kms^{-1}]')
   endif
   if keyword_set(all) then begin
      ymax = 160
      nbins = 100
      binsize=0.5
   endif
   title='';"Two-dimensional proper motion velocities in Cyg OB2"
   if keyword_set(notitle) then title=""
   hist_plot,v_2d,binsize=binsize,nbins=40,$
             xtitle=xtitle,ytitle="N",title=title,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax],yrange=[ymin,ymax]
   print,"Average two-dimensional velocity:",avg(v_2d)
   print,"Median  two-dimensional velocity:",median(v_2d)
endif
;
if keyword_set(v3d) then begin
   vra=pmra*6.49445
   vdec=pmdec*6.49445
   v_3d=sqrt(vra^2+vdec^2+vlsr^2)
   xmin=0 & xmax=140 & binsize=10 & ymin=0 & ymax=25
   xtitle=textoidl('V_{3D} [kms^{-1}]')
   title="Three-dimensional velocities in Cyg OB2"
   if keyword_set(notitle) then title=""
   hist_plot,v_3d,binsize=binsize,nbins=40,$
             xtitle=xtitle,ytitle="N",title=title,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin,xmax],yrange=[ymin,ymax] 
endif
;
;
fmt='(a30,1x,f10.6,1x,a7)'
print,"Standard deviation of pmra:",stddev(pmra),"mas/yr",format=fmt
print,"Standard deviation of pmra:",stddev(pmra)*6.30483,"km/s",format=fmt
print,"Standard deviation of pmdec:",stddev(pmdec),"mas/yr",format=fmt
print,"Standard deviation of pmdec:",stddev(pmdec)*6.30483,"km/s",format=fmt
print,"Standard deviation of vrad:",stddev(vlsr),"km/s",format=fmt
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
