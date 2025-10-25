pro testpm3d,zoom=zoom,lv=lv,colored=colored,stats=stats,v_av=v_av,$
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
;              v_av - take the radial velocity from Kiminke et al (2007) 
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
; Read in stars from Wright et al 2015
;
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc,ra,dec,2000,glw,gbw,1
sptype = data.sptype
;
;
;
;
; Read in stars in 2007 Kiminki et al paper
;
fname='/home/danryb/Cygnus/data/kimvel.dat'
data=' ' 
read_table, fname, data=data, /silent
mt91k=data.mt91
nk=n_elements(mt91k)
v_avg=data.vavg
v_mid=data.vmid
error=data.e_vavg
low=v_avg-error
high=v_avg+error
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
radecimal=15.*rah + .25*ram + (1./240.)*ras
; convert Vhelio to VLSR
vel_frame,v_avg,radecimal,dec,vavg,inframe='HELIO',outframe='LSR'
vel_frame,v_mid,radecimal,dec,vmid,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;
;
;
v_rad=vmid
if keyword_set(v_av) then v_rad=vavg
e_vlsr=hi_vlsr-vavg
;
;
;
; Read in stars from Wright et al 2016 DANCe paper
;
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat'
data=' ' 
read_table, fname, data=data, /silent
mt91pm=data.idmt91
npm=n_elements(mt91pm)
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
pmra = data.pmra & pmdec = data.pmdec
e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
;
;
;
allids=mt91w
allsptypes=sptype
allvavg=fltarr(nw)-999
allvmid=fltarr(nw)-999
allvhi=fltarr(nw)-999
allvlo=fltarr(nw)-999
allpmra=fltarr(nw)-999
allpmdec=fltarr(nw)-999
alle_pmra=fltarr(nw)-999
alle_pmdec=fltarr(nw)-999
;
fname='/home/danryb/Cygnus/data/ProperMotions/3d/SpaceVelocities.dat'
openw,unit,fname,/get_lun
printf,unit,'Space Velocities of OB stars'
printf,unit,'MT91','SpType','Vavg','Vmid',$
       'Vhi','Vlo','pmra','pmdec','e_pmra','e_pmdec',$
       format='(a4,2x,a6,2x,a4,2x,a4,2x,a3,2x,a3,2x,a4,3x,a5,2x,a6,2x,a7)'
printf,unit,'ID','Type','km/s','km/s',$
       'km/s','km/s','mas/yr','mas/yr','mas/yr','mas/yr',$
       format='(a2,4x,a4,4x,a4,2x,a4,2x,a4,1x,a4,1x,a6,1x,a6,1x,a6,2x,a6)'
fmt='(i4,3x,a8,2x,f12.6,2x,f12.6,2x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,2x,f12.6)'
;
for i=0,nw-1 do begin
   i_k=where(mt91k eq allids[i])
   if i_k ne -1 then begin
      allvavg[i]=vavg[i_k]
      allvmid[i]=vmid[i_k]
      allvhi[i]=hi_vlsr[i_k]
      allvlo[i]=lo_vlsr[i_k]
   endif
   i_pm=where(mt91pm eq allids[i])
   if i_pm ne -1 then begin
      allpmra[i]=pmra[i_pm]
      allpmdec[i]=pmdec[i_pm]
      alle_pmra[i]=e_pmra[i_pm]
      alle_pmdec[i]=pmdec[i_pm]
   endif
   printf,unit,allids[i],allsptypes[i],allvavg[i],$
          allvmid[i],allvhi[i],allvlo[i],allpmra[i],$
          allpmdec[i],alle_pmra[i],alle_pmdec[i],$
          format=fmt
endfor
;
free_lun,unit
;
;
;
;
;
fname='/home/danryb/Cygnus/data/ProperMotions/3d/V3D.dat'
openw,unit3d,fname,/get_lun
printf,unit3d,'Space Velocities of OB stars'
printf,unit3d,'MT91','V3D','pmra','pmdec','e_pmra','e_pmdec',$
       'Vmid','Vhi','Vlo',$
       format='(a4,2x,a3,2x,a4,2x,a5,2x,a6,2x,a7,2x,a4,2x,a3,3x,a3)'
printf,unit3d,'ID','km/s','mas/yr','mas/yr','mas/yr','mas/yr',$
       'km/s','km/s','km/s',$
       format='(a2,2x,a4,2x,a5,4x,a5,2x,a5,2x,a5,1x,a4,1x,a4,1x,a4,1x,a4)'
fmt='(i4,3x,f12.6,2x,f12.6,2x,f12.6,2x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6)'
for i=0,npm-1 do begin
   overlapIndex=where(mt91pm[i] eq mt91k)
   if overlapIndex ne -1 then begin
      v3d = sqrt(v_rad[overlapIndex]^2+(pmra[i]*6.49445)^2+ $
                 (pmdec[i]*6.49445)^2)
      printf,unit3d,mt91pm[i],v3d,pmra[i],pmdec[i],e_pmra[i],$
             e_pmdec[i],v_rad[overlapIndex],hi_vlsr[overlapIndex],$
             lo_vlsr[overlapIndex],$
             format=fmt
   endif
endfor
;
free_lun,unit3d
;
;
;
;
all_v2d=fltarr(nw)-999
idx2d=where(allpmra gt -900 and allpmdec gt -900)
all_v2d[idx2d]=sqrt(allpmra[idx2d]^2+allpmdec[idx2d]^2)
;
convfact=6.49445 ; mas/yr -> km/s
all_v2dkms=all_v2d*convfact
;
all_v3d=fltarr(nw)-999
idx3d=where(allpmra gt -900 and allpmdec gt -900 and allvmid gt -900)
all_v3d[idx3d]=sqrt((allpmdec[idx3d]*convfact)^2+$
                    (allpmra[idx3d]*convfact)^2+$
                    allvmid[idx3d]^2)
;
;
v_order=sort(all_v3d)
allids    =allids[v_order]    
allsptypes=allsptypes[v_order] 
allvavg   =allvavg[v_order]   
allvmid   =allvmid[v_order]   
allvhi    =allvhi[v_order]    
allvlo    =allvlo[v_order]    
allpmra   =allpmra[v_order]   
allpmdec  =allpmdec[v_order]  
alle_pmra =alle_pmra[v_order] 
alle_pmdec=alle_pmdec[v_order]
all_v2dkms=all_v2dkms[v_order]
all_v3d   =all_v3d[v_order]
;
;
;
;
;
;
; Write runaway star data to a file
;
runawayidx=where(all_v2dkms ge 40 or all_v3d ge 40)
fname='/home/danryb/Cygnus/data/ProperMotions/3d/RunawayVelocities.dat'
openw,unit2,fname,/get_lun
printf,unit2,'MT91','SpType','Vmid',$
       'pmra','pmdec','V2D','V3D',$
       format='(a4,3x,a6,4x,a4,14x,a4,14x,a5,13x,a3,11x,a3)'
printf,unit2,'ID','Type','km/s','mas/yr','mas/yr','km/s','km/s',$
       format='(a2,4x,a4,4x,a4,2x,a5,1x,a5,1x,a4,1x,a4)'
fmt='(i3,3x,a8,2x,f12.6,2x,f12.6,2x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,2x,f12.6)'
for i=0,n_elements(runawayidx)-1 do begin
   j=runawayidx[i]
   printf,unit2,allids[j],allsptypes[j],allvmid[j],allpmra[j],$
         allpmdec[j],all_v2dkms[j],all_v3d[j],format=fmt
endfor
;
free_lun,unit2
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
