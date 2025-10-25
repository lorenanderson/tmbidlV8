pro ne2r,n=n,test=test,help=help,ps=ps
;+
; NAME: NE2R
;       
;        ===================================================================
;        Syntax:ne2r,n=n,test=test,help=help,ps=ps
;        ===================================================================
;
;   ne2r  for a given electron density, n, calculate what the radius
;   ----     (and volume) of the stromgren sphere is in Cyg OB2
;
;
;   KEYWORDS:       n - the electron density
;                test -   
;                help - gives this help
;                  ps - creates .ps file 
;
;-
; MODIFICATION HISTORY:
;
; V8.0 Apr 06 2018 drr
;
;-
;
on_error,!debug ? 0 : 2
compile_opt idl2  
;
if Keyword_Set(help) then begin & get_help,'ne2r' & return & endif 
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
if ~keyword_set(n) then begin
   print,'No electron density entered! Please enter a value for n as follows:'
   print,'ne2r,n=n'
   return
endif
;
;
;
; Read and plot stars from Wright et al 2015 in MT91
fname='/home/danryb/Cygnus/data/wrt15.dat' & data=' '
read_table, fname, data=data, /silent
mt91w=data.mt91
nw=n_elements(mt91w)
rah = data.rah & ram = data.ram & ras = data.ras
decd = data.decd & decm = data.decm & decs = data.decs
sptype = data.sptype
sptype = strtrim(sptype,2)
masses=data.mass
ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
glactc, ra, dec, 2000., glongw, glatw, 1
   ;
types=['O3If+O6V','O3If','O5III','O5I+O3.5III','O5If+B0V','O5.5V',$
       'O6V','O6I+O5.5III','O6.5III','O7V','O7V+O9V','O7III','O7.5V',$	
       'O7.5III','O8V','O8.5V','O8.5I','O9V+B6V','O9V','O9V+B9V','O9III',$
       'O9I','O9.5V','O9.5V+B0V','O9.5I','B0V','B0V+B3V','B0V+B2V',$		
       'B0III','B0Iab','B0.5V','B0.5V+B2.5V','B0.5V+B1.5V','B1V','B1V+B2V',$
       'B1III','B1I','B1Ib','B1.5V','B1.5III','B1.5III+B1V','B2Ve','B2V',$
       'B2V+B3V','B2III','B2II','B2.5V','B3V','B3IV','B3III','B3I','B3.5Ia+',$
       'B4V','B4III','B5V','B5IV','WC4','WN7o/CE+O7V((f))','WC6+O8III',$
       'O6IV+O9III','O6.5III','O7I+O6I+O9V','O7I','O7I+O9I','O8III+O8III',$	
       'O8II','O9.5V','B0.2V','B0Ia','B0Ib+B0III','B0Ib','B0.5III','B0.7Ib']
                                ;
                                ;
                                ; Create array that, for each spectral type, contains QH, QHe, qH, qHe
                                ;    See Ionizing Photon Emission Rates from O- and
                                ;    Early B-Type Stars and Clusters
   ;    by Sternberg, Hoffman, & Pauldrach
   ;    Also, Properties of Wolf-Rayet Stars (ARAA) by Paul A. Crowther
QHQHeqHqHe=[$
                                ;V
           49.87, 49.29,  24.84,   24.26,$    ;O3V
           49.68, 49.06,  24.72,   24.09,$    ;O4V
           49.59, 48.94,  24.66,   24.01,$    ;O4.5V
           49.49, 48.83,  24.59,   23.93,$    ;O5V
           49.39, 48.70,  24.52,   23.83,$    ;O5.5V
           49.29, 48.56,  24.45,   23.72,$    ;O6V
           49.18, 48.46,  24.37,   23.65,$    ;O6.5V
              49.06, 48.32,  24.28,   23.53,$ ;O7V
           48.92, 48.11,  24.17,   23.36,$    ;O7.5V
           48.75, 47.86,  24.03,   23.14,$    ;O8V
           48.61, 47.55,  23.92,   22.85,$    ;O8.5V
           48.47, 47.17,  23.80,   22.50,$    ;O9V
           48.26, 46.63,  23.62,   21.99,$    ;O9.5V
           48.02, 45.82,  23.40,   21.20,$    ;B0V
           47.71, 45.36,  23.12,   20.77,$    ;B0.5V
              ;III
           49.98, 49.42,  24.83,   24.27,$    ;O3III
           49.86, 49.23,  24.71,   24.08,$    ;O4III
           49.78, 49.11,  24.64,   23.97,$    ;O4.5III
           49.72, 49.01,  24.58,   23.88,$    ;O5III
           49.64, 48.90,  24.51,   23.77,$    ;O5.5III
           49.56, 48.81,  24.43,   23.69,$    ;O6III
           49.46, 48.64,  24.33,   23.52,$    ;O6.5III
           49.36, 48.50,  24.24,   23.38,$    ;O7III
           49.12, 48.09,  24.00,   22.98,$    ;O8III
           49.01, 47.87,  23.89,   22.75,$    ;O8.5III
           48.86, 47.47,  23.74,   22.35,$    ;O9III
           48.67, 46.81,  23.55,   21.69,$    ;O9.5III
           48.39, 46.24,  23.27,   21.12,$    ;B0III
           48.06, 45.66,  22.93,   20.54,$    ;B0.5III
              ;I
           50.10, 49.53,  24.82,   24.25,$    ;O3I
           50.02, 49.34,  24.70,   24.02,$    ;O4I
           49.98, 49.29,  24.63,   23.94,$    ;O4.5I
           49.93, 49.17,  24.56,   23.80,$    ;O5I
           49.87, 49.06,  24.48,   23.67,$    ;O5.5I
           49.82, 48.98,  24.41,   23.57,$    ;O6I
           49.75, 48.86,  24.31,   23.42,$    ;O6.5I
           49.57, 48.56,  24.08,   23.08,$    ;O7.5I
           49.50, 48.42,  23.99,   22.91,$    ;O8I
           49.37, 48.14,  23.84,   22.60,$    ;O8.5I
           49.24, 47.73,  23.68,   22.17,$    ;O9I
           49.04, 46.94,  23.44,   21.35,$    ;O9.5I
                                ;Wolf-Rayet Stars
           49.40, -999,   -999,    -999, $    ;WN7
           49.40, -999,   -999,    -999, $    ;WC4
           48.90, -999,   -999,    -999, $    ;WC6  
                                ;Binary companions
           50.16, -999,   -999,    -999, $    ;O3If+06V
           50.20, -999,   -999,    -999, $    ;O5I+O3.5III           
           50.04, -999,   -999,    -999, $    ;O6I+O5.5III
           49.16, -999,   -999,    -999, $    ;O7V+O9V
           48.46, -999,   -999,    -999, $    ;O9.5+B0V
           49.56, -999,   -999,    -999, $    ;WN7+O7V
           49.32, -999,   -999,    -999, $    ;WC6+O8III
           49.43, -999,   -999,    -999, $    ;O6IV+O9III
           50.03, -999,   -999,    -999, $    ;O7I+O6I+O9V
           49.74, -999,   -999,    -999, $    ;O7I+O9I
           49.42, -999,   -999,    -999, $    ;O9III+O8III
              ;Later B stars
           0,        0,      0,       0]   
                                ;        
   ;
   ;
   ; Now create an array that stores the indeces of the QHQHeqHqHe
   ;  values for each star in types
