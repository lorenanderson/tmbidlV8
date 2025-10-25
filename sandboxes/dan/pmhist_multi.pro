pro pmhist_multi,rahist=rahist,dechist=dechist,radhist=radhist,$
           v2d=v2d,v3d=v3d,av=av,v_avg=v_avg,kms=kms,notitle=notitle,$
           all=all,help=help,ps=ps
;+
; NAME: PMHIST_MULTI
;       
;        =============================================================
;        Syntax:pmhist_multi,rahist=rahist,dechist=dechist,radhist=radhist,$
;               v3d=v3d,v2d=v2d,av=av,kms=kms,notitle=notitle,$
;               help=help,ps=ps
;        =============================================================
;
;   pmhist_multi   make histogram of proper motions for OB stars 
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
if Keyword_Set(help) then begin & get_help,'pmhist_multi' & return & endif 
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
;
; Set up the system to show multiple plots
oldpmulti=!p.multi
oldpos=!p.position
olderase=!p.noerase
ptop1=[0.080,0.540,0.340,0.900]
ptop2=[0.385,0.540,0.645,0.900]
ptop3=[0.690,0.540,0.950,0.900]
pbot1=[0.080,0.100,0.340,0.460]
pbot2=[0.385,0.100,0.645,0.460]
pbot3=[0.690,0.100,0.950,0.460]
ppositions=[[ptop1],[ptop2],[ptop3],[pbot1],[pbot2],[pbot3]]
!p.multi=[0,3,2]
!p.noerase=1
;
;
;
;
; Read and plot stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91pm    = data.idmt91
npmOB     = n_elements(mt91pm)
pmraOB    = data.pmra
pmdecOB   = data.pmdec
e_pmraOB  = data.e_pmra
e_pmdecOb = data.e_pmdec
;
fname='/home/danryb/Cygnus/data/ProperMotions/allpm.dat'
data=' '
read_table,fname,data=data,/silent
;
dance_id   = data.dance
dance_idx  = data.idx
mt91pm     = data.idmt91
pmraALL    = data.pmra
e_pmraALL  = data.e_pmra
pmdecALL   = data.pmdec
e_pmdecALL = data.e_pmdec
npmALL     = n_elements(dance_id)
;
;
;
;
; Set up plotting
xmin1d = -10
xmin2d = 0
xmax1d = 10
xmax2d = 25
ymin   = 0
;
;
xtitlera  = textoidl('\mu_{\alpha} cos \delta (mas/yr)')
xtitledec = textoidl('\mu_{\delta} (mas/yr)')
xtitle2d  = textoidl('\mu (mas/yr)')
;
;
;
for i=0,1 do begin
   case i of
      0: begin
         ymax1d    = 20
         ymax2d    = 20
         binsize   = 1
         pmrahist  = pmraOB
         pmdechist = pmdecOB
         nbins     = 40
         ratitle   = textoidl('\mu_{\alpha} cos \delta - OB Stars')
         dectitle  = textoidl('\mu_{\delta} - OB Stars')
         v2dtitle  = textoidl('\mu - OB Stars')
      end
      1: begin
         ymax1d    = 150
         ymax2d    = 160
         binsize   = 0.5
         pmrahist  = pmraALL
         pmdechist = pmdecALL
         nbins     = 40
         ratitle   = textoidl('\mu_{\alpha} cos \delta - All Stars')
         dectitle  = textoidl('\mu_{\delta} - All Stars')
         v2dtitle  = textoidl('\mu - All Stars')
      end
   endcase
;
;
; First make the pmra histogram
   !p.position=ppositions[3*i*4:3*i*4+3]
   if keyword_set(kms) then begin
      pmrahist=pmra*6.49445
      xmin=-50 & xmax=50 & ymin=0 & ymax=15 & binsize=5
      xtitle=textoidl('Proper Motion Velocity [kms^{-1}]')
   endif
   hist_plot,pmrahist,binsize=binsize,nbins=nbins,$
             xtitle=xtitlera,ytitle="N",title=ratitle,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin1d,xmax1d],yrange=[ymin,ymax1d]
;
;
; Next make the pmdec histogram    
   !p.position=ppositions[(3*i+1)*4:(3*i+1)*4+3]
   hist_plot,pmdechist,binsize=binsize,nbins=nbins,$
             xtitle=xtitledec,ytitle="N",title=dectitle,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin1d,xmax1d],yrange=[ymin,ymax1d]
;
;
; Finally, make the total 2d proper motion histogram
   !p.position=ppositions[(3*i+2)*4:(3*i+2)*4+3]
   v_2d=sqrt(pmrahist^2+pmdechist^2)
   if keyword_set(kms) then begin
      v_2d=v_2d*6.49445
      xmin=0 & xmax=140 & binsize=10 & ymin=0 & ymax=30
      xtitle=textoidl('V_{2D} [kms^{-1}]')
   endif
   hist_plot,v_2d,binsize=binsize,nbins=40,$
             xtitle=xtitle2d,ytitle="N",title=v2dtitle,$
             charsize=2,charthick=2,xthick=2,ythick=2,$
             xrange=[xmin2d,xmax2d],yrange=[ymin,ymax2d]
;
;
endfor
;
;
;
;   
;
;   
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
;
!plthdr=oldplthdr
;
!p.multi=oldpmulti
!p.position=oldpos
!p.noerase=olderase
;
;
return
end
