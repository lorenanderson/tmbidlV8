pro pmcob2,zoom=zoom,vel=vel,help=help,ps=ps
;+
; NAME: PMCOB2
;       
;        ====================================
;        Syntax:pmcob2,help=help,ps=ps
;        ====================================
;
;   pmcob2  
;   -------------      
;
;
;   KEYWORDS:  help - gives this help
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
if Keyword_Set(help) then begin & get_help,'pmcob2' & return & endif 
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
mt91=data.mt91
n=n_elements(mt91)
vavg=data.vavg 
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glong, glat, 1
;
; Set l and b ranges
xmin=81 & xmax=79.5 & ymin=0 & ymax=1.5
if keyword_set(zoom) then begin & xmin=80. & xmax=80.4 & ymin=.5 & ymax=1 & endif
;
syms,1,1,1
plot,glong,glat,psym=8,xrange=[xmax,xmin],yrange=[ymin,ymax],/xstyle,/ystyle,$
     /isotropic,xtitle="Galactic Longitude",ytitle="Galactic Latitude",$
     charsize=2,charthick=2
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
    for j=0,n-1 do begin ; Wright data
        ; For values which are in both data sets, set overlap to 1
        if mt91[j] eq num then begin & overlap[i]=1 & endif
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
oplot,glongw,glatw,psym=8,color=!red
;
;
;
; Read and plot stars from Wright et al 2016 proper motion survey
fname='/home/danryb/Cygnus/data/ProperMotions/ProperMotionsMT91.dat' & data=' ' 
read_table, fname, data=data, /silent
idmt91=data.idmt91
rah = data.rah & ram = data.ram & ras = data.ras 
decd = data.decd & decm = data.decm & decs = data.decs
pmra = data.pmra & pmdec = data.pmdec
e_pmra = data.e_pmra & e_pmdec = data.e_pmdec
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongpropmo, glatpropmo, 1
;
n_propmo=n_elements(idmt91)
propmo_count = 0 ; keep track of how many stars with proper motion data
;
glpropmo=fltarr(56) & gbpropmo=fltarr(56)
; Find which stars are only in Wright et al 2015
for i=0,n_propmo-1 do begin
   for j=0,n_elements(mt91wonly)-1 do begin
      wpmdist=sqrt((glongpropmo[i]-glongw[j])^2+(glatpropmo[i]-glatw[j])^2)
      if (idmt91[i] eq mt91wonly[j]) or wpmdist lt .001 then begin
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
for i=0,n_propmo-1 do begin
   for j=0,n-1 do begin
      if idmt91[i] eq mt91[j] then begin
         ;print,idmt91[i]
         propmo_count = propmo_count + 1
         idx=min(where(glpropmo eq 0))
         glpropmo[idx]=glongpropmo[i] & gbpropmo[idx]=glatpropmo[i]
      endif
   endfor   
endfor
;
oplot,glpropmo,gbpropmo,psym=8,color=!blue
;
;
mt91_wk=[mt91w]
count=0
for i=0,n_propmo-1 do begin
   stars=where(idmt91[i] eq mt91_wk)
   if stars ne -1 then begin
      print, idmt91[i],sptype[where(mt91_wk eq idmt91[i])],pmra[i],pmdec[i],e_pmra[i],e_pmdec[i]
      count = count +1
   endif 
endfor
print,count
;
;fname='/home/danryb/Cygnus/data/ProperMotionsTest.dat' & data=' ' 
;read_table, fname, data=data, /silent
;rahtest = data.rah & ramtest = data.ram & rastest = data.ras 
;decdtest = data.decd & decmtest = data.decm & decstest = data.decs
;pmra = data.pmra & pmdec = data.pmdec
;ratest = tenv(rahtest, ramtest, rastest)
;dectest = tenv(decdtest, decmtest, decstest)
;glactc, ratest, dectest, 2000., glongtestpropmo, glattestpropmo, 1
;allgl=[glong,glongw] & allgb=[glat,glatw]
;n_all=n_elements(allgl)
;n_test=n_elements(rah)
;gls=fltarr(60) & gbs=fltarr(60)
;count=0
;for i=0,n_all-1 do begin
;   for j=0,n_test-1 do begin
;      pmdist=sqrt((glongtestpropmo[j]-allgl[i])^2+(glattestpropmo[j]-allgb[i])^2)
;      if pmdist lt .001 then begin
;         count = count + 1
;         idx=min(where(gls eq 0))
;         gls[idx]=glongtestpropmo[j] & gbs[idx]=glattestpropmo[j]
;      endif
;   endfor
;endfor
;oplot,gls,gbs,psym=8,color=!blue
;
;
;
if keyword_set(vel) then begin  ; draw the directions of the velocities
   scale = 3 ; scale the velocity vector drawings
   newras = ras + pmra*scale & newdecs = decs + pmdec*scale
   newra = tenv(rah, ram, newras) & newdec = tenv(decd, decm, newdecs)
   glactc, newra, newdec, 2000., newglongpropmo, newglatpropmo, 1
   n_vel = n_elements(newglongpropmo[where(newglongpropmo ne 0)])
   for i=0,n_vel -1 do begin
      if (newglongpropmo[i] lt xmax and newglongpropmo[i] gt xmin) then begin 
         plots,glongpropmo[i],glatpropmo[i] & plots,newglongpropmo[i],newglatpropmo[i],/continue
      endif
      ;if newglongpropmo[i] gt xmax then begin
      ;   ;plots,glongpropmo[i],glatpropmo[i] & plots,xmax,newglatpropmo[i],/continue
      ;   print,glongpropmo[i],glatpropmo[i],xmax,newglatpropmo[i]
      ;endif
      ;print,glongpropmo[i],glatpropmo[i] & print,max(glongpropmo),max(glatpropmo)
   endfor
endif
;
;
;
color=!black
if keyword_set(ps) then color=!gray
syms,1,1,1
v=textoidl('V_{LSR}')
known='Stars with known '+v
unknown='Stars without known '+v
propmo='Stars with known proper motion'
al_legend,[known,unknown,propmo],colors=[!white,!red,!blue],$
          psym=[8,8,8],/left_legend,/bottom,background_color=color,$
          charsize=1.5
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
