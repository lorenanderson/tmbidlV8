pro testv,zoom=zoom,lv=lv,colored=colored,stats=stats,v_av=v_av,$
         file=file,help=help,ps=ps
;+
; NAME: TESTV
;       
;        ====================================
;        Syntax:testv,help=help,ps=ps
;        ====================================
;
;   testv  
;   -----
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
if Keyword_Set(help) then begin & get_help,'testv' & return & endif 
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
fname='/home/danryb/Cygnus/data/ProperMotions/3d/test.dat'
openw,unit,fname,/get_lun
printf,unit,'Space Velocities of OB stars'
printf,unit,'MT91','SpType','V3D','Vavg','Vmid',$
       'Vhi','Vlo','pmra','pmdec','e_pmra','e_pmdec',$
       format='(a4,2x,a6,2x,a3,2x,a4,2x,a4,2x,a3,2x,a3,2x,a4,3x,a5,2x,a6,2x,a7)'
printf,unit,'ID','Type','km/s','km/s','km/s',$
       'km/s','km/s','km/s','km/s','km/s','km/s',$
       format='(a2,4x,a4,4x,a4,2x,a4,2x,a4,2x,a4,1x,a4,1x,a4,1x,a4,1x,a4,2x,a4)'
fmt='(i4,3x,a8,2x,f12.6,2x,f12.6,2x,f12.6,2x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,1x,f12.6,2x,f12.6)'
;
masyr2kms = 6.49445
pmra      = pmra*masyr2kms
pmdec     = pmdec*masyr2kms
e_pmra    = e_pmra*masyr2kms
e_pmdec   = e_pmdec*masyr2kms
;
for i=0,nk-1 do begin
   i_pm=where(mt91pm eq mt91k[i])
   if i_pm ne -1 then begin
      i_w=where(mt91w eq mt91k[i])
      if i_w eq -1 then sp_type = 'Unknown'
      if i_w gt -1 then sp_type = sptype[i_w]

      v3d = sqrt(pmra[i_pm]^2+pmdec[i_pm]^2+vmid[i]^2)
      printf,unit,mt91k[i],sp_type,v3d,vavg[i],$
            vmid[i],hi_vlsr[i],lo_vlsr[i],pmra[i_pm],$
            pmdec[i_pm],e_pmra[i_pm],e_pmdec[i_pm],$
            format=fmt
   endif
endfor
;
free_lun,unit
;
;
;
;;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
