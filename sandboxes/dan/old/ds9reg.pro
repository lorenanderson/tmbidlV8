pro ds9reg,whole=whole,help=help
;+
; NAME: DS9REG
;       
;        =================================================================
;        Syntax:ds9reg,whole=whole,help=help
;         ================================================================
;
;   ds9reg    print a .reg file and a .dat file listing all OB stars
;   -------      covered by Clemens' data
;
;   KEYWORDS: whole - include all OB stars, not just those on the plot
;                ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 28 Aug 2017
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ds9reg' & return & endif 
;
; Set up arrays for storing the data
allgl=[]
allgb=[]
allsizes=[]
allids=[]
allmass=[]
allage=[]
alltype=[]
;
; Set the ranges covered by Clemens' data
if ~keyword_set(whole) then begin
   ramin=tenv(20.,31.,56.0)
   ramax=tenv(20.,32.,52.0)
   decmin=tenv(41.,22.,04.0)
   decmax=tenv(41.,32.,40.0)
endif
;
wright='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, wright, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
masses=data.mass
ages=data.age
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
if ~keyword_set(whole) then begin
   ralimits=where(ra ge ramin and ra le ramax)
   ra=ra[ralimits]
   dec=dec[ralimits]
   sptype=sptype[ralimits]
   masses=masses[ralimits]
   mt91w=mt91w[ralimits]
   ages=ages[ralimits]
   declimits=where(dec ge decmin and dec le decmax)
   ra=ra[declimits] & dec=dec[declimits]
   sptype=sptype[declimits]
   masses=masses[declimits]
   mt91w=mt91w[declimits]
   ages=ages[declimits]
endif
glactc, ra, dec, 2000., glw, gbw, 1
;
allgl=[allgl,glw]
allgb=[allgb,gbw]
allsizes=[allsizes,fltarr(nw)]
allids=[allids,mt91w]
allmass=[allmass,masses]
allage=[allage,ages]
alltype=[alltype,sptype]
;
if keyword_set(whole) then begin
   newstars='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, newstars, data=data, /silent
   newid=data.object
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   nnew = n_elements(rah)
   glactc, ra, dec, 2000., glnew, gbnew, 1
;
   allgl=[allgl,glnew]
   allgb=[allgb,gbnew]
   allsizes=[allsizes,fltarr(nnew)]
   blanks=fltarr(nnew)-999
   allids=[allids,blanks]
   allmass=[allmass,blanks]
   allage=[allage,blanks]
   alltype=[alltype,sptype]
endif
;
allsizes=allsizes+2.5
;
nall=n_elements(allgl)
;
regfname='/home/danryb/Cygnus/data/ClemensWork/ds9/obstars.reg'
openw,unit,regfname,/get_lun
printf,unit,'# Region file format: DS9 version 4.1'
printf,unit,'global color=green dashlist=8 3 width=1 font="helvetica 10 normal roman" select=1 highlite=1 dash=0 fixed=0 edit=1 move=1 delete=1 include=1 source=1'
printf,unit,'galactic'
;
datfname='/home/danryb/Cygnus/data/ClemensWork/ds9/obstars.dat'
openw,unit2,datfname,/get_lun
printf,unit2,"A list of OB stars that are in Clemens' region"
unitfmt1='(a2,4x,a5,6x,a4,5x,a4,4x,a4,4x,a6)'
printf,unit2,'ID','glong','glat','Age','Mass','SpType',format=unitfmt1
unitfmt2='(a4,2x,a3,8x,a3,7x,a3,4x,a4,4x,a4)'
printf,unit2,'MT91','deg','deg','Myr','MSun','Type',format=unitfmt2
;
regfmt='(a7,f10.6,a1,f10.7,a1,f5.3,a2)'
for i=0,nall-1 do begin
   printf,unit,'circle(',allgl[i],',',allgb[i],',',allsizes[i],$
          '")',format=regfmt
endfor
;
datfmt='(i3,3x,f8.5,2x,f8.5,2x,f6.3,2x,f5.2,2x,a9)'
for i=0,nall-1 do begin
   printf,unit2,allids[i],allgl[i],allgb[i],allage[i],allmass[i],alltype[i],$
         format=datfmt
endfor
;
free_lun,unit
free_lun,unit2
;
return
end