indexes=[44,29,18,45,32,4,$
         5,46,21,7,47,22,8,$
         22,9,10,38,11,11,11,25,$
         39,12,48,40,13,13,13,$
         27,40,14,14,14,14,14,$
         28,40,40,14,28,28,14,14,$
         14,28,28,14,14,14,28,40,40,$
         55,55,55,55,42,49,50,$
         51,21,52,35,53,54,$
         37,12,14,40,40,40,40,28,40]
   ;
                                ;
bigQHtotal=[] & bigQHetotal=[]
littleqHtotal=[] & littleqHetotal=[]
for i=0,nw-1 do begin
   x=where(types eq sptype[i],count)
   if count gt 1 then x=min(x)
   index=indexes[x] & index=4*index
   bigQHtotal=[bigQHtotal,QHQHeqHqHe[index]]
endfor
;
;
;
alpha = (3e-13)
logV  = bigQHtotal - alog10(alpha) - 2 * alog10(n)
addpower = logV - 54
addpower = 10^addpower
totalV   = 54 + alog10(total(addpower))
;
totalVs  = strtrim(string(totalV),2)
print,'The total volume of the Stomgren sphere is 10^',totalV,'cm^3',$
      format='(a47,f8.5,1x,a4)'
totalVm  = totalV-6
print,'The total volume of the Stomgren sphere is 10^',totalVm,'m^3',$
      format='(a47,f8.5,1x,a4)'
totalVpc = totalV-55.4681
print,'The total volume of the Stomgren sphere is 10^',totalVpc,'pc^3',$
      format='(a47,f7.5,2x,a4)'
V        = 10^totalVpc
radius   = (3*V/4/!pi)^(1./3.)  
print,'This is equivalent to a radius of',radius,'pc'
;
;

; Plot stars from 2017 paper
if keyword_set(stars) then begin    
   fname='/home/danryb/Cygnus/data/newstars/newstars.dat'
   data=' '
   read_table, fname, data=data, /silent
   rah = data.rah & ram = data.ram & ras = data.ras
   decd = data.decd & decm = data.decm & decs = data.decs
   sptype = data.sptype
   num = n_elements(rah)
   ra = tenv(rah, ram, ras) & dec = tenv(decd, decm, decs)
   glong = fltarr(num) & glat = fltarr(num)
   glactc, ra, dec, 2000., glong, glat, 1
   clr=!yellow
   oplot,glong,glat,color=clr,psym=8
   ;
endif
;
;
; Read and plot WISE HII regions on contour if keyword is passed
if keyword_set(hii) then begin
   fname='/home/danryb/Cygnus/data/WISE_hii_V1.3_hrds.dat' & data=' '
   read_table, fname, data=data, /silent
   glong=data.glong
   glat=data.glat
   vlsr=data.vlsr
   neg= where(glong gt 180.) & glong[neg]=glong[neg]-360
   ;
   cyg=where(glong gt xmin and glong lt xmax and glat gt ymin and glat lt ymax)
   glong=glong[cyg] & glat=glat[cyg] & vlsr=vlsr[cyg]
   oplot, glong, glat, psym=8, color=!blue
endif
;
;
;
if Keyword_Set(ps) then printoff
;
!plthdr=oldplthdr
;
return
end
