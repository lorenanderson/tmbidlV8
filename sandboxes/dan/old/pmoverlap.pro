pro pmoverlap,zoom=zoom,lv=lv,colored=colored,stats=stats,v_av=v_av,$
         file=file,help=help,ps=ps
;+
; NAME: PMOVERLAP
;       
;        ====================================
;        Syntax:pmoverlap,help=help,ps=ps
;        ====================================
;
;   pmoverlap  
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
if Keyword_Set(help) then begin & get_help,'pmoverlap' & return & endif 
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
mt91w = data.mt91
nw    = n_elements(mt91w)
rahw  = data.rah
ramw  = data.ram
rasw  = data.ras
decdw = data.decd
decmw = data.decm
decsw = data.decs
raw   = tenv(rahw, ramw, rasw)
decw  = tenv(decdw, decmw, decsw)
glactc,raw,decw,2000,glw,gbw,1
sptype = data.sptype
;
;
;
fname='/home/danryb/Cygnus/data/ProperMotions/allpm.dat'
data=' '
read_table,fname,data=data,/silent
;
dance_id  = data.dance
dance_idx = data.idx
mt91all   = data.idmt91
rahall    = data.rah
ramall    = data.ram
rasall    = data.ras
decdall   = data.decd
decmall   = data.decm
decsall   = data.decs
pmraall   = data.pmra
e_pmraall = data.e_pmra
pmdecall  = data.pmdec
e_pmdecall= data.e_pmdec
obage     = data.age
mass      = data.mass
nstars    = n_elements(dance_id)
;
raall=tenv(rahall,ramall,rasall)
decall=tenv(decdall,decmall,decsall)
;
;
;
ids      = []
pmras    = []
pmdecs   = []
e_pmras  = []
e_pmdecs = []
for i=0,nw-1 do begin
   ra  = raw[i]
   dec = decw[i]
   x = where(abs(raall - ra) lt 0.0005 and abs(decall - dec) lt 0.0005)
   if n_elements(x) gt 1 then begin
      ids      = [ids,mt91all[x]]
      pmras    = [pmras,pmraall[x]]
      pmdecs   = [pmdecs,pmdecall[x]]
      e_pmras  = [e_pmras,e_pmraall[x]]
      e_pmdecs = [e_pmdecs,e_pmdecall[x]]
   endif else begin
      if x ne -1 then begin
         ids    = [ids,mt91all[x]]
         pmras  = [pmras,pmraall[x]]
         pmdecs = [pmdecs,pmdecall[x]]
         e_pmras  = [e_pmras,e_pmraall[x]]
         e_pmdecs = [e_pmdecs,e_pmdecall[x]]
      endif
   endelse
endfor
idx        = where(ids ge 0)
ids        = ids[idx]
pmras      = pmras[idx]
pmdecs     = pmdecs[idx]
e_pmras    = e_pmras[idx]
e_pmdecs   = e_pmdecs[idx]
noverlap = n_elements(ids)
;
;
;
fname='/home/danryb/Cygnus/data/ProperMotions/obpm.dat'
openw,unit,fname,/get_lun
printf,unit,'OB Stars with Proper Motions from Wright et al. (2016) DANCe Survey'
headfmt='(a4,1x,a6,1x,a4,2x,a5,2x,a6,2x,a7)'
printf,unit,'MT91','SpType','pmra','pmdec','e_pmra','e_pmdec',$
       format=headfmt
;
unitsfmt='(a2,3x,a4,3x,a6,1x,a6,1x,a6,1x,a6)'
printf,unit,'ID','Type','mas/yr','mas/yr','mas/yr','mas/yr',$
       format=unitsfmt


sptypes = []
for i=0,noverlap-1 do begin
   id = ids[i]
   index = where(mt91w eq id)
   sptypes = [sptypes,sptype[index]]
   printf,unit,id,sptype[index],pmras[i],pmdecs[i],$
          e_pmras[i],e_pmdecs[i],$
          format='(i3,2x,a12,2x,f12.6,2x,f12.6,2x,f12.6,2x,f12.6)'
endfor
;
;
;
free_lun,unit
;
;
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
rah = data.rah
ram = data.ram
ras = data.ras 
decd = data.decd
decm = data.decm
decs = data.decs
ra = tenv(rah, ram, ras)
dec = tenv(decd, decm, decs)
radecimal=15.*rah + .25*ram + (1./240.)*ras
; convert Vhelio to VLSR
vel_frame,v_avg,radecimal,dec,vavg,inframe='HELIO',outframe='LSR'
vel_frame,v_mid,radecimal,dec,vmid,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;
v_rad=vmid
if keyword_set(v_av) then v_rad=vavg
e_vlsr=hi_vlsr-vavg
;
;
;
count = 0
for i=0,nk-1 do begin
   radid   = mt91k[i]
   overlap = where(ids eq radid)
   if overlap ne -1 then count = count + 1
endfor
;print,count
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
