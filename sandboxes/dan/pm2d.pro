pro pm2d,zoom=zoom,lv=lv,colored=colored,stats=stats,$
         orig=orig,help=help,ps=ps
;+
; NAME: PM2D
;       
;        ====================================
;        Syntax:pm2d,help=help,ps=ps
;        ====================================
;
;   pm2d  
;   -------------      
;
;
;   KEYWORDS:  zoom - zoom in to region surrounding DANCe survey
;                lv - draw and lv diagram of the region, with errors
;                     in v  
;           colored - draws stars with velocity-based colors
;             stats - print out important statistic about velocity
;                     distribution
;              zoom - zoom into the region defined by /zoom keyword in
;                     pm3dvmap.pro
;              orig - calculate the total distance covered by star in
;                     its lifetime  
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
if Keyword_Set(help) then begin & get_help,'pm2d' & return & endif 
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
vra=pmra & vdec=pmdec
e_vra=e_pmra & e_vdec=e_pmdec
glpm=glongpropmo  & gbpm=glatpropmo
mt91plot=mt91pm
;
;
; Now convert the proper motions to velocities

mas2as=1e-3 ; convert mas to as
as2deg=0.000277778 ; convert as to degrees
deg2rad=1/!radeg ; convert degrees to radians
degconv=mas2as*as2deg*deg2rad ; combine: as -> radians
yr2sec=1./31557600. ; convert years to seconds
timeconv = yr2sec ; yr -> s
;dist=1.33e+03 ; distance to Cyg OB2 in pc (Kiminki et al. (2015))
dist=1.37e+03
pc2km=3.08567758149137e13       ; convert pc to km
distconv= dist*pc2km ; combine -> distance to Cyg OB2 in km
totalconv=degconv*timeconv*distconv
;
vra=pmra*totalconv & e_vra=e_pmra*totalconv
vdec=pmdec*totalconv & e_vdec=e_pmdec*totalconv
;
vtotal2=vra^2+vdec^2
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
e_v2=(((vra_no0/vtotal)*e_vra)^2 +((vdec/vtotal)*e_vdec)^2)
e_v=sqrt(e_v2)
;
;
; Calculate and print out statistics
if keyword_set(stats) then begin
   sorte_v=e_v[sort(e_v)]
   fmt='(a22,2x,f11.7,1x,a5)'
   print,'Mean Velocity:',avg(vtotal),'km/s',format=fmt
;   print,'Median Velocity:',vtotal[n_elements(vtotal)/2],'km/s',format=fmt
   print,'St Dev Velocity:',stddev(vtotal),'km/s',format=fmt
   print,'Max Velocity:',max(vtotal),'km/s',format=fmt
   print,'Min Velocity:',min(vtotal),'km/s',format=fmt
   print,'Mean Velocity Error:',avg(e_v),'km/s',format=fmt
;   print,'Median Velocity Error:',sorte_v[n_elements(e_v)/2],'km/s',format=fmt
   print,'St Dev Velocity Error:',stddev(e_v),'km/s',format=fmt
   print,'Max Velocity Error:',max(e_v),'km/s',format=fmt
   print,'Min Velocity Error:',min(e_v),'km/s',format=fmt
endif
;
;
;for i=0,npm-1 do begin
;   print,mt91pm[i],glpm[i],gbpm[i],vtotal[i],e_v[i],vra[i],e_vra[i],vdec[i],e_vdec[i]
;endfor
;
;
;
;
;
if keyword_set(orig) then begin
   fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
   read_table, fname, data=data, /silent
   mt91wr15=data.mt91
   nw=n_elements(mt91wr15)
   age=data.age
   noage=where(age eq -999) & age[noage]=!values.f_nan
   yr2s=31557600.
   age=age*1e6*yr2s
   d=fltarr(npm)
   for i=0,npm-1 do begin
      for j=0,nw-1 do begin
         if mt91pm[i] eq mt91wr15[j] then begin
            pc2km=3.08567758149137e13
            d[i]=age[j]*vtotal[i]/pc2km
            print,mt91pm[i],d[i]
         endif         
      endfor
   endfor
endif
;
;
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
