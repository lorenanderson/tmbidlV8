pro kimstars,file=file,help=help
;+
; NAME:
;       KIMSTARS
;
;            ====================================
;            Syntax: kimstars,file=file,help=help
;            ====================================
;
;   kimstars  Read in stars from Kiminki et al 2007 paper
;   --------  and coordinates from Wright et al 2015 paper and 
;             plot a corresponding (l,b) diagram
;
;
;   KEYWORDS:
;             HELP   - get syntax help
;             FILE   - write data to '/home/danryb/Cygnus/data/kimstars.dat'--
;                      a data file that can be read with read_table
;
;   Note: IDs in the output file have prefixes corresponding to three
;         different surveys: MT91 (Massey & Thompson (1991)), S58 (Schulte (1958)),
;         and C02 (Comeron et al. (2002))

;         
;           
;
; MODIFICATION HISTORY:
;
; V8.0  6 July 2016 drr
;       7 July 2016 drr added plot 
;       2  Aug 2016 drr added vel_frame procedure and keyword file  
;
;-
;

on_error,!debug ? 0 : 2 ; on error return to top level
compile_opt idl2  ; compile with long integers 
;
if keyword_set(help) then begin & get_help,'kimstars' & return & endif
;
; Set up arrays that will contain the information for all 168 stars
mt91_all=strarr(168) 
ra_all=fltarr(168)
dec_all=fltarr(168)
l_all=fltarr(168)
b_all=fltarr(168)
vhelio_all=fltarr(168)
vlsr_all=fltarr(168)
vhelio_err=fltarr(168)
vlsr_err=fltarr(168)
;
; Table of velocities for stars in Kiminki paper, with positions 
;   as listed in Wright et al 2015
fname='/home/danryb/Cygnus/data/kimvel.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91=data.mt91 & mt91=ulong(mt91)
vavg=data.vavg
error=data.e_vavg
low=vavg-error
high=vavg+error
rah = data.rah
ram = data.ram
ras = data.ras
decd = data.decd
decm = data.decm
decs = data.decs
sptype = data.sptype
n=n_elements(mt91)
;
;
ra=fltarr(n) & dec=fltarr(n)
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glong, glat, 1
;  
; Conversion of RA from hms to decimal degrees for helio2lsr or vel_frame
radecimal=15.*rah + .25*ram + (1./240.)*ras
; Update arrays for all Cyg OB2 stars
mt91_all[0:n-1]='MT91-'+strtrim(string(mt91),1)
ra_all[0:n-1]=radecimal
dec_all[0:n-1]=dec
l_all[0:n-1]=glong
b_all[0:n-1]=glat
vhelio_all[0:n-1]=vavg
vhelio_err[0:n-1]=error
;helio2lsr,vavg,vlsr,ra=radecimal,dec=dec,g=g
vel_frame,vavg,radecimal,dec,vlsr,inframe='HELIO',outframe='LSR'
vel_frame,low,radecimal,dec,lo_vlsr,inframe='HELIO',outframe='LSR'
vel_frame,high,radecimal,dec,hi_vlsr,inframe='HELIO',outframe='LSR'
;
e_vlsr=fltarr(n)
for i=0,n-1 do begin
    e_vlsr[i]=avg(abs(vlsr[i]-lo_vlsr[i])+abs(vlsr[i]-hi_vlsr[i]))/2.
 endfor
;
; Note: vlsr_err and vhelio_err will end up being exactly the same (to 
;       three significant decimal places)
;
vlsr_all[0:n-1]=vlsr
vlsr_err[0:n-1]=e_vlsr
;
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' ' 
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah
ram = data.ram
ras = data.ras
decd = data.decd
decm = data.decm
decs = data.decs
sptype = data.sptype
;
xmax=max(glong)
xmin=min(glong)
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
; Only plot the stars that have not already been plotted
;
onlyw=where(overlap ne 1) ; Identify stars that aren't in the Kiminki data set
mt91w=mt91w[onlyw] & mt91w=ulong(mt91w)
rah=rah[onlyw] & ram=ram[onlyw] & ras=ras[onlyw]
decd=decd[onlyw] & decm=decm[onlyw] & decs=decs[onlyw] 
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
radecimal=15.*rah + .25*ram + (1./240.)*ras
;
glactc, ra, dec, 2000., glongw, glatw, 1
;
mt91_all[n:167]='MT91-'+strtrim(string(mt91w),1)
ra_all[n:167]=radecimal
dec_all[n:167]=dec
l_all[n:167]=glongw
b_all[n:167]=glatw
vhelio_all[n:167]=-999 ; value for stars without measured velocities
vlsr_all[n:167]=-999 ; value for stars without measured velocities
vhelio_err[n:167]=-999 ; value for stars without measured velocities
vlsr_err[n:167]=-999 ; value for stars without measured velocities
;
if max(glongw) gt xmax then begin & xmax=max(glongw) & endif
if min(glongw) lt xmin then begin & xmin=min(glongw) & endif
;
syms,1,1,1
xlab='Galactic Longitude'
ylab='VLSR'
title='L-V Diagram of Cygnus OB2 Stars'
; Plot the stars
plot,glong,glat,xrange=[xmax,xmin],psym=8,/xstyle,/ystyle,xtitle=xlab,$
     ytitle='Galactic Longitude',charsize=2.5,charthick=2
oplot,glongw,glatw,psym=8,color=!red
;
if keyword_set(file) then begin 
   ;
   ; Read in sources that don't have a MT91 classification
   fname='/home/danryb/Cygnus/data/wrtnomt.dat' & data=' ' 
   read_table,fname,data=data,/silent
   catalog=data.catalog & catalog=ulong(catalog)/50 ; set to 0 or 1
   catalogs=['C02','S58']
   srcnum=data.sourcenumber & srcnum=ulong(srcnum)
   prefix=data.letter
   prefixes=['','WR','A','B','E']
   n=n_elements(catalog)
   for i=0,n-1 do begin
       mt91_all[168-n+i]=catalogs[catalog[i]]+'-'+prefixes[prefix[i]]+$
       strtrim(string(srcnum[i]),1)
   endfor
   ;
   ; Write data to a file
   fname='/home/danryb/Cygnus/data/kimstars.dat'
   openw,lun,/get_lun,fname
   ;
   printf,lun,'Cygnus OB2: Properties of OB Stars'
   fmt='(a6,10x,a2,11x,a3,9x,a2,10x,a2,9x,a6,6x,a8,4x,a4,8x,a6)'
   printf,lun,'Source','RA','DEC','GL','GB','VHELIO','e_VHELIO','VLSR','e_VLSR',format=fmt
   fmt='(a2,14x,a3,10x,a3,9x,a3,9x,a3,8x,a4,8x,a4,8x,a4,8x,a4)'
   printf,lun,'ID','deg','deg','deg','deg','km/s','km/s','km/s','km/s',format=fmt
   ;
   fmt='(a8,8x,f8.4,4x,f8.4,4x,f8.4,4x,f8.5,4x,f8.3,4x,f8.3,4x,f8.3,4x,f8.3)'
   for i=0,167 do begin
       printf,lun,mt91_all[i],ra_all[i],dec_all[i],l_all[i],b_all[i],vhelio_all[i],$
       vhelio_err[i],vlsr_all[i],vlsr_err[i],format=fmt
   endfor
   free_lun,lun
endif
;
return
end

